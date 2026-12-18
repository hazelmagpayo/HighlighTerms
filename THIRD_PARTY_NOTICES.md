# Third-Party Notices

HighlighTerms uses and incorporates third-party software and services. The notices below identify the components relevant to this project and point to their respective licensing and usage information.

These notices do not replace the original license texts or the terms published by the respective authors and providers. Where a component or data source supplies its own license or attribution information, that information remains applicable.

## 1. Qt and PySide6

HighlighTerms uses **Qt** and **PySide6** (Qt for Python) for its desktop interface, PDF viewing, QML integration, and related application functionality.

- Qt: https://www.qt.io/
- Qt for Python documentation: https://doc.qt.io/qtforpython-6/
- Qt for Python licensing information: https://doc.qt.io/qtforpython-6/licenses.html
- Qt licensing overview: https://doc.qt.io/qt-6/licensing.html
- Qt third-party code notices: https://doc.qt.io/qt-6/licenses-used-in-qt.html

Qt for Python / PySide6 is offered under applicable open-source and commercial licensing options. The license applicable to a particular Qt module or file depends on that component. Consult the official Qt licensing information and the license notices distributed with the relevant component.

### Qt-derived QML component

The file `custom_qml/CustomPdfMultiPageView.qml` is based on Qt's `PdfMultiPageView` QML component and has been adapted for HighlighTerms.

The original Qt copyright and SPDX license header is retained in that file:

```qml
// Copyright (C) 2022 The Qt Company Ltd.
// SPDX-License-Identifier: LicenseRef-Qt-Commercial OR LGPL-3.0-only OR GPL-2.0-only OR GPL-3.0-only
```

The SPDX expression above is reproduced from the source file. It identifies the licensing alternatives stated by Qt for that file; it is not a statement that every Qt component has the same license. Please refer to the file itself and Qt's licensing documentation for the applicable terms.

## 2. FreeDictionaryAPI

HighlighTerms uses **FreeDictionaryAPI** to retrieve English dictionary entries.

- Website and API information: https://freedictionaryapi.com/

FreeDictionaryAPI requires visible attribution to FreeDictionaryAPI.com. Its published attribution guidance also asks downloadable applications to include attribution on their distribution landing page. This repository's README acknowledges the service.

FreeDictionaryAPI states that its dictionary data is sourced from English Wiktionary under the Creative Commons Attribution-ShareAlike 4.0 license (CC BY-SA 4.0). Its API responses provide source information, including links to the relevant source entry and license information where available.

Please consult the provider's current website for its API terms, rate limits, and attribution guidance.

## 3. Wiktionary

Dictionary content retrieved through FreeDictionaryAPI is sourced from **English Wiktionary**.

- English Wiktionary: https://en.wiktionary.org/
- Wiktionary copyright and reuse information: https://en.wiktionary.org/wiki/Wiktionary:Copyrights
- Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0): https://creativecommons.org/licenses/by-sa/4.0/

Wiktionary material is generally made available under CC BY-SA 4.0 and, for some material, other stated terms. The license and attribution applicable to a particular entry or item should be checked at its source. HighlighTerms displays source information and links to source entries when that information is provided by the API.

CC BY-SA 4.0 requires appropriate attribution and imposes ShareAlike conditions on adaptations of covered material. This notice is not a substitute for reviewing the license when reusing or redistributing dictionary content.

## 4. Python and the Python Standard Library

HighlighTerms is written in Python and uses modules from the Python Standard Library, including `sqlite3`, `json`, `hashlib`, `pathlib`, `sys`, and `urllib.parse`.

- Python: https://www.python.org/
- Python license information: https://docs.python.org/3/license.html

The standard-library modules used by the application are included with the Python installation; they are not separate third-party packages that users need to install individually.

## 5. Project license and third-party terms

The HighlighTerms project is distributed under the GNU General Public License version 3.0 (GPL-3.0), as stated in the repository's `LICENSE` file.

The project license does not replace or override the separate licenses, copyright notices, attribution requirements, or terms that apply to Qt, PySide6, FreeDictionaryAPI, Wiktionary content, Python, or other third-party components.

For current and complete terms, consult the linked official sources and the notices distributed with the relevant components.
