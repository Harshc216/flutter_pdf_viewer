import 'dart:io';
import 'package:share_plus/share_plus.dart';

class PdfShareService {
  Future<void> sharePdf(String path) async {
    final file = File(path);

    if (!await file.exists()) {
      throw Exception('PDF file does not exist.');
    }

    await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
  }
}
