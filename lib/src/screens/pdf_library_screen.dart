import 'dart:io';

import 'package:flutter/material.dart';

import '../controllers/pdf_library_controller.dart';
import '../core/enums/pdf_view_type.dart';
import '../models/pdf_file_model.dart';
import '../services/pdf_share_service.dart';
import '../widgets/pdf_empty_state.dart';
import '../widgets/pdf_error_view.dart';
import '../widgets/pdf_grid_card.dart';
import '../widgets/pdf_list_tile.dart';
import '../widgets/pdf_loading.dart';
import '../widgets/pdf_search_bar.dart';
import '../widgets/pdf_sort_menu.dart';
import '../widgets/pdf_view_toggle.dart';
import 'pdf_details_screen.dart';
import 'pdf_viewer_screen.dart';

class PdfLibraryScreen extends StatefulWidget {
  const PdfLibraryScreen({super.key, required this.directoryPath});

  final String directoryPath;

  @override
  State<PdfLibraryScreen> createState() => _PdfLibraryScreenState();
}

class _PdfLibraryScreenState extends State<PdfLibraryScreen> {
  late final PdfLibraryController controller;

  final PdfShareService shareService = PdfShareService();

  @override
  void initState() {
    super.initState();

    controller = PdfLibraryController();

    controller.loadFiles(widget.directoryPath);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('PDF Library'),
            actions: [
              PdfSortMenu(
                value: controller.sortType,
                onChanged: controller.setSortType,
              ),
              PdfViewToggle(
                value: controller.viewType,
                onChanged: controller.setViewType,
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                PdfSearchBar(onChanged: controller.setSearchQuery),
                const SizedBox(height: 16),
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    if (controller.isLoading) {
      return const PdfLoading();
    }

    if (controller.errorMessage != null) {
      return PdfErrorView(
        message: controller.errorMessage!,
        onRetry: () {
          controller.loadFiles(widget.directoryPath);
        },
      );
    }

    final files = controller.filteredFiles;

    if (files.isEmpty) {
      return const PdfEmptyState();
    }

    if (controller.viewType == PdfViewType.grid) {
      return GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.8,
        ),
        itemCount: files.length,
        itemBuilder: (context, index) {
          final pdf = files[index];

          return PdfGridCard(
            pdf: pdf,
            onTap: () => _openPdf(pdf),
            onFavorite: () {
              controller.toggleFavorite(pdf);
            },
          );
        },
      );
    }

    return ListView.separated(
      itemCount: files.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final pdf = files[index];

        return PdfListTile(
          pdf: pdf,
          onTap: () => _openPdf(pdf),
          onFavorite: () {
            controller.toggleFavorite(pdf);
          },
          onMore: () {
            _showOptions(pdf);
          },
        );
      },
    );
  }

  Future<void> _openPdf(PdfFileModel pdf) async {
    await controller.markAsOpened(pdf);

    if (!mounted) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfViewerScreen(filePath: pdf.path, title: pdf.name),
      ),
    );
  }

  void _showOptions(PdfFileModel pdf) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.open_in_new),
                title: const Text('Open'),
                onTap: () {
                  Navigator.pop(context);
                  _openPdf(pdf);
                },
              ),
              ListTile(
                leading: Icon(
                  pdf.isFavorite ? Icons.favorite : Icons.favorite_border,
                ),
                title: Text(
                  pdf.isFavorite ? 'Remove Favorite' : 'Add Favorite',
                ),
                onTap: () {
                  Navigator.pop(context);
                  controller.toggleFavorite(pdf);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('Share'),
                onTap: () async {
                  Navigator.pop(context);
                  await shareService.sharePdf(pdf.path);
                },
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Details'),
                onTap: () {
                  Navigator.pop(context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfDetailsScreen(pdf: pdf),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Delete'),
                onTap: () {
                  Navigator.pop(context);
                  _deletePdf(pdf);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _deletePdf(PdfFileModel pdf) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete PDF?'),
          content: Text('Are you sure you want to delete "${pdf.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await controller.delete(pdf);
    }
  }
}
