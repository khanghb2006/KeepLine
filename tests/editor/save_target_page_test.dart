import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quoteshelf/db/note.dart';
import 'package:quoteshelf/features/editor/save_target_page.dart';

import '../library/fake_notes.dart';

class SavingNotes extends FakeNotes {
  final added = <Map<String, dynamic>>[];
  final updated = <(String, Map<String, dynamic>)>[];

  /// Decides how a new note is stored.
  Future<Note> Function()? add;

  @override
  Future<Note> addNote(Map<String, dynamic> fields) {
    added.add(fields);
    return add?.call() ?? Future.value(sample(9));
  }

  @override
  Future<Note> updateNote(String id, Map<String, dynamic> fields) async {
    updated.add((id, fields));
    return sample(1);
  }
}

void main() {
  late SavingNotes repo;
  bool? result;

  setUp(() {
    repo = SavingNotes()..detail = (_) async => sample(1);
    result = null;
  });

  Future<void> open(WidgetTester tester, [List<Note>? rows]) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.push(
                context,
                MaterialPageRoute<bool>(
                  builder: (_) =>
                      SaveTargetPage(repository: repo, text: 'Đoạn mới'),
                ),
              );
            },
            child: const Text('Mở'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở'));
    await tester.pump();
    repo.pages.single.complete(rows ?? [sample(1)]);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> append(WidgetTester tester) async {
    await tapText(tester, 'Nội dung 1');
    await tester.tap(find.widgetWithText(FilledButton, 'Thêm'));
    await tester.pumpAndSettle();
  }

  void expectFailed() {
    expect(find.text('Không lưu được'), findsOneWidget);
    expect(find.byType(SaveTargetPage), findsOneWidget);
    expect(result, isNull);
  }

  testWidgets('1 saves a new note', (tester) async {
    await open(tester);
    await tapText(tester, 'Tạo mới');

    expect(repo.added, [
      {'type': 'quote', 'content': 'Đoạn mới'},
    ]);
    expect(result, isTrue);
    expect(find.byType(SaveTargetPage), findsNothing);
  });

  testWidgets('2 appends to a saved note', (tester) async {
    await open(tester);
    await append(tester);

    expect(repo.updated.single.$1, 'id-1');
    expect(repo.updated.single.$2, {
      'content': 'Nội dung 1\n\n———\n\nĐoạn mới',
    });
    expect(result, isTrue);
  });

  testWidgets('3 writes nothing when cancelled', (tester) async {
    await open(tester);
    await tapText(tester, 'Nội dung 1');
    await tapText(tester, 'Huỷ');

    expect(repo.updated, isEmpty);
    expect(find.byType(SaveTargetPage), findsOneWidget);
  });

  testWidgets('4 appends to what is stored now', (tester) async {
    repo.detail = (_) async => Note(
      id: 'id-1',
      type: 'quote',
      content: 'Đã đổi',
      createdAt: DateTime(2027),
    );
    await open(tester);
    await append(tester);

    expect(repo.updated.single.$2['content'], 'Đã đổi\n\n———\n\nĐoạn mới');
  });

  testWidgets('5 still creates when nothing is saved', (tester) async {
    await open(tester, []);
    expect(find.text('Chưa có mục nào'), findsOneWidget);

    await tapText(tester, 'Tạo mới');
    expect(repo.added, hasLength(1));
  });

  testWidgets('6 reports a failure and allows a retry', (tester) async {
    repo.add = () async => throw Exception('offline');
    await open(tester);
    await tapText(tester, 'Tạo mới');
    expectFailed();

    // The message may cover the list until it times out.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapText(tester, 'Tạo mới');
    expect(repo.added, hasLength(2));
  });

  testWidgets('7 writes nothing to a deleted note', (tester) async {
    repo.detail = (_) async => null;
    await open(tester);
    await append(tester);

    expectFailed();
    expect(repo.updated, isEmpty);
  });

  testWidgets('8 saves only once', (tester) async {
    final saved = Completer<Note>();
    repo.add = () => saved.future;
    await open(tester);
    await tester.tap(find.text('Tạo mới'));
    await tester.pump();
    await tester.tap(find.text('Tạo mới'), warnIfMissed: false);
    await tester.pump();

    expect(repo.added, hasLength(1));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    saved.complete(sample(9));
    await tester.pumpAndSettle();
  });
}
