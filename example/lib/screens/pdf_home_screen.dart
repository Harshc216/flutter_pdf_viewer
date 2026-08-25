import 'package:flutter/material.dart';
import 'package:flutter_pdf_viewer/flutter_pdf_viewer.dart';


import '../widgets/pdf_more_sheet.dart';
import 'pdf_details_screen.dart';
import 'pdf_favorites_screen.dart';
import 'pdf_recent_screen.dart';
import 'pdf_view_screen.dart';

class PdfHomeScreen extends StatefulWidget {
  const PdfHomeScreen({super.key});

  @override
  State<PdfHomeScreen> createState() => _PdfHomeScreenState();
}

class _PdfHomeScreenState extends State<PdfHomeScreen> {
  late final PdfLibraryController _controller;

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    _controller = PdfLibraryController();

    _initialize();
  }

  Future<void> _initialize() async {
    await _controller.loadFromStorage();

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _getTitle(),
            ),
            actions: [
              if (_currentIndex == 0) ...[
                PdfSortMenu(
                  value: _controller.sortType,
                  onChanged: _controller.setSortType,
                ),
                PdfViewToggle(
                  value: _controller.viewType,
                  onChanged: _controller.setViewType,
                ),
                IconButton(
                  icon: const Icon(Icons.folder_open),
                  onPressed: () => _controller.pickAndAddPdf(),
                  tooltip: 'Pick PDF File',
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => _controller.refresh(),
                  tooltip: 'Rescan Storage',
                ),
              ],
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => _controller.refresh(),
            child: _buildCurrentPage(),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _controller.pickAndAddPdf(),
            icon: const Icon(Icons.add),
            label: const Text('Pick PDF'),
          ),
          bottomNavigationBar: NavigationBar(

            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.folder_outlined),
                selectedIcon: Icon(Icons.folder),
                label: 'All PDFs',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite),
                label: 'Favorites',
              ),
              NavigationDestination(
                icon: Icon(Icons.history),
                selectedIcon: Icon(Icons.history),
                label: 'Recent',
              ),
            ],
          ),
        );
      },
    );
  }


  String _getTitle() {
    switch (_currentIndex) {
      case 1:
        return 'Favorites';

      case 2:
        return 'Recent';

      default:
        return 'PDF Library';
    }
  }

  Widget _buildCurrentPage() {
    switch (_currentIndex) {
      case 1:
        return PdfFavoritesScreen(
          controller: _controller,
          onPdfTap: _openPdf,
          onMore: _showMoreOptions,
        );

      case 2:
        return PdfRecentScreen(
          controller: _controller,
          onPdfTap: _openPdf,
          onMore: _showMoreOptions,
        );

      default:
        return _buildAllPdfScreen();
    }
  }

  Widget _buildAllPdfScreen() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            8,
          ),
          child: PdfSearchBar(
            onChanged: _controller.setSearchQuery,
          ),
        ),
        Expanded(
          child: _buildPdfContent(),
        ),
      ],
    );
  }

  Widget _buildPdfContent() {
    if (_controller.isLoading) {
      return const PdfLoading();
    }

    if (_controller.errorMessage != null) {
      return PdfErrorView(
        message: _controller.errorMessage!,
        onRetry: () => _controller.refresh(),
      );
    }


    final files = _controller.filteredFiles;

    if (files.isEmpty) {
      return PdfEmptyState(
        message: 'No PDF files found in storage',
        onPickPdf: () => _controller.pickAndAddPdf(),
        onCreateSample: () => _controller.createAndAddSamplePdf(),
      );
    }


    if (_controller.viewType == PdfViewType.grid) {
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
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
              _controller.toggleFavorite(pdf);
            },
          );
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(
        vertical: 8,
      ),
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
          onTap: () => _openPdf(pdf),
          onFavorite: () {
            _controller.toggleFavorite(pdf);
          },
          onMore: () {
            _showMoreOptions(pdf);
          },
        );
      },
    );
  }

  Future<void> _openPdf(
    PdfFileModel pdf,
  ) async {
    await _controller.markAsOpened(pdf);

    if (!mounted) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) {
          return PdfViewScreen(
            pdf: pdf,
          );
        },
      ),
    );
  }

  void _showMoreOptions(
    PdfFileModel pdf,
  ) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return PdfMoreSheet(
          pdf: pdf,
          controller: _controller,
          onOpen: () {
            Navigator.pop(context);

            _openPdf(pdf);
          },
          onDetails: () {
            Navigator.pop(context);

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) {
                  return PdfDetailsScreen(
                    pdf: pdf,
                    controller: _controller,
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
