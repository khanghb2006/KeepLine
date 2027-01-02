import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoteshelf/features/select/geometry.dart';

void main() {
  Path outline(double top, double bottom) =>
      Path()..addRect(Rect.fromLTRB(0, top, 100, bottom));

  final outlines = [outline(10, 30), outline(50, 70), outline(90, 110)];
  const frame = Size(500, 500);

  test('1 fits a portrait photo into a square frame', () {
    expect(
      imageRectToScreen(
        const Rect.fromLTRB(0, 0, 1000, 2000),
        const Size(1000, 2000),
        frame,
      ),
      const Rect.fromLTRB(125, 0, 375, 500),
    );
  });

  test('2 places one line of a portrait photo', () {
    expect(
      imageRectToScreen(
        const Rect.fromLTRB(100, 200, 500, 300),
        const Size(1000, 2000),
        frame,
      ),
      const Rect.fromLTRB(150, 50, 250, 75),
    );
  });

  test('3 fits a landscape photo into a square frame', () {
    expect(
      imageRectToScreen(
        const Rect.fromLTRB(0, 0, 2000, 1000),
        const Size(2000, 1000),
        frame,
      ),
      const Rect.fromLTRB(0, 125, 500, 375),
    );
  });

  test('4 finds the line under a touch', () {
    expect(lineAt(const Offset(50, 60), outlines), 1);
  });

  test('5 finds nothing outside the lines', () {
    expect(lineAt(const Offset(50, 40), outlines), isNull);
    expect(lineAt(const Offset(150, 60), outlines), isNull);
  });

  test('6 takes the first of two overlapping lines', () {
    final overlapping = [outline(0, 40), outline(20, 60)];
    expect(lineAt(const Offset(50, 30), overlapping), 0);
  });

  test('7 misses no line in a fast swipe', () {
    expect(
      linesAlong(const Offset(50, 0), const Offset(50, 120), outlines).toList(),
      [0, 1, 2],
    );
  });

  test('8 keeps the order of an upward swipe', () {
    expect(
      linesAlong(const Offset(50, 120), const Offset(50, 0), outlines).toList(),
      [2, 1, 0],
    );
  });

  test('9 handles a swipe that does not move', () {
    expect(linesAlong(const Offset(50, 20), const Offset(50, 20), outlines), {
      0,
    });
  });

  test('10 finds nothing beside the lines', () {
    expect(
      linesAlong(const Offset(150, 0), const Offset(150, 120), outlines),
      isEmpty,
    );
  });

  final tilted = [
    Path()..addPolygon(const [
      Offset(0, 0),
      Offset(100, 50),
      Offset(90, 70),
      Offset(-10, 20),
    ], true),
  ];

  test('11 finds a tilted line under a touch', () {
    expect(lineAt(const Offset(45, 35), tilted), 0);
  });

  test('12 ignores the empty corner around a tilted line', () {
    const corner = Offset(95, 5);

    expect(tilted.first.getBounds().contains(corner), isTrue);
    expect(lineAt(corner, tilted), isNull);
  });
}
