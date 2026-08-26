# flutter_pdf_viewer

[![Flutter Version](https://img.shields.io/badge/Flutter-%3E%3D3.0.0-blue.svg)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-orange.svg)](#)

**flutter_pdf_viewer** is a premium, highly customizable, and interactive local PDF library management and viewing solution for Flutter. It features automatic local storage discovery, an interactive A–Z draggable fast scroller, smooth grid and list view toggles, real-time search, multi-criteria sorting, persistent favorites & recent history tracking, native file management (rename, delete, share), and seamless pull-to-refresh integration.

---

## 📷 Preview

<p align="center">
  <img src="assets/pdf_viewer.gif" alt="PDF Viewer Preview" width="320"/>
</p>

*A premium local PDF library manager featuring automatic storage discovery, interactive A–Z fast scroller, smooth grid/list views, real-time search, sorting, and native PDF file operations.*

---

## ✨ Features

- **📂 Automatic Local Storage Scanner**
  - Automatically discovers device storage paths (Documents, Downloads, External Storage, common Android paths, SD card, Desktop directories) and recursively scans for `.pdf` files.
- **🔤 Interactive A–Z Fast Scroller**
  - Draggable right-side alphabet bar (`PdfAlphabetScroller`) featuring a floating letter bubble indicator and live scroll reflection (automatically highlights the active section letter as you scroll through the list).
- **📱 Flexible List & Grid Views**
  - Seamlessly switch between a detailed list tile view (`PdfListTile`) and a compact grid card view (`PdfGridCard`).
- **🔍 Instant Search & Multi-Sorting**
  - Filter PDF files in real-time with `PdfSearchBar`. Sort by Name (Ascending/Descending), Date (Newest/Oldest), or File Size (Largest/Smallest) via `PdfSortMenu`.
- **⭐ Favorites & Recent History**
  - Built-in management for Favorites and Recently Opened PDFs, backed by persistent local storage metadata (`PdfStorageService`).
- **🛠️ Native File Operations**
  - Rename, delete, and share PDF files natively (`PdfShareService`) with customizable bottom sheets (`PdfMoreSheet`) and detailed file metadata screens (`PdfDetailsScreen`).
- **🔄 Pull-to-Refresh Support**
  - Native `RefreshIndicator` integration across empty states, error views, and list layouts to dynamically re-scan device storage locations on demand.

---

## 📦 Installation

To use this library in your Flutter project, add it to your `pubspec.yaml` dependencies:

```yaml
dependencies:
  flutter:
    sdk: flutter
  # From pub.dev
  flutter_pdf_viewer: ^0.0.1
```

Or reference it directly from a Git repository:

```yaml
dependencies:
  flutter_pdf_viewer:
    git:
      url: https://github.com/your_username/flutter_pdf_viewer.git
      ref: main
```

### Platform Permissions

#### Android
Add external storage permissions to your `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE" />
```

#### iOS
Add permission descriptions to your `ios/Runner/Info.plist`:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>This app requires permission to access files and PDFs on your device.</string>
```

---

## 🚀 Usage

Import the package in your Dart code:

```dart
import 'package:flutter_pdf_viewer/flutter_pdf_viewer.dart';
```

### 1. Complete PDF Library Manager
Initialize `PdfLibraryController` and build a complete PDF library interface with search, sorting, and pull-to-refresh:

```dart
class MyPdfLibraryScreen extends StatefulWidget {
  const MyPdfLibraryScreen({super.key});

  @override
  State<MyPdfLibraryScreen> createState() => _MyPdfLibraryScreenState();
}

class _MyPdfLibraryScreenState extends State<MyPdfLibraryScreen> {
  late final PdfLibraryController _controller;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _controller = PdfLibraryController();
    _scrollController = ScrollController();
    _controller.loadFromStorage();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final files = _controller.filteredFiles;

        return Scaffold(
          appBar: AppBar(
            title: const Text('PDF Library'),
            actions: [
              PdfSortMenu(
                value: _controller.sortType,
                onChanged: _controller.setSortType,
              ),
              PdfViewToggle(
                value: _controller.viewType,
                onChanged: _controller.setViewType,
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => _controller.refresh(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: PdfSearchBar(
                    onChanged: _controller.setSearchQuery,
                  ),
                ),
                Expanded(
                  child: files.isEmpty
                      ? const PdfEmptyState(message: 'No PDF files found')
                      : PdfAlphabetScroller(
                          files: files,
                          scrollController: _scrollController,
                          child: ListView.separated(
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: files.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final pdf = files[index];
                              return PdfListTile(
                                pdf: pdf,
                                onTap: () => _openPdf(pdf),
                                onFavorite: () => _controller.toggleFavorite(pdf),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openPdf(PdfFileModel pdf) {
    _controller.markAsOpened(pdf);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewScreen(pdf: pdf),
      ),
    );
  }
}
```

### 2. Standalone A–Z Fast Scroller
You can wrap any `ListView` or `GridView` with `PdfAlphabetScroller` to enable draggable A–Z scrolling and floating preview bubbles:

```dart
PdfAlphabetScroller(
  files: pdfFilesList,
  scrollController: myScrollController,
  child: ListView.builder(
    controller: myScrollController,
    itemCount: pdfFilesList.length,
    itemBuilder: (context, index) => PdfListTile(pdf: pdfFilesList[index]),
  ),
)
```

### 3. Displaying Empty & Error States
`PdfEmptyState` and `PdfErrorView` are built to be scrollable so pull-to-refresh gestures work seamlessly even when no files exist:

```dart
// Empty State
PdfEmptyState(
  message: 'No PDF files found in storage',
  onCreateSample: () => _controller.createAndAddSamplePdf(),
)

// Error State
PdfErrorView(
  message: 'Failed to access storage',
  onRetry: () => _controller.refresh(),
)
```

---

## 🛠️ API Reference

### `PdfLibraryController` Methods & Properties:

| Method / Property | Type | Description |
| :--- | :--- | :--- |
| `loadFromStorage()` | `Future<void>` | Automatically scans device storage for PDF files. |
| `refresh()` | `Future<void>` | Re-discovers storage paths and rescans PDF files. |
| `toggleFavorite(file)` | `Future<void>` | Toggles favorite status for a given PDF file. |
| `markAsOpened(file)` | `Future<void>` | Updates the `lastOpened` DateTime timestamp for recent history. |
| `rename(file, newName)`| `Future<void>` | Renames a PDF file on local device storage. |
| `delete(file)` | `Future<void>` | Deletes a PDF file from local storage. |
| `files` | `List<PdfFileModel>` | List of all discovered PDF files. |
| `filteredFiles` | `List<PdfFileModel>` | Filtered and sorted PDF files matching search & sort settings. |
| `favorites` | `List<PdfFileModel>` | List of favorite PDF files. |
| `recentFiles` | `List<PdfFileModel>` | List of recently opened PDF files sorted by date. |
| `sortType` | `PdfSortType` | Current sorting criteria (`nameAscending`, `dateNewest`, etc.). |
| `viewType` | `PdfViewType` | Current view layout (`list` or `grid`). |

### `PdfAlphabetScroller` properties:

| Property | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `files` | `List<PdfFileModel>` | *Required* | List of PDF file models. |
| `scrollController` | `ScrollController` | *Required* | Scroll controller attached to the list/grid view. |
| `child` | `Widget` | *Required* | Scrollable child widget (`ListView` or `GridView`). |
| `enabled` | `bool` | `true` | Whether the A–Z scroller sidebar is active. |

---

## 📄 License

```lic
MIT License

Copyright (c) 2026 Excelsior Technologies

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
