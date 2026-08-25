import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pdf_viewer/flutter_pdf_viewer.dart';

void main() {
  test('PdfFileModel creation and copyWith', () {
    final now = DateTime.now();
    final pdf = PdfFileModel(
      path: '/test/sample.pdf',
      name: 'sample.pdf',
      size: 1024,
      modifiedDate: now,
    );

    expect(pdf.name, 'sample.pdf');
    expect(pdf.isFavorite, false);

    final favoritePdf = pdf.copyWith(isFavorite: true);
    expect(favoritePdf.isFavorite, true);
  });

  test('PdfFileUtils filename parsing across platforms', () {
    expect(PdfFileUtils.fileName('C:/Users/Docs/report.pdf'), 'report.pdf');
    expect(PdfFileUtils.fileName('/storage/emulated/0/Download/invoice.pdf'), 'invoice.pdf');
    expect(PdfFileUtils.fileNameWithoutExtension('C:/Users/Docs/report.pdf'), 'report');
  });

  test('PdfFormatUtils byte size formatting', () {
    expect(PdfFormatUtils.formatFileSize(500), '500 B');
    expect(PdfFormatUtils.formatFileSize(2048), '2.0 KB');
    expect(PdfFormatUtils.formatFileSize(5242880), '5.0 MB');
  });
}


