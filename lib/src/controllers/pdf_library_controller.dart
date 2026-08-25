import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../core/enums/pdf_sort_type.dart';
import '../core/enums/pdf_view_type.dart';
import '../models/pdf_file_model.dart';
import '../services/pdf_file_service.dart';
import '../services/pdf_storage_service.dart';

class PdfLibraryController extends ChangeNotifier {
  PdfLibraryController({
    PdfFileService? fileService,
    PdfStorageService? storageService,
  })  : _fileService = fileService ?? PdfFileService(),
        _storageService = storageService ?? PdfStorageService();

  final PdfFileService _fileService;
  final PdfStorageService _storageService;

  final List<PdfFileModel> _files = [];
  final List<String> _scannedDirectories = [];

  List<PdfFileModel> get files => List.unmodifiable(_files);
  List<String> get scannedDirectories => List.unmodifiable(_scannedDirectories);

  List<PdfFileModel> get favorites {
    return _files.where((file) => file.isFavorite).toList();
  }

  List<PdfFileModel> get recentFiles {
    final result = _files.where((file) => file.lastOpened != null).toList();
    result.sort((a, b) => b.lastOpened!.compareTo(a.lastOpened!));
    return result;
  }

  bool isLoading = false;
  String? errorMessage;
  String searchQuery = '';
  PdfSortType sortType = PdfSortType.nameAscending;
  PdfViewType viewType = PdfViewType.list;

  List<PdfFileModel> get filteredFiles {
    final result = _files.where((file) {
      return file.name.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    _sort(result);
    return result;
  }

  /// Automatically discovers and scans all device storage locations for PDF files.
  Future<void> loadFromStorage({
    List<String>? customDirectories,
    bool recursive = true,
    int maxDepth = 4,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final dirs = customDirectories ?? await _fileService.getStorageDirectories();
      _scannedDirectories.clear();
      _scannedDirectories.addAll(dirs);

      final scannedFiles = await _fileService.scanAllStorageLocations(
        customDirectories: dirs,
        recursive: recursive,
        maxDepth: maxDepth,
      );

      final metadata = await _storageService.loadMetadata();

      _files.clear();
      for (final file in scannedFiles) {
        final data = metadata[file.path];
        if (data is Map<String, dynamic>) {
          _files.add(
            file.copyWith(
              isFavorite: data['isFavorite'] as bool? ?? false,
              lastOpened: data['lastOpened'] == null
                  ? null
                  : DateTime.tryParse(data['lastOpened'].toString()),
            ),
          );
        } else {
          _files.add(file);
        }
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Scans a single directory for PDF files.
  Future<void> loadFiles(
    String directoryPath, {
    bool recursive = true,
    int maxDepth = 4,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      _scannedDirectories.clear();
      _scannedDirectories.add(directoryPath);

      final scannedFiles = await _fileService.scanDirectory(
        directoryPath,
        recursive: recursive,
        maxDepth: maxDepth,
      );

      final metadata = await _storageService.loadMetadata();

      _files.clear();
      for (final file in scannedFiles) {
        final data = metadata[file.path];
        if (data is Map<String, dynamic>) {
          _files.add(
            file.copyWith(
              isFavorite: data['isFavorite'] as bool? ?? false,
              lastOpened: data['lastOpened'] == null
                  ? null
                  : DateTime.tryParse(data['lastOpened'].toString()),
            ),
          );
        } else {
          _files.add(file);
        }
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Re-scans previously loaded storage directories.
  Future<void> refresh() async {
    if (_scannedDirectories.isEmpty) {
      await loadFromStorage();
    } else {
      await loadFromStorage(customDirectories: _scannedDirectories);
    }
  }

  /// Opens native file picker to select a PDF and adds it to the library.
  Future<PdfFileModel?> pickAndAddPdf() async {
    final pdf = await _fileService.pickPdfFile();
    if (pdf != null) {
      final index = _files.indexWhere((item) => item.path == pdf.path);
      if (index == -1) {
        _files.add(pdf);
      } else {
        _files[index] = pdf;
      }
      await _saveMetadata();
      notifyListeners();
    }
    return pdf;
  }

  /// Creates a sample PDF file and adds it to the library.
  Future<PdfFileModel> createAndAddSamplePdf({String? name}) async {
    final pdf = await _fileService.createSamplePdf(customName: name);
    final index = _files.indexWhere((item) => item.path == pdf.path);
    if (index == -1) {
      _files.add(pdf);
    } else {
      _files[index] = pdf;
    }
    await _saveMetadata();
    notifyListeners();
    return pdf;
  }


  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  void setSortType(PdfSortType value) {
    sortType = value;
    notifyListeners();
  }

  void setViewType(PdfViewType value) {
    viewType = value;
    notifyListeners();
  }

  Future<void> toggleFavorite(PdfFileModel file) async {
    final index = _files.indexWhere((item) => item.path == file.path);

    if (index == -1) {
      return;
    }

    final updated = file.copyWith(isFavorite: !file.isFavorite);

    _files[index] = updated;

    await _saveMetadata();

    notifyListeners();
  }

  Future<void> markAsOpened(PdfFileModel file) async {
    final index = _files.indexWhere((item) => item.path == file.path);

    if (index == -1) {
      return;
    }

    _files[index] = file.copyWith(lastOpened: DateTime.now());

    await _saveMetadata();

    notifyListeners();
  }

  Future<void> rename(PdfFileModel file, String newName) async {
    await _fileService.renameFile(file.path, newName);

    final index = _files.indexWhere((item) => item.path == file.path);
    if (index != -1) {
      final oldFile = _files[index];
      final dir = File(oldFile.path).parent.path;
      final newPath = p.join(dir, '$newName.pdf');
      _files[index] = oldFile.copyWith(
        path: newPath,
        name: '$newName.pdf',
      );
      await _saveMetadata();
      notifyListeners();
    }
  }

  Future<void> delete(PdfFileModel file) async {
    await _fileService.deleteFile(file.path);

    _files.removeWhere((item) => item.path == file.path);

    await _saveMetadata();

    notifyListeners();
  }

  Future<void> _saveMetadata() async {
    final metadata = <String, dynamic>{};

    for (final file in _files) {
      metadata[file.path] = {
        'isFavorite': file.isFavorite,
        'lastOpened': file.lastOpened?.toIso8601String(),
      };
    }

    await _storageService.saveMetadata(metadata);
  }

  void _sort(List<PdfFileModel> list) {
    switch (sortType) {
      case PdfSortType.nameAscending:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );

      case PdfSortType.nameDescending:
        list.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );

      case PdfSortType.dateNewest:
        list.sort((a, b) => b.modifiedDate.compareTo(a.modifiedDate));

      case PdfSortType.dateOldest:
        list.sort((a, b) => a.modifiedDate.compareTo(b.modifiedDate));

      case PdfSortType.sizeLargest:
        list.sort((a, b) => b.size.compareTo(a.size));

      case PdfSortType.sizeSmallest:
        list.sort((a, b) => a.size.compareTo(b.size));
    }
  }
}

