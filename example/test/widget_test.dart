import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';


void main() {
  testWidgets('PdfViewerExampleApp renders successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const PdfViewerExampleApp());
    expect(find.byType(PdfViewerExampleApp), findsOneWidget);
  });
}

