import 'dart:io';

import '../core/utils/pdf_file_utils.dart';
import '../models/pdf_file_model.dart';

class PdfFileService {
  Future<List<PdfFileModel>> scanDirectory(String directoryPath) async {
    final directory = Directory(directoryPath);

    if (!await directory.exists()) {
      return [];
    }

    final entities = await directory.list().toList();

    final pdfFiles = <PdfFileModel>[];

    for (final entity in entities) {
      if (!PdfFileUtils.isPdf(entity)) {
        continue;
      }

      final file = File(entity.path);

      final stat = await file.stat();

      pdfFiles.add(
        PdfFileModel(
          path: file.path,
          name: PdfFileUtils.fileName(file.path),
          size: stat.size,
          modifiedDate: stat.modified,
        ),
      );
    }

    return pdfFiles;
  }

  Future<void> renameFile(String oldPath, String newName) async {
    final oldFile = File(oldPath);

    if (!await oldFile.exists()) {
      throw Exception('PDF file does not exist.');
    }

    final directory = oldFile.parent;

    final newPath = '${directory.path}${Platform.pathSeparator}$newName.pdf';

    await oldFile.rename(newPath);
  }

  Future<void> deleteFile(String path) async {
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }
}
