import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quoteshelf/features/ocr/ocr_service.dart';

void main() {
  OcrLine line(String text, double left, double top) =>
      OcrLine(text, Rect.fromLTWH(left, top, 100, 20));

  List<String> sorted(List<OcrLine> lines) =>
      sortLines(lines).map((l) => l.text).toList();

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
}
