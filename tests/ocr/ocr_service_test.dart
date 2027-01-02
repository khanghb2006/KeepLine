import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quoteshelf/features/ocr/ocr_service.dart';

void main() {
  OcrLine line(String text, double left, double top) =>
      OcrLine(text, Rect.fromLTWH(left, top, 100, 20));

  List<String> sorted(List<OcrLine> lines) =>
      sortLines(lines).map((l) => l.text).toList();

  /// A line of text turned [angle] degrees clockwise; [left] and [top] are
  /// measured as the reader of the text sees them.
  OcrLine turned(String text, double left, double top, double angle) {
    final turn = angle * pi / 180;
    final upright = Rect.fromLTWH(left, top, 100, 20);
    final corners = [
      for (final p in [
        upright.topLeft,
        upright.topRight,
        upright.bottomRight,
        upright.bottomLeft,
      ])
        Offset(
          p.dx * cos(turn) - p.dy * sin(turn),
          p.dx * sin(turn) + p.dy * cos(turn),
        ),
    ];
    final box = Rect.fromPoints(
      corners[0],
      corners[2],
    ).expandToInclude(Rect.fromPoints(corners[1], corners[3]));
    return OcrLine(text, box, angle: angle, corners: corners);
  }

  test('1 orders rows top to bottom', () {
    final lines = [line('c', 0, 80), line('a', 0, 0), line('b', 0, 40)];
    expect(sorted(lines), ['a', 'b', 'c']);
  });

  test('2 orders one row left to right', () {
    expect(sorted([line('right', 200, 0), line('left', 0, 0)]), [
      'left',
      'right',
    ]);
  });

  test('3 keeps a tilted row left to right', () {
    expect(sorted([line('right', 200, 0), line('left', 0, 6)]), [
      'left',
      'right',
    ]);
  });

  test('4 does not merge touching rows', () {
    expect(sorted([line('lower', 0, 20), line('upper', 200, 0)]), [
      'upper',
      'lower',
    ]);
  });

  test('5 accepts no lines', () {
    expect(sortLines([]), isEmpty);
  });

  test('6 leaves the input untouched', () {
    final lines = [line('b', 0, 40), line('a', 0, 0)];
    sortLines(lines);
    expect(lines.map((l) => l.text), ['b', 'a']);
  });

  test('7 reads sideways text from right to left', () {
    final lines = [
      turned('c', 0, 80, 90),
      turned('a', 0, 0, 90),
      turned('b', 0, 40, 90),
    ];
    expect(sorted(lines), ['a', 'b', 'c']);
  });

  test('8 reads upside-down text from the bottom up', () {
    final lines = [
      turned('c', 0, 80, 180),
      turned('a', 0, 0, 180),
      turned('b', 0, 40, 180),
    ];
    expect(sorted(lines), ['a', 'b', 'c']);
  });

  test('9 keeps a strongly tilted row left to right', () {
    final lines = [turned('right', 200, 0, 20), turned('left', 0, 0, 20)];
    expect(sorted(lines), ['left', 'right']);
  });

  test('10 ignores one line turned differently', () {
    final lines = [
      line('c', 0, 200),
      turned('b', 100, -20, 90),
      line('a', 0, 0),
    ];
    expect(sorted(lines), ['a', 'b', 'c']);
  });
}
