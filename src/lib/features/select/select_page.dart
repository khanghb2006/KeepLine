import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../ocr/ocr_service.dart';
import 'geometry.dart';

typedef ReadImageSize = Future<Size> Function(String path);

/// Size in pixels of the photo at [path] as it is displayed (EXIF applied).
Future<Size> readImageSize(String path) {
  final size = Completer<Size>();
  final stream = FileImage(File(path)).resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      size.complete(
        Size(info.image.width.toDouble(), info.image.height.toDouble()),
      );
      info.dispose();
      stream.removeListener(listener);
    },
    onError: (error, stackTrace) {
      size.completeError(error, stackTrace);
      stream.removeListener(listener);
    },
  );
  stream.addListener(listener);
  return size.future;
}

/// Lets the user pick lines on the photo; pops the picked [OcrLine]s.
class SelectPage extends StatefulWidget {
  const SelectPage({
    super.key,
    required this.path,
    required this.lines,
    this.readSize = readImageSize,
  });

  final String path;
  final List<OcrLine> lines;
  final ReadImageSize readSize;

  @override
  State<SelectPage> createState() => _SelectPageState();
}

class _SelectPageState extends State<SelectPage> {
  late final Future<Size> _size = widget.readSize(widget.path);
  late final Set<int> _selected = {..._all};

  // State of the current swipe.
  Offset _last = Offset.zero;
  bool? _selecting;

  Iterable<int> get _all => Iterable.generate(widget.lines.length);

  void _toggle(Offset point, List<Path> outlines) {
    final index = lineAt(point, outlines);
    if (index == null) return;
    setState(() {
      if (!_selected.remove(index)) _selected.add(index);
    });
  }

  void _startSwipe(Offset point, List<Path> outlines) {
    _last = point;
    _selecting = null;
    _swipeTo(point, outlines);
  }

  void _swipeTo(Offset point, List<Path> outlines) {
    final crossed = linesAlong(_last, point, outlines);
    _last = point;
    if (crossed.isEmpty) return;
    // The first line met decides what the whole swipe does.
    final selecting = _selecting ??= !_selected.contains(crossed.first);
    setState(() {
      selecting ? _selected.addAll(crossed) : _selected.removeAll(crossed);
    });
  }

  void _toggleAll() => setState(() {
    if (_selected.length == widget.lines.length) {
      _selected.clear();
    } else {
      _selected.addAll(_all);
    }
  });

  void _next() => Navigator.pop(context, [
    for (final index in _all)
      if (_selected.contains(index)) widget.lines[index],
  ]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chọn dòng')),
      body: SafeArea(
        child: FutureBuilder(
          future: _size,
          builder: (context, snapshot) {
            final size = snapshot.data;
            return Column(
              children: [
                Expanded(
                  child: switch (size) {
                    _ when snapshot.hasError => const Center(
                      child: Text('Không mở được ảnh'),
                    ),
                    null => const Center(child: CircularProgressIndicator()),
                    _ => _photo(size),
                  },
                ),
                _buttons(ready: size != null),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _photo(Size size) => LayoutBuilder(
    builder: (context, constraints) {
      final outlines = [
        for (final line in widget.lines)
          Path()..addPolygon([
            for (final corner in line.corners)
              imagePointToScreen(corner, size, constraints.biggest),
          ], true),
      ];
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Without this a swipe would start past the line first touched.
        dragStartBehavior: DragStartBehavior.down,
        onTapUp: (details) => _toggle(details.localPosition, outlines),
        onPanStart: (details) => _startSwipe(details.localPosition, outlines),
        onPanUpdate: (details) => _swipeTo(details.localPosition, outlines),
        child: CustomPaint(
          foregroundPainter: _LinesPainter(
            outlines: outlines,
            selected: {..._selected},
            color: Theme.of(context).colorScheme.primary,
          ),
          child: Image.file(
            File(widget.path),
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        ),
      );
    },
  );

  Widget _buttons({required bool ready}) => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        OutlinedButton(
          onPressed: _toggleAll,
          child: Text(
            _selected.length == widget.lines.length ? 'Bỏ hết' : 'Chọn tất cả',
          ),
        ),
        FilledButton(
          onPressed: ready && _selected.isNotEmpty ? _next : null,
          child: const Text('Tiếp'),
        ),
      ],
    ),
  );
}

/// Outlines every line and fills the selected ones.
class _LinesPainter extends CustomPainter {
  const _LinesPainter({
    required this.outlines,
    required this.selected,
    required this.color,
  });

  final List<Path> outlines;
  final Set<int> selected;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color.withValues(alpha: 0.3);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final (index, outline) in outlines.indexed) {
      if (selected.contains(index)) canvas.drawPath(outline, fill);
      canvas.drawPath(outline, stroke);
    }
  }

  // Outlines and selection are rebuilt on every change.
  @override
  bool shouldRepaint(_LinesPainter oldDelegate) => true;
}
