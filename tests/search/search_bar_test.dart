import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../library/fake_notes.dart';

void main() {
  late FakeNotes repo;
  final rows = [
    sample(1, title: 'Nghị luận xã hội'),
    sample(2, title: 'Đường đi'),
    sample(3, title: 'Toán'),
  ];
  final field = find.byType(TextField);

  Future<void> query(WidgetTester tester, String text) async {
    await tester.enterText(field, text);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
  }

  void expectLibrary() {
    for (final note in rows) {
      expect(find.text(note.title!), findsOneWidget);
    }
  }

  setUp(() => repo = FakeNotes());

  testWidgets('01 shows library with search', (tester) async {
    await openLibrary(tester, repo, rows);
    expect(field, findsOneWidget);
    expectLibrary();
    expect(repo.calls, [('', 0)]);
  });

  testWidgets('02 fires at 250 ms', (tester) async {
    await openLibrary(tester, repo, rows);
    await tester.enterText(field, 'nghi luan');
    await tester.pump(const Duration(milliseconds: 249));
    expect(repo.calls, [('', 0)]);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(repo.calls, [('', 0), ('nghi luan', 0)]);
    repo.pages.last.complete([rows.first]);
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text('Nghị luận xã hội'), findsOneWidget);
  });

  testWidgets('03 only the last input triggers a request', (tester) async {
    await openLibrary(tester, repo, rows);
    for (final input in ['n', 'nghi', 'nghi luan']) {
      await tester.enterText(field, input);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump();
    expect(repo.calls, [('', 0), ('nghi luan', 0)]);
  });

  testWidgets('04 empty results after waiting', (tester) async {
    await openLibrary(tester, repo, rows);
    await query(tester, 'zzz');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Không tìm thấy'), findsNothing);
    repo.pages.last.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy'), findsOneWidget);
  });

  for (final button in [true, false]) {
    testWidgets('05 clear immediately via button=$button', (tester) async {
      await openLibrary(tester, repo, rows);
      await query(tester, button ? 'nghi' : 'zzz');
      repo.pages.last.complete(button ? [rows.first] : []);
      await tester.pumpAndSettle();
      if (button) {
        await tester.tap(find.byTooltip('Xóa tìm kiếm'));
      } else {
        await tester.enterText(field, '');
      }
      await tester.pump();
      await tester.pump();
      expect(repo.calls.last, ('', 0));
      repo.pages.last.complete(rows);
      await tester.pumpAndSettle();
      expectLibrary();
    });
  }

  testWidgets('06 spaces cancel pending work', (tester) async {
    await openLibrary(tester, repo, rows);
    await tester.enterText(field, 'nghi');
    await tester.pump(const Duration(milliseconds: 100));
    await query(tester, '  ');
    await tester.pumpAndSettle();
    expect(repo.calls, [('', 0)]);
    expectLibrary();
  });

  testWidgets('07 ignores edge whitespace', (tester) async {
    await openLibrary(tester, repo, rows);
    await query(tester, '  nghi luan  ');
    await query(tester, 'nghi luan ');
    expect(repo.calls, [('', 0), ('nghi luan', 0)]);
  });

  for (final error in [false, true]) {
    testWidgets('08 ignores an obsolete response, error=$error', (
      tester,
    ) async {
      await openLibrary(tester, repo, rows);
      await query(tester, 'nghi');
      await query(tester, 'zzz');
      repo.pages.last.complete([]);
      await tester.pumpAndSettle();
      if (error) {
        repo.pages[1].completeError(Exception('late error'));
      } else {
        repo.pages[1].complete([rows.first]);
      }
      await tester.pumpAndSettle();
      expect(find.text('Không tìm thấy'), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
      expect(find.text('Thử lại'), findsNothing);
    });
  }

  testWidgets('09 clear while RPC is pending', (tester) async {
    await openLibrary(tester, repo, rows);
    await query(tester, 'nghi');
    await query(tester, '');
    repo.pages.last.complete(rows);
    await tester.pumpAndSettle();
    repo.pages[1].complete([]);
    await tester.pumpAndSettle();
    expectLibrary();
  });

  testWidgets('10 retries the filtered request', (tester) async {
    await openLibrary(tester, repo, rows);
    await query(tester, 'nghi luan');
    repo.pages.last.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thử lại'));
    await tester.pump();
    expect(repo.calls.last, ('nghi luan', 0));
    repo.pages.last.complete([rows.first]);
    await tester.pumpAndSettle();
    expect(find.byType(ListTile), findsOneWidget);
  });

  testWidgets('11 replaces the second page with a new query', (tester) async {
    await openLibrary(tester, repo, rows);
    await query(tester, 'a');
    repo.pages.last.complete(List.generate(30, (i) => sample(i)));
    await tester.pumpAndSettle();
    await scrollToEnd(tester);
    expect(repo.calls.last, ('a', 30));
    await query(tester, 'toan');
    expect(repo.calls.last, ('toan', 0));
    repo.pages.last.complete([rows.last]);
    repo.pages[2].complete([sample(30)]);
    await tester.pumpAndSettle();
    expect(find.text('Toán'), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);
  });

  testWidgets('12 detail and back preserve the query', (tester) async {
    repo.detail = (_) async => rows.first;
    await openLibrary(tester, repo, rows);
    await query(tester, 'nghi');
    repo.pages.last.complete([rows.first]);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nghị luận xã hội'));
    await tester.pumpAndSettle();
    expect(repo.details, [rows.first.id]);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, 'nghi');
    expect(find.byType(ListTile), findsOneWidget);
    expect(repo.calls, hasLength(2));
  });

  testWidgets('13 dispose cancels timer', (tester) async {
    await openLibrary(tester, repo, rows);
    await tester.enterText(field, 'nghi');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 250));
    expect(repo.calls, [('', 0)]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('14 new account starts with a fresh search field', (
    tester,
  ) async {
    await openLibrary(tester, repo, rows);
    await query(tester, 'nghi');
    await openLibrary(tester, FakeNotes(), [sample(11)]);
    repo.pages.last.complete([rows.first]);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(find.text('Nội dung 11'), findsOneWidget);
    expect(find.text('Nghị luận xã hội'), findsNothing);
  });
}
