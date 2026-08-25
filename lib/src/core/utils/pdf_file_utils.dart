import 'dart:io';

class PdfFileUtils {
  PdfFileUtils._();

  static bool isPdf(FileSystemEntity entity) {
    if (entity is! File) {
      return false;
    }

    return entity.path.toLowerCase().endsWith('.pdf');
  }

  static String fileName(String path) {
    return path.split(Platform.pathSeparator).last;
  }

  static String fileNameWithoutExtension(String path) {
    final name = fileName(path);

    if (name.toLowerCase().endsWith('.pdf')) {
      return name.substring(0, name.length - 4);
    }

    return name;
  }
}
