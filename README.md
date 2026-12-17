# HighlighTerms
A Python-based PDF reader built with PySide6 and Qt PDF, featuring text highlighting that activates a dictionary note, and SQLite-powered storage of saved vocabulary.

## Overview

**HighlighTerms** is a desktop PDF reader designed to make reading, studying, and building vocabulary more interactive.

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


## Getting Started

HighlighTerms is currently developed and tested on Windows.

Instructions for installing dependencies and running the application from source will be added as the project setup is finalized.

The application manages its SQLite database locally on each user's computer.

## Third-Party Acknowledgments

HighlighTerms builds upon the work of several third-party projects and services.

### Qt and PySide6

PDF functionality and application components are built using **Qt** and **PySide6**, the official Python bindings for Qt.

-   [Qt Official Website](https://www.qt.io/)
-   [Qt for Python Documentation](https://doc.qt.io/qtforpython-6/)
-   [Qt PDF Documentation](https://doc.qt.io/qt-6/qtpdf-index.html)

Qt and PySide6 components retain their respective copyright notices and applicable licensing terms. 

<!--
See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for additional information.
-->

### FreeDictionaryAPI

Dictionary lookup functionality uses [FreeDictionaryAPI.com](https://freedictionaryapi.com/), which provides structured dictionary data sourced from English Wiktionary.

We acknowledge FreeDictionaryAPI as the service used to retrieve dictionary entries. Please refer to its website for API documentation and applicable usage terms.

### Wiktionary

Dictionary content is sourced from [English Wiktionary](https://en.wiktionary.org/).

Wiktionary content is made available under applicable free-content licenses, including the [Creative Commons Attribution-ShareAlike 4.0 International License (CC BY-SA 4.0)](https://creativecommons.org/licenses/by-sa/4.0/), subject to the terms applicable to individual content.

HighlighTerms provides source attribution and links to relevant original entries where available.
<!--
Further third-party licensing and attribution information will be maintained in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
-->

## License

HighlighTerms is licensed under the **GNU General Public License v3.0 (GPL-3.0)**.

You may use, study, modify, and redistribute the project under the terms of the GPLv3. When distributing covered modified versions, you must comply with the license's applicable requirements, including providing recipients with the corresponding source code.
<!--
See the [LICENSE](LICENSE) file for the complete license text.
-->

Third-party components, libraries, and dictionary content remain subject to their respective licenses and terms. The HighlighTerms license does not replace or override those obligations.

<!--
------------------------------------------------------------------------

**HighlighTerms** --- Making PDF reading, highlighting, and vocabulary building work together.
-->
