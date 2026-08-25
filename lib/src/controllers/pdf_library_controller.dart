import 'package:flutter/foundation.dart';

import '../core/enums/pdf_sort_type.dart';
import '../core/enums/pdf_view_type.dart';
import '../models/pdf_file_model.dart';
import '../services/pdf_file_service.dart';
import '../services/pdf_storage_service.dart';

class PdfLibraryController extends ChangeNotifier {
  PdfLibraryController({
    PdfFileService? fileService,
    PdfStorageService? storageService,
  }) : _fileService = fileService ?? PdfFileService(),
       _storageService = storageService ?? PdfStorageService();

  final PdfFileService _fileService;
  final PdfStorageService _storageService;

  final List<PdfFileModel> _files = [];

  List<PdfFileModel> get files => List.unmodifiable(_files);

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

  Future<void> loadFiles(String directoryPath) async {
    try {
      isLoading = true;
      errorMessage = null;

      notifyListeners();

      final scannedFiles = await _fileService.scanDirectory(directoryPath);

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

    await _refreshFile(file);
  }

  Future<void> delete(PdfFileModel file) async {
    await _fileService.deleteFile(file.path);

    _files.removeWhere((item) => item.path == file.path);

    await _saveMetadata();

    notifyListeners();
  }

  Future<void> _refreshFile(PdfFileModel oldFile) async {
    final index = _files.indexWhere((item) => item.path == oldFile.path);

    if (index != -1) {
      _files.removeAt(index);
    }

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
