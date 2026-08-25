import 'package:flutter/material.dart';

import 'screens/pdf_home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const PdfViewerExampleApp());
}

class PdfViewerExampleApp extends StatelessWidget {
  const PdfViewerExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter PDF Viewer',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const PdfHomeScreen(),
    );
  }
}
