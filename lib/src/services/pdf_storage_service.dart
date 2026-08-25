import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfStorageService {
  Future<File> _metadataFile() async {
    final directory = await getApplicationDocumentsDirectory();

    return File(p.join(directory.path, 'pdf_library_metadata.json'));
  }

  Future<Map<String, dynamic>> loadMetadata() async {
    final file = await _metadataFile();

    if (!await file.exists()) {
      return {};
    }

    final content = await file.readAsString();

    if (content.trim().isEmpty) {
      return {};
    }

    return jsonDecode(content) as Map<String, dynamic>;
  }

  Future<void> saveMetadata(Map<String, dynamic> metadata) async {
    final file = await _metadataFile();

    await file.writeAsString(jsonEncode(metadata), flush: true);
  }
}
