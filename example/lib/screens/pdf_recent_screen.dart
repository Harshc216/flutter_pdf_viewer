import 'package:flutter/material.dart';
import 'package:flutter_pdf_viewer/flutter_pdf_viewer.dart';

class PdfRecentScreen extends StatefulWidget {
  const PdfRecentScreen({
    super.key,
    required this.controller,
    required this.onPdfTap,
    required this.onMore,
  });

  final PdfLibraryController controller;
  final ValueChanged<PdfFileModel> onPdfTap;
  final ValueChanged<PdfFileModel> onMore;

  @override
  State<PdfRecentScreen> createState() => _PdfRecentScreenState();
}

class _PdfRecentScreenState extends State<PdfRecentScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final files = widget.controller.recentFiles;

    if (files.isEmpty) {
      return const PdfEmptyState(
        message: 'No recently opened PDFs',
      );
    }

    return PdfAlphabetScroller(
      files: files,
      scrollController: _scrollController,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, 8, 28, 8),
        itemCount: files.length,
        separatorBuilder: (_, _) {
          return const Divider(
            height: 1,
          );
        },
        itemBuilder: (context, index) {
          final pdf = files[index];

          return PdfListTile(
            pdf: pdf,
            onTap: () => widget.onPdfTap(pdf),
            onFavorite: () {
              widget.controller.toggleFavorite(pdf);
            },
            onMore: () => widget.onMore(pdf),
          );
        },
      ),
    );
  }
}
