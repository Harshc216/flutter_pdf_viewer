import 'package:flutter/material.dart';

import '../models/pdf_file_model.dart';

/// A widget that overlays an A-Z fast scroller sidebar on the right of a list/grid view.
/// Tapping or dragging along the alphabet sidebar scrolls the view to PDF files starting with that letter.
/// As the user scrolls through the list manually, the sidebar dynamically highlights the active letter.
class PdfAlphabetScroller extends StatefulWidget {
  const PdfAlphabetScroller({
    super.key,
    required this.files,
    required this.scrollController,
    required this.child,
    this.enabled = true,
  });

  final List<PdfFileModel> files;
  final ScrollController scrollController;
  final Widget child;
  final bool enabled;

  @override
  State<PdfAlphabetScroller> createState() => _PdfAlphabetScrollerState();
}

class _PdfAlphabetScrollerState extends State<PdfAlphabetScroller> {
  static const List<String> _alphabet = [
    '#',
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I',
    'J',
    'K',
    'L',
    'M',
    'N',
    'O',
    'P',
    'Q',
    'R',
    'S',
    'T',
    'U',
    'V',
    'W',
    'X',
    'Y',
    'Z',
  ];

  String? _selectedLetter;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant PdfAlphabetScroller oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_onScroll);
      widget.scrollController.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (_isDragging || widget.files.isEmpty || !widget.scrollController.hasClients) {
      return;
    }

    final maxScroll = widget.scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return;

    final currentOffset = widget.scrollController.offset.clamp(0.0, maxScroll);
    final fraction = currentOffset / maxScroll;
    final total = widget.files.length;
    final estimatedIndex = (fraction * (total - 1)).round().clamp(0, total - 1);

    final file = widget.files[estimatedIndex];
    final firstChar = file.name.trim().isNotEmpty
        ? file.name.trim()[0].toUpperCase()
        : '';

    final letter = _alphabet.contains(firstChar) ? firstChar : '#';
    if (_selectedLetter != letter) {
      setState(() {
        _selectedLetter = letter;
      });
    }
  }

  void _onLetterSelected(String letter) {
    if (widget.files.isEmpty) return;

    setState(() {
      _selectedLetter = letter;
      _isDragging = true;
    });

    _scrollToLetter(letter);
  }

  void _scrollToLetter(String letter) {
    if (widget.files.isEmpty || !widget.scrollController.hasClients) return;

    int targetIndex = -1;

    if (letter == '#') {
      targetIndex = 0;
    } else {
      // Find first file that starts with this letter
      targetIndex = widget.files.indexWhere((file) {
        final firstChar = file.name.trim().isNotEmpty
            ? file.name.trim()[0].toUpperCase()
            : '';
        return firstChar == letter;
      });

      // If not found, find the next available letter in alphabet order
      if (targetIndex == -1) {
        final letterIndex = _alphabet.indexOf(letter);
        for (int i = letterIndex + 1; i < _alphabet.length; i++) {
          final nextChar = _alphabet[i];
          targetIndex = widget.files.indexWhere((file) {
            final firstChar = file.name.trim().isNotEmpty
                ? file.name.trim()[0].toUpperCase()
                : '';
            return firstChar == nextChar;
          });
          if (targetIndex != -1) break;
        }
      }

      // If still not found, jump to bottom
      if (targetIndex == -1) {
        targetIndex = widget.files.length - 1;
      }
    }

    if (targetIndex != -1 && widget.scrollController.hasClients) {
      final maxScroll = widget.scrollController.position.maxScrollExtent;
      final total = widget.files.length;
      final targetFraction = total > 1 ? targetIndex / (total - 1) : 0.0;
      final targetOffset = (targetFraction * maxScroll).clamp(0.0, maxScroll);

      widget.scrollController.jumpTo(targetOffset);
    }
  }

  void _handlePan(Offset globalPosition, RenderBox renderBox) {
    final localPosition = renderBox.globalToLocal(globalPosition);
    final height = renderBox.size.height;
    if (height <= 0) return;

    final itemHeight = height / _alphabet.length;
    final index =
        (localPosition.dy / itemHeight).floor().clamp(0, _alphabet.length - 1);
    final letter = _alphabet[index];

    if (_selectedLetter != letter) {
      _onLetterSelected(letter);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || widget.files.isEmpty) {
      return widget.child;
    }

    return Stack(
      children: [
        widget.child,
        // Right side alphabet bar
        Positioned(
          right: 2,
          top: 8,
          bottom: 8,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragStart: (details) {
                  final renderBox = context.findRenderObject() as RenderBox?;
                  if (renderBox != null) {
                    _handlePan(details.globalPosition, renderBox);
                  }
                },
                onVerticalDragUpdate: (details) {
                  final renderBox = context.findRenderObject() as RenderBox?;
                  if (renderBox != null) {
                    _handlePan(details.globalPosition, renderBox);
                  }
                },
                onVerticalDragEnd: (_) {
                  setState(() {
                    _isDragging = false;
                  });
                },
                onTapDown: (details) {
                  final renderBox = context.findRenderObject() as RenderBox?;
                  if (renderBox != null) {
                    _handlePan(details.globalPosition, renderBox);
                  }
                },
                onTapUp: (_) {
                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (mounted) {
                      setState(() {
                        _isDragging = false;
                      });
                    }
                  });
                },
                child: Container(
                  width: 24,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface.withAlpha(200),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(20),
                        blurRadius: 4,
                        offset: const Offset(-1, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _alphabet.map((letter) {
                      final isSelected = _selectedLetter == letter;
                      return Expanded(
                        child: Center(
                          child: Text(
                            letter,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withAlpha(150),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ),
        // Floating letter bubble while dragging/tapping
        if (_isDragging && _selectedLetter != null)
          Center(
            child: Material(
              elevation: 6,
              shape: const CircleBorder(),
              color: Theme.of(context).colorScheme.primary,
              child: Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                child: Text(
                  _selectedLetter!,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
