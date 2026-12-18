# HighlighTerms
A Python-based PDF reader built with PySide6 and Qt PDF, featuring text highlighting that activates a dictionary note, and SQLite-powered storage of saved vocabulary.

## Overview

**HighlighTerms** is a desktop PDF reader designed to enable uninterrupted reading experience by making it convenient for readers to instantly lookup unfamiliar words just by highlighting text. Highlighted words pop up a dictionary note and gives readers the option to save words and access that saved vocabulary list within the application itself.

Select a word or term directly within a PDF to activate a dictionary popup containing its definitions, parts of speech, and usage examples. Save unfamiliar or useful words to a personal vocabulary collection, revisit their definitions, and retain your PDF highlights between sessions.


## Features

-   **PDF Viewing:** Open and navigate PDF documents.
-   **Text Selection:** Select text directly within the PDF.
-   **Persistent Text Highlighting:** Highlight selected text and retain saved highlights when reopening a document.
-   **Highlight Management:** Switch between pointer mode and highlighter mode where you can undo highlights as needed.
-   **Interactive Dictionary Popups:** Look up selected words and display definitions, parts of speech, and usage examples.
-   **Vocabulary Management:** Save words from dictionary lookups, browse an alphabetical collection, search saved words, and remove entries.
-   **Local Data Persistence:** Store highlights and saved vocabulary in a local SQLite database.
    
## Technology Stack

| Technology | Purpose |
|:---|:---|
| Python | Application logic and core functionality |
| PySide6 | Python bindings for the Qt framework |
| Qt PDF | PDF document handling and rendering |
| Qt Quick / QML | Application interface and interactive PDF viewing |
| SQLite | Local storage for highlights and vocabulary |
| FreeDictionaryAPI | Dictionary lookup service |
| Wiktionary | Underlying dictionary content source |

## Development Environment

HighlighTerms was developed and tested using the following environment:

| Component | Version / Environment |
|:---|:---|
| Operating system | Windows 11 |
| Python | 3.14.4 |
| PySide6 | 6.12.1 |
| Qt | 6.12.1 |
| Virtual environment | Python `venv`, stored in `.venv` |
| Terminal used during development | Windows PowerShell 5.1 |

These are the versions used for the working development setup. They are provided as a reproducible reference, not as a claim that other versions or operating systems have been tested.

---

## Installation and Running (Windows)

### Requirements

- Windows
- Python 3.14.4 (the version used for development and testing)
- An internet connection for dictionary lookups

Download Python from the [official Python website](https://www.python.org/downloads/).

### 1. Get the source code

Clone the repository:

```powershell
git clone https://github.com/hazelmagpayo/HighlighTerms.git
cd HighlighTerms
```

Alternatively, download the repository as a ZIP file from GitHub and extract it.

### 2. Create a virtual environment

From the project folder, run:

```powershell
python -m venv .venv
```

<p align="center">
<img src="graphics/powershell_venv.png" width="550">
</p>

A virtual environment creates an isolated Python environment for this project. It keeps HighlighTerms' installed packages separate from other Python projects and from your system-wide Python installation. This helps avoid dependency conflicts and makes the development setup easier to reproduce.

This approach also follows Qt's recommendation. The official [Qt for Python Getting Started guide](https://doc.qt.io/qtforpython-6/gettingstarted.html) recommends using a virtual environment and advises against installing PySide6 directly into the system Python environment.

### 3. Activate the virtual environment

In Windows PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
```

After activation, PowerShell normally displays `(.venv)` at the beginning of the command prompt.

### 4. Install the dependency

Install the PySide6 version used for development:

```powershell
python -m pip install pyside6
```

**PySide6 is the main external Python dependency required by this project.** The application uses Python Standard Library modules such as `sqlite3`, `json`, and `hashlib` as well; these are included with Python and do not need separate installation.

<p align="center">
<img src="graphics/dependencies_installed.png" width="620">
</p>

You do **not** need to install SQLite, Qt PDF, Qt Quick, or QML as separate Python packages. Installing PySide6 provides the Qt for Python packages and Qt modules used by the application, including the components needed for its Qt Quick/QML and PDF functionality. See the official Qt documentation on [package details](https://doc.qt.io/qtforpython-6/package_details.html).

### 5. Run the application

With the virtual environment activated, run:

```powershell
python main.py
```

The application should launch as a desktop window.

The commands above use PowerShell because it was the terminal used during development. **PowerShell is not required.** Windows Command Prompt (CMD) can also be used; the virtual-environment activation command is different:

```bat
.venv\Scripts\activate.bat
```

The installation and launch commands are otherwise the same.

## Data Storage and Backups

HighlighTerms creates and manages its SQLite database locally using Qt's application data location. The database stores saved highlights and vocabulary for the user on that computer.

Highlights are stored in the application's database rather than being written into the original PDF file. The PDF document itself is not a substitute for the application's saved highlight data.

The application does not provide a complete backup or recovery service. **Keep separate backups of your original PDF documents and your HighlighTerms application data.** Do not rely on this application as your only copy of important documents or saved vocabulary/highlights. The database may be lost if the application's local data is deleted, the computer fails, or the storage device is damaged.

## Important Notes and Disclaimer

- **Active development:** HighlighTerms is an actively developed project. Features, behavior, and compatibility may change. Bugs or data loss are possible.
- **Use at your own responsibility:** The application is provided as-is, without a guarantee that it will be suitable for every document, workflow, or purpose. Users are responsible for deciding whether it is appropriate for their needs.
- **Back up your files:** Users are responsible for maintaining independent backups of their PDFs and application database. Always retain the original documents.
- **Dictionary lookup and internet use:** Dictionary lookup requires an internet connection. The selected word or short term is sent to FreeDictionaryAPI to retrieve an entry. Do not submit sensitive or confidential text unless you are comfortable sending that selected text to the external service and have reviewed its applicable terms.
- **Dictionary results:** Definitions and examples are provided by an external data source. They may be incomplete, inaccurate, or unavailable for some words and phrases. Verify information independently when accuracy is important.
- **Document rights and privacy:** Users are responsible for ensuring that they have the right to open and use their PDF documents and for protecting confidential or sensitive documents on their devices.

## AI-Assisted Development Acknowledgment

AI tools, including ChatGPT, were used as development aids during the creation of HighlighTerms. They assisted with programming explanations, code drafting and refinement, troubleshooting, and documentation. The project maintainer directed the development, integrated changes, reviewed the implementation, and tested the application.

---

## Third-Party Acknowledgments

HighlighTerms builds upon third-party software and services:

- **Qt and PySide6:** The application uses Qt and the official Python bindings for Qt. The Qt-derived QML component retains its original Qt copyright and SPDX license header.
- **FreeDictionaryAPI:** Dictionary lookup is provided by [FreeDictionaryAPI.com](https://freedictionaryapi.com/). The service requires visible attribution.
- **Wiktionary:** Dictionary data is sourced from English Wiktionary and is identified by the API as CC BY-SA 4.0 content, subject to the terms applicable to the individual source material.

See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for additional component, source, licensing, and attribution information.

---

## License

HighlighTerms is licensed under the **GNU General Public License v3.0 (GPL-3.0)**.

You may use, study, modify, and redistribute the project under the terms of the GPLv3. When distributing covered modified versions, you must comply with the license's applicable requirements, including providing recipients with the corresponding source code.

See the [LICENSE](LICENSE) file for the complete license text. Third-party components, libraries, and dictionary content remain subject to their respective licenses and terms.

---
