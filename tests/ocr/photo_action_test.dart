import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quoteshelf/db/note.dart';
import 'package:quoteshelf/features/capture/photo_action_page.dart';
import 'package:quoteshelf/features/editor/edit_content_page.dart';
import 'package:quoteshelf/features/library/home_page.dart';
import 'package:quoteshelf/features/ocr/ocr_service.dart';
import 'package:quoteshelf/features/select/select_page.dart';

import '../library/fake_notes.dart';

class _SavingNotes extends FakeNotes {
  @override
  Future<Note> addNote(Map<String, dynamic> fields) async => sample(1);
}

void main() {
  const lines = [
    OcrLine('Dòng một', Rect.zero),
    OcrLine('Dòng hai', Rect.zero),
  ];

  Future<void> open(WidgetTester tester, RecognizeText readText) =>
      tester.pumpWidget(
        MaterialApp(
          home: PhotoActionPage(
            path: 'photo.jpg',
            repository: FakeNotes(),
            readText: readText,
          ),
        ),
      );

  Future<void> tapRead(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Lấy chữ'));
    // The selection screen spins until it knows the photo size, so the app
    // never settles there; pump the route transition by time instead.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> leaveSelection(
    WidgetTester tester, [
    List<OcrLine>? picked,
  ]) async {
    Navigator.pop(tester.element(find.byType(SelectPage)), picked);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('1 opens line selection with the lines of the photo', (
    tester,
  ) async {
    final paths = <String>[];
    await open(tester, (path) async {
      paths.add(path);
      return lines;
    });
    await tapRead(tester);

    expect(paths, ['photo.jpg']);
    final page = tester.widget<SelectPage>(find.byType(SelectPage));
    expect(page.path, 'photo.jpg');
    expect(page.lines, lines);
  });

  testWidgets('2 locks the button while reading', (tester) async {
    final result = Completer<List<OcrLine>>();
    await open(tester, (_) => result.future);
    await tester.tap(find.text('Lấy chữ'));
    await tester.pump();

    final button = find.ancestor(
      of: find.byType(CircularProgressIndicator),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
  });

  testWidgets('3 says when the photo has no text', (tester) async {
    await open(tester, (_) async => []);
    await tapRead(tester);

    expect(find.text('Không thấy chữ trong ảnh'), findsOneWidget);
    expect(find.byType(SelectPage), findsNothing);
  });

  testWidgets('4 reports a failure and allows a retry', (tester) async {
    var calls = 0;
    await open(tester, (_) async {
      calls++;
      throw PlatformException(code: 'failed');
    });
    await tapRead(tester);
    expect(find.text('Không đọc được chữ'), findsOneWidget);

    // The message covers the buttons until it times out.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapRead(tester);
    expect(calls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('5 drops the result after leaving', (tester) async {
    final result = Completer<List<OcrLine>>();
    await open(tester, (_) => result.future);
    await tester.tap(find.text('Lấy chữ'));
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    result.complete(lines);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SelectPage), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('6 opens the editor with the joined text', (tester) async {
    await open(tester, (_) async => lines);
    await tapRead(tester);
    await leaveSelection(tester, lines);

    final editor = tester.widget<EditContentPage>(find.byType(EditContentPage));
    expect(editor.initialText, 'Dòng một\nDòng hai');
    expect(editor.imagePath, 'photo.jpg');
  });

  testWidgets('7 says nothing when selection is cancelled', (tester) async {
    await open(tester, (_) async => lines);
    await tapRead(tester);
    await leaveSelection(tester);

    expect(find.byType(SelectPage), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('8 saves a photo and returns to the library', (tester) async {
    // The app builds the photo screen itself here, so ML Kit is faked at its
    // platform channel.
    const channel = MethodChannel('google_mlkit_text_recognizer');
    const rect = {'left': 0, 'top': 0, 'right': 100, 'bottom': 20};
    const line = {
      'text': 'Câu trong ảnh',
      'rect': rect,
      'recognizedLanguages': <String>[],
      'points': <Object>[],
      'elements': <Object>[],
    };
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'vision#startTextRecognizer'
          ? {
              'text': 'Câu trong ảnh',
              'blocks': [
                {
                  ...line,
                  'lines': [line],
                },
              ],
            }
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    final repo = _SavingNotes();
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(repository: repo, pick: (_) async => 'photo.jpg'),
      ),
    );
    repo.pages.last.complete([]);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn từ thư viện'));
    await tester.pumpAndSettle();
    await tapRead(tester);
    final select = tester.widget<SelectPage>(find.byType(SelectPage));
    await leaveSelection(tester, select.lines);
    await tester.enterText(find.byType(TextField), 'Câu đã sửa');
    await tester.pump();
    await tester.tap(find.text('Tiếp'));
    await tester.pump();
    repo.pages.last.complete([]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tạo mới'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    repo.pages.last.complete([sample(1)]);
    await tester.pumpAndSettle();

    expect(find.byType(PhotoActionPage), findsNothing);
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.text('Nội dung 1'), findsOneWidget);
  });
}
