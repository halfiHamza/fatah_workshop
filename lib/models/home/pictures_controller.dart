import 'package:fatah_workshop/l10n/l10n.dart';
import 'package:fatah_workshop/models/common/database.dart';
import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'dart:convert';

class PicturesController extends GetxController {
  final SqlDb db = SqlDb();

  static const List<String> pictureColumns = [
    'picture_a',
    'picture_b',
    'picture_c',
  ];

  Future<List<ImageProvider>> loadPictures(int id) async {
    final List<Map> response =
        await db.getPictures(table: "repair", colId: 'id', id: id);
    if (response.isEmpty) {
      return <ImageProvider>[];
    }

    final Map row = response.first;
    final List<ImageProvider> loaded = <ImageProvider>[];
    for (final column in pictureColumns) {
      final Object? value = row[column];
      if (value == null) {
        continue;
      }
      try {
        final Uint8List bytes = Uint8List.fromList(
          base64Decode(value.toString()),
        );
        if (bytes.isNotEmpty) {
          loaded.add(MemoryImage(bytes));
        }
      } catch (_) {
        // Skip corrupt picture data instead of breaking the whole card.
      }
    }
    return loaded;
  }

  Future<void> showPictures({
    required BuildContext context,
    required int id,
    int initialIndex = 0,
  }) async {
    final List<ImageProvider> loaded = await loadPictures(id);
    if (loaded.isEmpty || !context.mounted) {
      return;
    }

    final int start = initialIndex < 0
        ? 0
        : (initialIndex >= loaded.length ? loaded.length - 1 : initialIndex);

    await showDialog<void>(
      context: context,
      useSafeArea: false,
      barrierColor: Colors.black,
      builder: (context) {
        return PictureViewerDialog(
          pictures: List<ImageProvider>.unmodifiable(loaded),
          initialIndex: start,
        );
      },
    );
  }
}

class PictureViewerDialog extends StatefulWidget {
  final List<ImageProvider> pictures;
  final int initialIndex;

  const PictureViewerDialog({
    super.key,
    required this.pictures,
    required this.initialIndex,
  });

  @override
  State<PictureViewerDialog> createState() => _PictureViewerDialogState();
}

class _PictureViewerDialogState extends State<PictureViewerDialog> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex < 0
        ? 0
        : (widget.initialIndex >= widget.pictures.length
            ? widget.pictures.length - 1
            : widget.initialIndex);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    final int target = index < 0
        ? 0
        : (index >= widget.pictures.length ? widget.pictures.length - 1 : index);
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _goToPage(_currentIndex - 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _goToPage(_currentIndex + 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      Navigator.of(context).pop();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _arrow({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    required bool isLeft,
  }) {
    return Positioned(
      top: 0,
      bottom: 0,
      left: isLeft ? 0 : null,
      right: isLeft ? null : 0,
      child: Align(
        alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: CircleAvatar(
            radius: 24,
            backgroundColor: Colors.black54,
            child: IconButton(
              onPressed: onPressed,
              tooltip: tooltip,
              color: Colors.white,
              icon: Icon(icon, size: 28),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasMultiple = widget.pictures.length > 1;

    return Dialog(
      backgroundColor: Colors.black,
      insetPadding: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Focus(
        autofocus: true,
        onKeyEvent: _handleKey,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              scrollBehavior: _PictureScrollBehavior(),
              itemCount: widget.pictures.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4,
                  child: Center(
                    child: Image(
                      image: widget.pictures[index],
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: l10n.closePictures,
                color: Colors.white,
                icon: const Icon(Icons.close, size: 30),
              ),
            ),
            if (hasMultiple)
              _arrow(
                icon: Icons.arrow_back_ios_new,
                tooltip: l10n.previousPicture,
                isLeft: true,
                onPressed: _currentIndex > 0 ? () => _goToPage(_currentIndex - 1) : null,
              ),
            if (hasMultiple)
              _arrow(
                icon: Icons.arrow_forward_ios,
                tooltip: l10n.nextPicture,
                isLeft: false,
                onPressed: _currentIndex < widget.pictures.length - 1
                    ? () => _goToPage(_currentIndex + 1)
                    : null,
              ),
            if (hasMultiple)
              Positioned(
                bottom: 18,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${_currentIndex + 1} / ${widget.pictures.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PictureScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}
