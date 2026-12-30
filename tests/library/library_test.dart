import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quoteshelf/db/note.dart';

import 'fake_notes.dart';

void main() {
  late FakeNotes repo;
  setUp(() => repo = FakeNotes());
  final book = const Book(id: 'b', title: 'Dế Mèn', author: 'Tô Hoài');
  final first = List.generate(30, (i) => sample(i));

  testWidgets('01 waits before showing the empty library', (tester) async {
    await openLibrary(tester, repo);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repo.pages.single.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('Chưa có gì. Bấm + để chụp'), findsOneWidget);
  });

  testWidgets('02 shows a three-line title and the source', (tester) async {
    final title = 'Một câu hay ' * 40;
    await openLibrary(tester, repo, [sample(1, title: title, book: book)]);
    expect(tester.widget<Text>(find.text(title)).maxLines, 3);
    expect(find.text('Dế Mèn — Tô Hoài'), findsOneWidget);
    expect(find.byIcon(Icons.description_outlined), findsOneWidget);
  });

  testWidgets('03 falls back to content and omits the missing source', (
    tester,
  ) async {
    await openLibrary(tester, repo, [sample(1), sample(2, title: '  ')]);
    for (final i in [1, 2]) {
      final tile = tester.widget<ListTile>(find.byKey(ValueKey('id-$i')));
      expect(tile.subtitle, isNull);
      expect(find.text('Nội dung $i'), findsOneWidget);
    }
  });

  testWidgets('04 displays the four note types', (tester) async {
    await openLibrary(tester, repo, [
      sample(1, type: 'quote'),
      sample(2),
      sample(3, type: 'formula'),
      sample(4, type: 'problem'),
    ]);
    for (final icon in [
      Icons.format_quote,
      Icons.description_outlined,
      Icons.functions,
      Icons.quiz_outlined,
    ]) {
      expect(find.byIcon(icon), findsOneWidget);
    }
  });

  testWidgets('05 reads the tapped ID with full content and metadata', (
    tester,
  ) async {
    final text = 'Nội dung dài ' * 40;
    repo.detail = (id) async => Note(
      id: id,
      type: 'note',
      content: text,
      book: book,
      page: 'iv',
      createdAt: DateTime(2026, 12, 27),
    );
    await openLibrary(tester, repo, [sample(1), sample(2)]);
    await tester.tap(find.text('Nội dung 2'));
    await tester.pumpAndSettle();
    expect(repo.details, ['id-2']);
    expect(find.text(text), findsOneWidget);
    expect(find.text('Dế Mèn — Tô Hoài'), findsOneWidget);
    expect(find.text('Trang iv'), findsOneWidget);
    expect(find.text('Ngày lưu 27/12/2026'), findsOneWidget);
  });

  for (final answer in ['x = 3', null]) {
    testWidgets('06 problem answer $answer', (tester) async {
      final note = sample(1, type: 'problem', answer: answer);
      repo.detail = (_) async => note;
      await openLibrary(tester, repo, [note]);
      await tester.tap(find.text(note.content));
      await tester.pumpAndSettle();
      expect(
        find.text('Đáp án'),
        answer == null ? findsNothing : findsOneWidget,
      );
      if (answer != null) expect(find.text(answer), findsOneWidget);
    });
  }

  testWidgets('07 retries the first page', (tester) async {
    await openLibrary(tester, repo);
    repo.pages.single.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    repo.pages.last.complete([sample(1)]);
    await tester.pumpAndSettle();
    expect(repo.calls, [('', 0), ('', 0)]);
    expect(find.text('Nội dung 1'), findsOneWidget);
  });

  for (final count in [31, 30]) {
    testWidgets('08/09 loads $count unique rows in two pages', (tester) async {
      await openLibrary(tester, repo, first);
      await scrollToEnd(tester);
      await scrollToEnd(tester);
      expect(repo.calls, [('', 0), ('', 30)]);
      repo.pages.last.complete(count == 30 ? [] : [sample(30)]);
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      expect(
        tester
            .widget<ListView>(find.byType(ListView))
            .childrenDelegate
            .estimatedChildCount,
        count,
      );
      expect(find.text('Nội dung ${count - 1}'), findsOneWidget);
      expect(find.textContaining('Chưa có gì'), findsNothing);
      expect(repo.calls, hasLength(2));
    });
  }

  testWidgets('10 retries failed page without losing earlier rows', (
    tester,
  ) async {
    await openLibrary(tester, repo, first);
    await scrollToEnd(tester);
    repo.pages.last.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    await scrollToEnd(tester);
    expect(find.text('Nội dung 29'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    repo.pages.last.complete([sample(30)]);
    await tester.pumpAndSettle();
    await scrollToEnd(tester);
    expect(repo.calls, [('', 0), ('', 30), ('', 30)]);
    expect(find.text('Nội dung 30'), findsOneWidget);
  });

  testWidgets('11 removed note is hidden', (tester) async {
    await openLibrary(tester, repo, [sample(1)]);
    await tester.tap(find.text('Nội dung 1'));
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy ghi chú'), findsOneWidget);
    expect(find.text('Nội dung 1'), findsNothing);
  });

  testWidgets('12 retries the same detail request', (tester) async {
    repo.detail = (_) async {
      if (repo.details.length == 1) throw Exception('offline');
      return sample(1);
    };
    await openLibrary(tester, repo, [sample(1)]);
    await tester.tap(find.text('Nội dung 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(repo.details, ['id-1', 'id-1']);
    expect(find.text('Nội dung 1'), findsOneWidget);
  });

  for (final fail in [false, true]) {
    testWidgets('13 discards previous account, error=$fail', (tester) async {
      await openLibrary(tester, repo);
      await openLibrary(tester, FakeNotes(), [sample(2)]);
      if (fail) {
        repo.pages.single.completeError(Exception('old failure'));
      } else {
        repo.pages.single.complete([sample(1)]);
      }
      await tester.pumpAndSettle();
      expect(find.text('Nội dung 2'), findsOneWidget);
      expect(find.text('Nội dung 1'), findsNothing);
      expect(find.text('Thử lại'), findsNothing);
    });
  }
}
