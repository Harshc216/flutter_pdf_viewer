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
}

