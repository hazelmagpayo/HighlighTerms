import hashlib
import json
import sqlite3
import sys
from pathlib import Path
from urllib.parse import quote

from PySide6.QtCore import QObject, QStandardPaths, QUrl, Signal, Slot
from PySide6.QtGui import QGuiApplication, QPolygonF
from PySide6.QtNetwork import (
    QNetworkAccessManager,
    QNetworkReply,
    QNetworkRequest
)
from PySide6.QtQml import QQmlApplicationEngine


class AppBridge(QObject):
    dictionaryResult = Signal(str)
    dictionaryError = Signal(str)

    def __init__(self):
        super().__init__()
        app_dir = Path(QStandardPaths.writableLocation(QStandardPaths.AppDataLocation))
        app_dir.mkdir(parents=True, exist_ok=True)
        self.db_path = app_dir / "highlighterms.sqlite3"
        self.network = QNetworkAccessManager(self)
        self._init_database()

    def _connect(self):
        return sqlite3.connect(self.db_path)

    def _init_database(self):
        with self._connect() as db:
            db.execute("""CREATE TABLE IF NOT EXISTS highlights (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                document_id TEXT NOT NULL,
                page INTEGER NOT NULL,
                text TEXT NOT NULL,
                polygons_json TEXT NOT NULL,
                created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
            )""")
            db.execute("""CREATE TABLE IF NOT EXISTS vocabulary (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                word TEXT NOT NULL UNIQUE,
                entry_json TEXT NOT NULL,
                created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
            )""")

    @staticmethod
    def _local_path(document_url):
        url = QUrl(document_url)
        return Path(url.toLocalFile()) if url.isLocalFile() else Path(document_url)

    @staticmethod
    def _document_id(path):
        digest = hashlib.sha256()
        with path.open("rb") as file:
            for chunk in iter(lambda: file.read(1024 * 1024), b""):
                digest.update(chunk)
        return digest.hexdigest()

    @Slot(str, result=str)
    def loadHighlights(self, document_url):
        try:
            path = self._local_path(document_url)
            if not path.is_file():
                return "[]"
            document_id = self._document_id(path)
            with self._connect() as db:
                rows = db.execute(
                    "SELECT id, page, text, polygons_json FROM highlights WHERE document_id=? ORDER BY id",
                    (document_id,),
                ).fetchall()
            return json.dumps([
                {"id": row_id, "page": page, "text": text,
                 "polygons": json.loads(polygons)}
                for row_id, page, text, polygons in rows
            ])
        except Exception as exc:
            print(f"Could not load highlights: {exc}")
            return "[]"


    @Slot(str, int, str, "QVariant", result=str)
    def saveHighlight(self, document_url, page, text, geometry):
        try:
            path = self._local_path(document_url)
            document_id = self._document_id(path)

            polygons = []

            for polygon in geometry:
                points = []

                for point in polygon:
                    points.append({
                        "x": float(point.x()),
                        "y": float(point.y())
                    })

                if points:
                    polygons.append(points)

            if not polygons:
                print("Highlight not saved: selection geometry was empty.")
                return ""

            polygons_json = json.dumps(polygons)

            with self._connect() as db:
                cursor = db.execute(
                    """
                    INSERT INTO highlights
                    (document_id, page, text, polygons_json)
                    VALUES (?, ?, ?, ?)
                    """,
                    (document_id, page, text, polygons_json),
                )
                highlight_id = cursor.lastrowid

            print(
                f"Highlight saved: id={highlight_id}, page {page}, "
                f"text='{text}', polygons={len(polygons)}"
            )

            # Return the database ID as well as the geometry so QML can
            # remove this exact highlight later without touching other marks.
            return json.dumps({"id": highlight_id, "polygons": polygons})

        except Exception as exc:
            print(f"Could not save highlight: {exc}")
            return ""


 



    @Slot(str, int, result=bool)
    def removeHighlight(self, document_url, highlight_id):
        """Remove one highlight belonging to the currently opened PDF."""
        try:
            path = self._local_path(document_url)
            if not path.is_file():
                return False
            document_id = self._document_id(path)
            with self._connect() as db:
                cursor = db.execute(
                    "DELETE FROM highlights WHERE id=? AND document_id=?",
                    (highlight_id, document_id),
                )
                removed = cursor.rowcount > 0
            if removed:
                print(f"Highlight removed: id={highlight_id}")
            return removed
        except Exception as exc:
            print(f"Could not remove highlight {highlight_id}: {exc}")
            return False


    @Slot(str)
    def lookupWord(self, word):
        # Keep the selected spelling for display, but use lowercase for the
        # API request. The API returned empty entries for ALL-CAPS paths.
        display_word = word.strip()
        lookup_word = display_word.lower()

        if not lookup_word or len(lookup_word) > 80:
            self.dictionaryError.emit(
                "Select a single word or a short term to look it up."
            )
            return

        # Give every lookup a unique, increasing request ID.
        self._dictionary_request_id = getattr(
            self, "_dictionary_request_id", 0
        ) + 1

        request_id = self._dictionary_request_id

        url = QUrl(
            "https://freedictionaryapi.com/api/v1/entries/en/"
            + quote(lookup_word, safe="")
        )

        print(
            f"Dictionary lookup: selected='{display_word}', "
            f"request='{lookup_word}'"
        )

        request = QNetworkRequest(url)
        request.setHeader(
            QNetworkRequest.KnownHeaders.UserAgentHeader,
            "HighlighTerms/0.1"
        )

        reply = self.network.get(request)

        reply.finished.connect(
            lambda r=reply, w=lookup_word, rid=request_id:
                self._dictionary_finished(r, w, rid)
        )



 
    
    



    def _dictionary_finished(self, reply, word, request_id):

        # Ignore responses belonging to older lookups.
        if request_id != self._dictionary_request_id:
            print(
                f"Ignoring outdated dictionary response: {word}"
            )
            reply.deleteLater()
            return

        try:
            status = reply.attribute(
                QNetworkRequest.Attribute.HttpStatusCodeAttribute
            )

            network_error = reply.error()

            payload = bytes(reply.readAll()).decode(
                "utf-8", errors="replace"
            )

            print("\n========== DICTIONARY RESPONSE ==========")
            print("Word:", word)
            print("HTTP STATUS:", status)
            print("NETWORK ERROR:", repr(network_error))
            print("RESPONSE BODY:", payload[:3000])
            print("=========================================\n")

            if network_error != QNetworkReply.NetworkError.NoError:
                self.dictionaryError.emit(
                    f"Dictionary connection failed: {reply.errorString()}"
                )
                return

            data = json.loads(payload)

            if not isinstance(data, dict):
                self.dictionaryError.emit(
                    "Unexpected dictionary response format."
                )
                return

            entries = data.get("entries", [])

            if not entries:
                self.dictionaryError.emit(
                    f"No dictionary entry found for '{word}'."
                )
                return

            # Preserve the source and license information supplied by the API.
            source = data.get("source", {}) or {}

            source_url = source.get("url", "")

            license_info = source.get("license", {}) or {}

            source_license = license_info.get(
                "name", "CC BY-SA 4.0"
            )

            source_license_url = license_info.get(
                "url",
                "https://creativecommons.org/licenses/by-sa/4.0/"
            )

            meanings = []

            for entry in entries:
                language = entry.get("language", {})

                if language.get("code") != "en":
                    continue

                definitions = []

                for sense in entry.get("senses", []):
                    definition = sense.get("definition", "").strip()

                    if not definition:
                        continue

                    examples = sense.get("examples", [])

                    definitions.append({
                        "definition": definition,
                        "example": examples[0] if examples else ""
                    })

                if definitions:
                    meanings.append({
                        "partOfSpeech": entry.get(
                            "partOfSpeech", "other"
                        ),
                        "definitions": definitions
                    })

            if not meanings:
                self.dictionaryError.emit(
                    f"No English definitions found for '{word}'."
                )
                return

            normalized_entry = {
                "word": data.get("word", word),
                "meanings": meanings,
                "sourceUrl": source_url,
                "sourceLicense": source_license,
                "sourceLicenseUrl": source_license_url
            }

            normalized_payload = json.dumps(
                [normalized_entry],
                ensure_ascii=False
            )

            print("\n========== NORMALIZED DICTIONARY DATA ==========")
            print(normalized_payload)
            print("MEANINGS COUNT:", len(meanings))
            print("SOURCE URL:", source_url)
            print("SOURCE LICENSE:", source_license)
            print("================================================\n")

            self.dictionaryResult.emit(normalized_payload)

        except Exception as exc:
            print("DICTIONARY PROCESSING ERROR:", repr(exc))

            self.dictionaryError.emit(
                f"Could not process dictionary response: {exc}"
            )

        finally:
            reply.deleteLater()




    @Slot(str, str, result=bool)
    def saveVocabulary(self, word, entry_json):
        try:
            with self._connect() as db:
                db.execute(
                    "INSERT OR REPLACE INTO vocabulary(word, entry_json) VALUES (?, ?)",
                    (word.strip(), entry_json),
                )
            return True
        except Exception as exc:
            print(f"Could not save vocabulary item: {exc}")
            return False


    @Slot(result=str)
    def loadVocabulary(self):
        """Return saved vocabulary entries as JSON for the QML screen."""
        try:
            with self._connect() as db:
                rows = db.execute(
                    "SELECT word, entry_json, created_at "
                    "FROM vocabulary ORDER BY word COLLATE NOCASE"
                ).fetchall()

            vocabulary_items = []

            for word, entry_json, created_at in rows:
                try:
                    parsed_entry = json.loads(entry_json)
                except (TypeError, json.JSONDecodeError) as exc:
                    print(
                        f"Skipping invalid vocabulary entry '{word}': {exc}"
                    )
                    continue

                # Existing saves contain a one-item list. Normalize that to
                # one dictionary while remaining compatible with dict saves.
                if isinstance(parsed_entry, list):
                    entry = parsed_entry[0] if parsed_entry else {}
                elif isinstance(parsed_entry, dict):
                    entry = parsed_entry
                else:
                    entry = {}

                vocabulary_items.append({
                    "word": word,
                    "entry": entry if isinstance(entry, dict) else {},
                    "createdAt": created_at,
                })

            return json.dumps(vocabulary_items, ensure_ascii=False)

        except Exception as exc:
            print(f"Could not load vocabulary: {exc}")
            return "[]"

    @Slot(str, result=bool)
    def deleteVocabulary(self, word):
        """Delete one saved vocabulary word."""
        try:
            with self._connect() as db:
                cursor = db.execute(
                    "DELETE FROM vocabulary WHERE word = ?",
                    (word.strip(),),
                )
                deleted = cursor.rowcount > 0

            if deleted:
                print(f"Vocabulary word deleted: {word.strip()}")

            return deleted

        except Exception as exc:
            print(f"Could not delete vocabulary item '{word}': {exc}")
            return False


def main():
    app = QGuiApplication(sys.argv)
    app.setApplicationName("HighlighTerms")
    app.setOrganizationName("HighlighTerms")

    engine = QQmlApplicationEngine()
    bridge = AppBridge()
    engine.rootContext().setContextProperty("appBridge", bridge)

    qml_file = Path(__file__).resolve().parent / "viewer.qml"
    engine.load(QUrl.fromLocalFile(str(qml_file)))

    if not engine.rootObjects():
        print("Error: Could not load the HighlighTerms interface.")
        return 1

    print("HighlighTerms is running!")
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
