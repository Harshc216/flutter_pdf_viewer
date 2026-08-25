import 'dart:io';
import 'package:path/path.dart' as p;

class PdfFileUtils {
  PdfFileUtils._();

  static bool isPdf(FileSystemEntity entity) {
    return entity.path.toLowerCase().endsWith('.pdf');
  }

  static String fileName(String path) {
    return p.basename(path);
  }

  static String fileNameWithoutExtension(String path) {
    return p.basenameWithoutExtension(path);
  }
}

