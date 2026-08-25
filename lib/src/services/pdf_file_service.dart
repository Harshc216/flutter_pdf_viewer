import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/utils/pdf_file_utils.dart';
import '../models/pdf_file_model.dart';

class PdfFileService {
  /// Requests runtime storage permissions on Android/iOS if needed to scan local device storage.
  Future<bool> requestStoragePermission() async {
    if (Platform.isAndroid) {
      if (await Permission.manageExternalStorage.isGranted ||
          await Permission.storage.isGranted) {
        return true;
      }
      final storageStatus = await Permission.storage.request();
      if (storageStatus.isGranted) {
        return true;
      }
      final manageStatus = await Permission.manageExternalStorage.request();
      return manageStatus.isGranted;
    } else if (Platform.isIOS) {
      final status = await Permission.photos.request();
      return status.isGranted;
    }
    return true;
  }

  /// Discover platform-specific storage locations where PDFs are commonly stored.
  Future<List<String>> getStorageDirectories() async {
    final paths = <String>{};

    try {
      final docs = await getApplicationDocumentsDirectory();
      paths.add(docs.path);
    } catch (_) {}

    try {
      final downloads = await getDownloadsDirectory();
      if (downloads != null) {
        paths.add(downloads.path);
      }
    } catch (_) {}

    if (Platform.isAndroid) {
      try {
        final extDirs = await getExternalStorageDirectories();
        if (extDirs != null) {
          for (final dir in extDirs) {
            paths.add(dir.path);
          }
        }
      } catch (_) {}

      // Common Android storage paths
      final androidCommon = [
        '/storage/emulated/0',
        '/storage/emulated/0/Download',
        '/storage/emulated/0/Documents',
        '/storage/emulated/0/Download/Telegram',
        '/storage/emulated/0/WhatsApp/Media/WhatsApp Documents',
        '/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/WhatsApp Documents',
      ];
      for (final path in androidCommon) {
        try {
          if (await Directory(path).exists()) {
            paths.add(path);
          }
        } catch (_) {}
      }

      // Check /storage root for SD Cards
      try {
        final storageDir = Directory('/storage');
        if (await storageDir.exists()) {
          final list = await storageDir.list(followLinks: false).toList();
          for (final entity in list) {
            final name = p.basename(entity.path);
            if (name != 'emulated' && name != 'self') {
              paths.add(entity.path);
            }
          }
        }
      } catch (_) {}
    } else if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      // Desktop user directories
      final userProfile =
          Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
      if (userProfile != null && userProfile.isNotEmpty) {
        final desktopDirs = [
          p.join(userProfile, 'Downloads'),
          p.join(userProfile, 'Documents'),
          p.join(userProfile, 'Desktop'),
        ];
        for (final dirPath in desktopDirs) {
          try {
            if (await Directory(dirPath).exists()) {
              paths.add(dirPath);
            }
          } catch (_) {}
        }
      }
    }

    return paths.toList();
  }

  /// Opens the native system file picker to let the user select any PDF file from device storage.
  Future<PdfFileModel?> pickPdfFile() async {
    try {
      final result = await FilePickerPlatform.instance.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result.isNotEmpty && result.first.path != null) {
        final filePath = result.first.path!;
        final file = File(filePath);
        final stat = await file.stat();
        return PdfFileModel(
          path: filePath,
          name: PdfFileUtils.fileName(filePath),
          size: stat.size,
          modifiedDate: stat.modified,
        );
      }
    } catch (_) {}
    return null;
  }

  /// Creates a sample PDF file in the application documents directory for testing purposes.
  Future<PdfFileModel> createSamplePdf({String? customName}) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final name = customName ?? 'Sample_PDF_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(p.join(docsDir.path, name));

    const pdfContent = '''%PDF-1.4
1 0 obj <>/Type/Catalog>> endobj
2 0 obj <>/Type/Pages>> endobj
3 0 obj <>/Type/Page/Parent 2 0 R/MediaBox[0 0 612 792]/Contents 4 0 R>> endobj
4 0 obj <>/Length 44>> stream
BT
/F1 24 Tf
100 700 Td
(Hello PDF Viewer!) Tj
ET
endstream endobj
xref
0 5
0000000000 65535 f 
0000000009 00000 n 
0000000058 00000 n 
0000000115 00000 n 
0000000214 00000 n 
trailer <>/Size 5>>
startxref
307
%%EOF''';

    await file.writeAsString(pdfContent);
    final stat = await file.stat();

    return PdfFileModel(
      path: file.path,
      name: name,
      size: stat.size,
      modifiedDate: stat.modified,
    );
  }

  /// Scan all discovered device storage locations recursively.
  Future<List<PdfFileModel>> scanAllStorageLocations({
    List<String>? customDirectories,
    bool recursive = true,
    int maxDepth = 4,
  }) async {
    await requestStoragePermission();

    final dirs = customDirectories ?? await getStorageDirectories();
    final pdfMap = <String, PdfFileModel>{};

    for (final dirPath in dirs) {
      final files = await scanDirectory(
        dirPath,
        recursive: recursive,
        maxDepth: maxDepth,
      );
      for (final pdf in files) {
        pdfMap[pdf.path] = pdf;
      }
    }

    return pdfMap.values.toList();
  }

  /// Scan a single directory, optionally traversing subfolders up to [maxDepth].
  Future<List<PdfFileModel>> scanDirectory(
    String directoryPath, {
    bool recursive = true,
    int maxDepth = 4,
  }) async {
    final directory = Directory(directoryPath);

    if (!await directory.exists()) {
      return [];
    }

    final pdfFiles = <PdfFileModel>[];

    await _traverseDirectory(
      directory,
      pdfFiles,
      currentDepth: 0,
      maxDepth: recursive ? maxDepth : 0,
    );

    return pdfFiles;
  }

  Future<void> _traverseDirectory(
    Directory dir,
    List<PdfFileModel> pdfFiles, {
    required int currentDepth,
    required int maxDepth,
  }) async {
    if (currentDepth > maxDepth) return;

    try {
      final entities = await dir.list(followLinks: false).toList();
      for (final entity in entities) {
        final path = entity.path;

        if (path.toLowerCase().endsWith('.pdf')) {
          try {
            final stat = await entity.stat();
            pdfFiles.add(
              PdfFileModel(
                path: path,
                name: PdfFileUtils.fileName(path),
                size: stat.size,
                modifiedDate: stat.modified,
              ),
            );
          } catch (_) {}
        } else if (currentDepth < maxDepth) {
          final isDir = entity is Directory || FileSystemEntity.isDirectorySync(path);
          if (isDir) {
            final dirName = p.basename(path);
            if (dirName.startsWith('.') ||
                dirName.startsWith('\$') ||
                dirName == 'node_modules' ||
                dirName == 'Android') {
              continue;
            }
            await _traverseDirectory(
              Directory(path),
              pdfFiles,
              currentDepth: currentDepth + 1,
              maxDepth: maxDepth,
            );
          }
        }
      }
    } catch (_) {
      // Ignore unreadable or permission-restricted folders
    }
  }



  Future<void> renameFile(String oldPath, String newName) async {
    final oldFile = File(oldPath);

    if (!await oldFile.exists()) {
      throw Exception('PDF file does not exist.');
    }

    final directory = oldFile.parent;
    final newPath = p.join(directory.path, '$newName.pdf');

    await oldFile.rename(newPath);
  }

  Future<void> deleteFile(String path) async {
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }
}

