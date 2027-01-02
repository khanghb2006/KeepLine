import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quoteshelf/features/ocr/ocr_service.dart';
import 'package:quoteshelf/features/select/geometry.dart';
import 'package:quoteshelf/features/select/select_page.dart';

void main() {
  const imageSize = Size(400, 800);
  const lines = [
    OcrLine('Dòng một', Rect.fromLTWH(50, 100, 300, 50)),
    OcrLine('Dòng hai', Rect.fromLTWH(50, 300, 300, 50)),
    OcrLine('Dòng ba', Rect.fromLTWH(50, 500, 300, 50)),
  ];

  List<OcrLine>? result;
  var popped = false;

  setUp(() {
    result = null;
    popped = false;
  });

  Future<void> open(
    WidgetTester tester, {
    ReadImageSize? readSize,
    List<OcrLine> shown = lines,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.push(
                context,
                MaterialPageRoute<List<OcrLine>>(
                  builder: (_) => SelectPage(
                    path: 'photo.jpg',
                    lines: shown,
                    readSize: readSize ?? (_) async => imageSize,
                  ),
                ),
              );
              popped = true;
            },
            child: const Text('Mở'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở'));
    // A spinner never settles, so the route transition is pumped by time.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  /// Where a point of the photo is on the screen.
  Offset onScreen(WidgetTester tester, Offset point) {
    final frame = tester.getRect(find.byType(Image));
    return imageRectToScreen(
      point & Size.zero,
      imageSize,
      frame.size,
    ).shift(frame.topLeft).topLeft;
  }

  Offset line(WidgetTester tester, int number) =>
      onScreen(tester, lines[number - 1].box.center);

  Future<void> tapLine(WidgetTester tester, int number) async {
    await tester.tapAt(line(tester, number));
    await tester.pump();
  }

  Future<void> swipe(WidgetTester tester, List<int> through) async {
    final gesture = await tester.startGesture(line(tester, through.first));
    for (final number in through.skip(1)) {
      await gesture.moveTo(line(tester, number));
    }
    await gesture.up();
    await tester.pump();
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Future<List<String>?> next(WidgetTester tester) async {
    await tapButton(tester, 'Tiếp');
    return result?.map((line) => line.text).toList();
  }

  bool nextEnabled(WidgetTester tester) =>
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Tiếp'))
          .onPressed !=
      null;

  testWidgets('1 selects every line at first', (tester) async {
    await open(tester);

    expect(find.text('Bỏ hết'), findsOneWidget);
    expect(await next(tester), ['Dòng một', 'Dòng hai', 'Dòng ba']);
  });

  testWidgets('2 drops a tapped line', (tester) async {
    await open(tester);
    await tapLine(tester, 2);

    expect(await next(tester), ['Dòng một', 'Dòng ba']);
  });

  testWidgets('3 takes a line back on the second tap', (tester) async {
    await open(tester);
    await tapLine(tester, 2);
    await tapLine(tester, 2);

    expect(await next(tester), hasLength(3));
  });

  testWidgets('4 ignores a tap outside the lines', (tester) async {
    await open(tester);
    await tester.tapAt(onScreen(tester, const Offset(200, 50)));
    await tester.pump();

    expect(await next(tester), hasLength(3));
  });

  testWidgets('5 swipes lines away', (tester) async {
    await open(tester);
    await swipe(tester, [1, 3]);

    expect(nextEnabled(tester), isFalse);
    expect(find.text('Chọn tất cả'), findsOneWidget);
  });

  testWidgets('6 swipes lines in', (tester) async {
    await open(tester);
    await tapButton(tester, 'Bỏ hết');
    await swipe(tester, [1, 2]);

    expect(await next(tester), ['Dòng một', 'Dòng hai']);
  });

  testWidgets('7 keeps lines off when the swipe comes back', (tester) async {
    await open(tester);
    await swipe(tester, [1, 3, 1]);

    expect(nextEnabled(tester), isFalse);
  });

  testWidgets('8 follows the first line of a mixed swipe', (tester) async {
    await open(tester);
    await tapLine(tester, 1);
    await swipe(tester, [1, 3]);

    expect(await next(tester), hasLength(3));
  });

  testWidgets('9 clears and selects all', (tester) async {
    await open(tester);
    await tapButton(tester, 'Bỏ hết');
    expect(nextEnabled(tester), isFalse);

    await tapButton(tester, 'Chọn tất cả');
    expect(nextEnabled(tester), isTrue);
  });

  testWidgets('10 waits for the photo size', (tester) async {
    final size = Completer<Size>();
    await open(tester, readSize: (_) => size.future);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(nextEnabled(tester), isFalse);
  });

  testWidgets('11 says when the photo cannot be opened', (tester) async {
    await open(tester, readSize: (_) async => throw Exception('broken'));

    expect(find.text('Không mở được ảnh'), findsOneWidget);
    expect(nextEnabled(tester), isFalse);
  });

  testWidgets('12 returns nothing on back', (tester) async {
    await open(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(popped, isTrue);
    expect(result, isNull);
  });

  testWidgets('13 picks a tilted line', (tester) async {
    const tilted = OcrLine(
      'Dòng nghiêng',
      Rect.fromLTRB(40, 600, 350, 730),
      angle: 18,
      corners: [
        Offset(50, 600),
        Offset(350, 700),
        Offset(340, 730),
        Offset(40, 630),
      ],
    );
    await open(tester, shown: [...lines, tilted]);
    await tapButton(tester, 'Bỏ hết');
    await tester.tapAt(onScreen(tester, const Offset(195, 665)));
    await tester.pump();

    expect(await next(tester), ['Dòng nghiêng']);
  });
}
