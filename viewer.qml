import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import QtQuick.Pdf
import "custom_qml" as CustomPdf

ApplicationWindow {
    id: window
    width: 1100
    height: 750
    visible: true
    title: "HighlighTerms"
    color: "#202124"

    property bool highlighterMode: false
    property var dictionaryEntries: []
    property string dictionaryMessage: ""
    property string currentLookupWord: ""
    property bool vocabularyViewVisible: false
    property var vocabularyItems: []
    property var filteredVocabularyItems: []
    property string selectedVocabularyWord: ""
    property string vocabularyStatusMessage: ""
    property string progressMessage: "Auto-saved"

    function refreshVocabulary() {
        try {
            window.vocabularyItems = JSON.parse(appBridge.loadVocabulary())
            window.filterVocabulary(vocabularySearchField.text)

            if (window.vocabularyItems.length === 0) {
                window.selectedVocabularyWord = ""
            } else {
                var selectionStillExists = false
                for (var i = 0; i < window.vocabularyItems.length; i++) {
                    if (window.vocabularyItems[i].word === window.selectedVocabularyWord) {
                        selectionStillExists = true
                        break
                    }
                }
                if (!selectionStillExists)
                    window.selectedVocabularyWord = window.vocabularyItems[0].word
            }

            window.vocabularyStatusMessage = ""
        } catch (error) {
            console.log("Could not refresh saved vocabulary:", error)
            window.vocabularyItems = []
            window.filteredVocabularyItems = []
            window.selectedVocabularyWord = ""
            window.vocabularyStatusMessage = "Could not load saved vocabulary."
        }
    }

    function filterVocabulary(searchText) {
        var query = (searchText || "").trim().toLowerCase()
        var filtered = window.vocabularyItems.filter(
            function(item) {
                return item.word.toLowerCase().indexOf(query) !== -1
            }
        )
        window.filteredVocabularyItems = filtered

        var selectedWordIsVisible = false
        for (var i = 0; i < filtered.length; i++) {
            if (filtered[i].word === window.selectedVocabularyWord) {
                selectedWordIsVisible = true
                break
            }
        }

        if (!selectedWordIsVisible)
            window.selectedVocabularyWord = filtered.length > 0 ? filtered[0].word : ""
    }

    function openVocabularyView() {
        window.dictionaryEntries = []
        window.dictionaryMessage = ""
        window.vocabularyViewVisible = true
        vocabularySearchField.text = ""
        window.refreshVocabulary()
    }

    function closeVocabularyView() {
        window.vocabularyViewVisible = false
        window.vocabularyStatusMessage = ""
    }

    function selectedVocabularyItem() {
        for (var i = 0; i < window.vocabularyItems.length; i++) {
            if (window.vocabularyItems[i].word === window.selectedVocabularyWord)
                return window.vocabularyItems[i]
        }
        return null
    }

    function vocabularyPartOfSpeech(item) {
        if (!item || !item.entry || !item.entry.meanings || item.entry.meanings.length === 0)
            return "Saved dictionary entry"
        return (item.entry.meanings[0].partOfSpeech || "other").toUpperCase()
    }

    function vocabularyMeaningText(item) {
        if (!item || !item.entry)
            return "Select a saved word to view its definitions."

        var lines = []
        var meanings = item.entry.meanings || []

        for (var i = 0; i < meanings.length; i++) {
            var meaning = meanings[i]
            // The first part of speech is already displayed in the blue label
            // above this definition area. Do not repeat it in white below.
            if (i > 0)
                lines.push((meaning.partOfSpeech || "other").toUpperCase())

            var definitions = meaning.definitions || []
            for (var j = 0; j < definitions.length; j++) {
                var definition = definitions[j]
                lines.push((j + 1) + ". " + (definition.definition || ""))
                if (definition.example)
                    lines.push("Example: “" + definition.example + "”")
            }
        }

        return lines.length > 0 ? lines.join("\n\n") : "No definitions were stored for this word."
    }

    function undoLastHighlight() {
        if (pdfDocument.status !== PdfDocument.Ready ||
                pdfViewer.savedHighlights.length === 0)
            return

        // Highlights are loaded in database order and appended as they are made.
        // The final item is therefore the most recently created highlight.
        var lastHighlight = pdfViewer.savedHighlights[
            pdfViewer.savedHighlights.length - 1
        ]

        if (!lastHighlight || lastHighlight.id === undefined)
            return

        var removed = appBridge.removeHighlight(
            pdfDocument.source.toString(),
            Number(lastHighlight.id)
        )

        if (!removed) {
            window.progressMessage = "Undo failed"
            return
        }

        var remaining = pdfViewer.savedHighlights.slice(0, -1)
        pdfViewer.savedHighlights = remaining
        window.progressMessage = "Undid last highlight · Auto-saved"
    }

    function removeSelectedVocabularyWord() {
        if (!window.selectedVocabularyWord)
            return

        var wordToDelete = window.selectedVocabularyWord
        if (appBridge.deleteVocabulary(wordToDelete)) {
            window.selectedVocabularyWord = ""
            window.refreshVocabulary()
            window.vocabularyStatusMessage = "Removed ‘" + wordToDelete + "’ from Saved Vocabulary."
        } else {
            window.vocabularyStatusMessage = "Could not remove ‘" + wordToDelete + "’."
        }
    }

    function dictionaryPronunciation() {
        if (window.dictionaryEntries.length === 0)
            return ""
        const entry = window.dictionaryEntries[0]
        if (entry.phonetic)
            return entry.phonetic
        for (const item of (entry.phonetics || [])) {
            if (item.text)
                return item.text
        }
        return ""
    }

    component AppToolButton: ToolButton {
        id: control
        implicitHeight: 34
        implicitWidth: Math.max(42, contentItem.implicitWidth + 22)
        background: Rectangle {
            radius: 6
            color: control.down ? "#343A40" : control.hovered ? "#454B52" : "transparent"
            border.color: control.hovered ? "#707780" : "transparent"
            border.width: 1
        }
        contentItem: Text {
            text: control.text
            color: control.enabled ? "#F1F3F4" : "#777777"
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    PdfDocument { id: pdfDocument }

    Connections {
        target: appBridge
        function onDictionaryResult(payload) {
			console.log("========== QML DICTIONARY RESULT ==========")
			console.log("RAW PAYLOAD:", payload)

			try {
				const parsed = JSON.parse(payload)

				console.log("PARSED ENTRIES:", parsed.length)

				if (parsed.length > 0) {
					console.log("WORD:", parsed[0].word)
					console.log("MEANINGS:", JSON.stringify(parsed[0].meanings))
					console.log(
						"MEANINGS COUNT:",
						parsed[0].meanings ? parsed[0].meanings.length : "undefined"
					)
				}

				window.dictionaryEntries = parsed
				window.dictionaryMessage = ""

				console.log(
					"WINDOW ENTRIES:",
					JSON.stringify(window.dictionaryEntries)
				)

			} catch (error) {
				console.log("QML DICTIONARY ERROR:", error)
				window.dictionaryMessage = "Could not display dictionary response."
			}

			console.log("============================================")
		}
        function onDictionaryError(message) {
            window.dictionaryEntries = []
            window.dictionaryMessage = message
        }
    }

    header: ToolBar {
        background: Rectangle { color: "#292D32" }
        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 2
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                Label {
                    text: "HighlighTerms"
                    color: "white"
                    font.pixelSize: 18
                    font.bold: true
                }
                AppToolButton { text: "Open PDF"; onClicked: fileDialog.open() }
                AppToolButton {
                    text: "Saved Vocabulary"
                    onClicked: window.openVocabularyView()
                }
                Item { Layout.fillWidth: true }
                Label {
                    text: pdfDocument.status === PdfDocument.Ready
                          ? pdfDocument.pageCount + " pages loaded" : "No PDF loaded"
                    color: "#D0D3D6"
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 5
                Label { text: "Mode:"; color: "#D0D3D6" }
                AppToolButton {
                    text: "↖ Pointer"; checkable: true; checked: !window.highlighterMode
                    onClicked: window.highlighterMode = false
                }
                AppToolButton {
                    text: "◉ Highlighter"; checkable: true; checked: window.highlighterMode
                    onClicked: window.highlighterMode = true
                }
                Rectangle { width: 1; height: 22; color: "#555B62" }
                Label { text: "Zoom:"; color: "#D0D3D6" }
                AppToolButton {
                    text: "−"; enabled: pdfViewer.renderScale > 0.25
                    onClicked: pdfViewer.renderScale = Math.max(pdfViewer.renderScale / Math.sqrt(2), 0.25)
                }
								
				TextField {
					id: zoomPercentageField

					Layout.preferredWidth: 68
					Layout.maximumWidth: 68
					Layout.preferredHeight: 32

					text: Math.round(pdfViewer.renderScale * 100).toString()

					// Make the digits readable against the dark input background.
					color: "#FFFFFF"
					selectionColor: "#607D9B"
					selectedTextColor: "#FFFFFF"

					horizontalAlignment: TextInput.AlignHCenter
					verticalAlignment: TextInput.AlignVCenter
					selectByMouse: true

					background: Rectangle {
						radius: 5
						color: "#3C434B"
						border.color: zoomPercentageField.activeFocus
									 ? "#8AB4F8" : "#707780"
						border.width: 1
					}

					validator: IntValidator {
						bottom: 25
						top: 1000
					}

					inputMethodHints: Qt.ImhDigitsOnly

					onEditingFinished: {
						if (acceptableInput) {
							pdfViewer.renderScale = Number(text) / 100
						}

						text = Math.round(pdfViewer.renderScale * 100).toString()
					}
				}


				Binding {
					target: zoomPercentageField
					property: "text"
					value: Math.round(pdfViewer.renderScale * 100).toString()
					when: !zoomPercentageField.activeFocus
				}
                AppToolButton {
                    text: "+"; enabled: pdfViewer.renderScale < 10
                    onClicked: pdfViewer.renderScale = Math.min(pdfViewer.renderScale * Math.sqrt(2), 10)
                }
                AppToolButton { text: "Reset Zoom"; onClicked: pdfViewer.resetScale() }
                Item { Layout.fillWidth: true }
                Label { text: "Selected:"; color: "#D0D3D6" }
                Label {
                    Layout.maximumWidth: 190; Layout.fillWidth: true
                    text: pdfViewer.selectedText.length > 0 ? pdfViewer.selectedText : "No text selected"
                    color: "white"; elide: Text.ElideRight
                }
                AppToolButton {
                    text: "Copy"; enabled: pdfViewer.selectedText.length > 0
                    onClicked: pdfViewer.copySelectionToClipboard()
                }
                AppToolButton {
                    text: "Undo"
                    enabled: pdfDocument.status === PdfDocument.Ready &&
                             pdfViewer.savedHighlights.length > 0
                    onClicked: window.undoLastHighlight()
                }
                Label {
                    text: window.progressMessage
                    color: "#AEB5BC"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                    Layout.maximumWidth: 100
                }
            }
        }
    }

    FileDialog {
        id: fileDialog
        title: "Open a PDF document"
        nameFilters: ["PDF documents (*.pdf)"]
        onAccepted: pdfDocument.source = selectedFile
    }

    Item {
        id: viewerArea
        anchors.fill: parent
        visible: !window.vocabularyViewVisible
        CustomPdf.CustomPdfMultiPageView {
            id: pdfViewer
            anchors.fill: parent
            document: pdfDocument
            
			onSelectionCommitted: function(page, text, polygons) {
				if (!window.highlighterMode || pdfDocument.status !== PdfDocument.Ready)
					return

				const cleanText = text.trim()

				if (!cleanText || polygons.length === 0)
					return

				const savedPolygonsJson = appBridge.saveHighlight(
					pdfDocument.source.toString(),
					page,
					cleanText,
					polygons
				)

				if (!savedPolygonsJson)
					return

				const savedHighlight = JSON.parse(savedPolygonsJson)

				const copy = pdfViewer.savedHighlights.slice()

				copy.push({
					"id": savedHighlight.id,
					"page": page,
					"text": cleanText,
					"polygons": savedHighlight.polygons
				})

				pdfViewer.savedHighlights = copy
				window.progressMessage = "Auto-saved"

				window.currentLookupWord = cleanText
				window.dictionaryEntries = []
				window.dictionaryMessage = "Looking up “" + cleanText + "”…"

				appBridge.lookupWord(cleanText)
			}

        }

        MouseArea {
            id: cursorTracker
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            hoverEnabled: true
            z: 10
            cursorShape: window.highlighterMode ? Qt.BlankCursor : Qt.ArrowCursor
            onPositionChanged: function(mouse) {
                markerCursor.x = mouse.x - markerCursor.width / 2
                markerCursor.y = mouse.y - markerCursor.height / 2
            }
            Rectangle {
                id: markerCursor
                width: 14; height: 14; radius: width / 2
                visible: window.highlighterMode
                color: "#F4D35E"; border.color: "#8B6914"; border.width: 1.5
                z: 11
            }
        }
    }

    
    Rectangle {
        id: vocabularyScreen
        anchors.fill: parent
        visible: window.vocabularyViewVisible
        color: "#202124"
        z: 20

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Label {
                        text: "Saved Vocabulary"
                        color: "#F1F3F4"
                        font.pixelSize: 23
                        font.bold: true
                    }
                    Label {
                        text: window.vocabularyItems.length + " saved word(s)"
                        color: "#AEB5BC"
                        font.pixelSize: 12
                    }
                }

                AppToolButton {
                    text: "Refresh"
                    onClicked: window.refreshVocabulary()
                }
                AppToolButton {
                    text: "Back to PDF"
                    onClicked: window.closeVocabularyView()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                Rectangle {
                    Layout.preferredWidth: 310
                    Layout.minimumWidth: 250
                    Layout.fillHeight: true
                    color: "#292D32"
                    border.color: "#454B52"
                    radius: 8

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 9

                        Label {
                            text: "Your words"
                            color: "#F1F3F4"
                            font.pixelSize: 16
                            font.bold: true
                        }

                        TextField {
                            id: vocabularySearchField
                            Layout.fillWidth: true
                            placeholderText: "Search saved words..."
                            color: "#202124"
                            selectByMouse: true
                            onTextChanged: window.filterVocabulary(text)
                        }

                        Label {
                            Layout.fillWidth: true
                            visible: window.vocabularyItems.length === 0
                            text: "No saved words yet. Use ‘Save to Vocabulary’ in the dictionary popup to add one."
                            color: "#B8C0C8"
                            wrapMode: Text.Wrap
                            font.pixelSize: 13
                        }

                        Label {
                            Layout.fillWidth: true
                            visible: window.vocabularyItems.length > 0 && window.filteredVocabularyItems.length === 0
                            text: "No matching words."
                            color: "#B8C0C8"
                            font.pixelSize: 13
                        }

                        ListView {
                            id: vocabularyList
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            spacing: 5
                            model: window.filteredVocabularyItems

                            delegate: Rectangle {
                                required property var modelData
                                required property int index
                                width: vocabularyList.width
                                height: 62
                                radius: 6
                                color: modelData.word === window.selectedVocabularyWord
                                       ? "#414B56" : "#343A40"
                                border.color: modelData.word === window.selectedVocabularyWord
                                              ? "#8AB4F8" : "transparent"

                                Column {
                                    anchors.fill: parent
                                    anchors.leftMargin: 11
                                    anchors.rightMargin: 8
                                    anchors.topMargin: 8
                                    spacing: 3

                                    Label {
                                        width: parent.width
                                        text: modelData.word
                                        color: "#F1F3F4"
                                        font.pixelSize: 14
                                        font.bold: true
                                        elide: Text.ElideRight
                                    }
                                    Label {
                                        width: parent.width
                                        text: window.vocabularyPartOfSpeech(modelData)
                                        color: "#B8C0C8"
                                        font.pixelSize: 11
                                        elide: Text.ElideRight
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: window.selectedVocabularyWord = modelData.word
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: "#292D32"
                    border.color: "#454B52"
                    radius: 8

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 18
                        spacing: 10

                        Label {
                            Layout.fillWidth: true
                            visible: window.selectedVocabularyItem() !== null
                            text: window.selectedVocabularyWord
                            color: "#F1F3F4"
                            font.pixelSize: 25
                            font.bold: true
                            wrapMode: Text.Wrap
                        }

                        Label {
                            Layout.fillWidth: true
                            visible: window.selectedVocabularyItem() !== null
                            text: window.vocabularyPartOfSpeech(window.selectedVocabularyItem())
                            color: "#8AB4F8"
                            font.pixelSize: 12
                            font.bold: true
                        }

                        Label {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            visible: window.selectedVocabularyItem() === null
                            text: window.vocabularyItems.length === 0
                                  ? "Your saved words will appear here."
                                  : "Select a word from the list to view its definitions and examples."
                            color: "#B8C0C8"
                            wrapMode: Text.Wrap
                            verticalAlignment: Text.AlignVCenter
                            horizontalAlignment: Text.AlignHCenter
                        }

                        ScrollView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            visible: window.selectedVocabularyItem() !== null
                            clip: true

                            Label {
                                width: parent.width
                                text: window.vocabularyMeaningText(window.selectedVocabularyItem())
                                color: "#E2E6EA"
                                font.pixelSize: 14
                                wrapMode: Text.Wrap
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            visible: window.selectedVocabularyItem() !== null
                            textFormat: Text.RichText
                            font.pixelSize: 11
                            wrapMode: Text.Wrap
                            color: "#B8C0C8"
                            text: {
                                var item = window.selectedVocabularyItem()
                                var sourceUrl = item && item.entry ? (item.entry.sourceUrl || "") : ""
                                if (!sourceUrl)
                                    return ""
                                return 'Source: <a href="' + sourceUrl + '" style="color:#8AB4F8;">Wiktionary</a> · Data via <a href="https://freedictionaryapi.com/" style="color:#8AB4F8;">FreeDictionaryAPI.com</a>'
                            }
                            onLinkActivated: function(link) { Qt.openUrlExternally(link) }
                            linkColor: "#8AB4F8"
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                Layout.fillWidth: true
                                text: window.vocabularyStatusMessage
                                color: "#B8C0C8"
                                wrapMode: Text.Wrap
                                font.pixelSize: 11
                            }
                            AppToolButton {
                                text: "Remove Word"
                                visible: window.selectedVocabularyItem() !== null
                                onClicked: window.removeSelectedVocabularyWord()
                            }
                        }
                    }
                }
            }
        }
    }

	Rectangle {
		id: dictionaryCard

		function dictionaryMeaningText() {
			if (!window.dictionaryEntries ||
				window.dictionaryEntries.length === 0) {
				return ""
			}

			var lines = []
			var meanings = window.dictionaryEntries[0].meanings || []

			for (var i = 0; i < meanings.length; i++) {
				var meaning = meanings[i]

				lines.push(
					(meaning.partOfSpeech || "other").toUpperCase()
				)

				var definitions = meaning.definitions || []

				for (var j = 0; j < definitions.length; j++) {
					var definition = definitions[j]

					lines.push(
						(j + 1) + ". " + (definition.definition || "")
					)

					if (definition.example) {
						lines.push(
							"Example: “" + definition.example + "”"
						)
					}
				}
			}

			return lines.join("\n\n")
		}

		width: 255
		height: Math.min(300, viewerArea.height - 24)

		anchors.left: parent.left
		anchors.top: parent.top
		anchors.leftMargin: 14
		anchors.topMargin: 14

		visible: !window.vocabularyViewVisible &&
				 (window.dictionaryEntries.length > 0 ||
				 window.dictionaryMessage.length > 0)

		color: "#30363D"
		border.color: "#59616A"
		radius: 9
		z: 30

		ColumnLayout {
			anchors.fill: parent
			anchors.margins: 8
			spacing: 4

			RowLayout {
				Layout.fillWidth: true
				spacing: 4

				Label {
					Layout.fillWidth: true
					text: window.currentLookupWord
					color: "white"
					font.pixelSize: 14
					font.bold: true
					elide: Text.ElideRight
				}

				AppToolButton {
					text: "×"
					onClicked: {
						window.dictionaryEntries = []
						window.dictionaryMessage = ""
					}
				}
			}

			Label {
				Layout.fillWidth: true
				visible: window.dictionaryMessage.length > 0
				text: window.dictionaryMessage
				color: "#E2E6EA"
				font.pixelSize: 11
				wrapMode: Text.Wrap
			}

			ScrollView {
				Layout.fillWidth: true
				Layout.fillHeight: true
				clip: true

				Column {
					width: parent.width
					spacing: 4

					Label {
						width: parent.width
						text: dictionaryCard.dictionaryMeaningText()
						color: "#F1F3F4"
						font.pixelSize: 11
						wrapMode: Text.Wrap
					}
				}
			}

			Label {
				Layout.fillWidth: true
				visible: window.dictionaryEntries.length > 0

				textFormat: Text.RichText
				font.pixelSize: 9
				color: "#B8C0C8"
				wrapMode: Text.Wrap

				
				text: {
					var sourceUrl = window.dictionaryEntries.length > 0
							? (window.dictionaryEntries[0].sourceUrl || "")
							: ""

					var sourceLink = sourceUrl.length > 0
							? '<a href="' + sourceUrl +
							  '" style="color:#8AB4F8;">Wiktionary source</a>'
							: '<span style="color:#8AB4F8;">Wiktionary</span>'

					return '<span style="color:#E2E6EA;">Source: </span>' +
						   sourceLink +
						   '<span style="color:#E2E6EA;"> · Data via </span>' +
						   '<a href="https://freedictionaryapi.com/" style="color:#8AB4F8;">FreeDictionaryAPI.com</a>' +
						   '<span style="color:#E2E6EA;"> · </span>' +
						   '<a href="https://creativecommons.org/licenses/by-sa/4.0/" style="color:#8AB4F8;">License: CC BY-SA 4.0</a>'
				}


				onLinkActivated: function(link) {
					Qt.openUrlExternally(link)
				}

				linkColor: "#8AB4F8"
			}

			AppToolButton {
				Layout.alignment: Qt.AlignRight
				visible: window.dictionaryEntries.length > 0
				text: "Save to Vocabulary"

				onClicked: {
					const ok = appBridge.saveVocabulary(
						window.currentLookupWord,
						JSON.stringify(window.dictionaryEntries)
					)

					window.dictionaryMessage = ok
							? "Saved to your vocabulary."
							: "Could not save this word."
					if (ok && window.vocabularyViewVisible)
						window.refreshVocabulary()
				}
			}
		}
	}


    Connections {
        target: pdfDocument
        function onStatusChanged() {
            if (pdfDocument.status === PdfDocument.Ready) {
                pdfViewer.savedHighlights = JSON.parse(appBridge.loadHighlights(pdfDocument.source.toString()))
                window.progressMessage = "Auto-saved"
            } else {
                pdfViewer.savedHighlights = []
            }
        }
    }
}
