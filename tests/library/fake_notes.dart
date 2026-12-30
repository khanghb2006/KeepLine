import 'package:material_ui/material_ui.dart';

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quoteshelf/db/note.dart';
import 'package:quoteshelf/db/notes_repo.dart';
import 'package:quoteshelf/features/library/home_page.dart';

Note sample(
  int id, {
  String type = 'note',
  String? title,
  String? answer,
  Book? book,
}) => Note(
  id: 'id-$id',
  type: type,
  title: title,
  content: 'Nội dung $id',
  answer: answer,
  book: book,
  page: 'iv',
  createdAt: DateTime(2026, 12, 27),
);

class FakeNotes implements NoteRepository {
  final calls = <(String, int)>[];
  final pages = <Completer<List<Note>>>[];
  final details = <String>[];
  Future<Note?> Function(String)? detail;

  Stream<List<Note>> _request(String term, int offset) {
    calls.add((term, offset));
    final result = Completer<List<Note>>();
    pages.add(result);
    return result.future.asStream();
  }

  @override
  Stream<List<Note>> watchNotes({int offset = 0}) => _request('', offset);

  @override
  Stream<List<Note>> searchNotes(String q, {int offset = 0}) =>
      _request(q, offset);

  @override
  Future<Note?> getNote(String id) async {
    details.add(id);
    return detail?.call(id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> openLibrary(
  WidgetTester tester,
  FakeNotes repo, [
  List<Note>? rows,
]) async {
  await tester.pumpWidget(MaterialApp(home: HomePage(repository: repo)));
  await tester.pump();
  if (rows != null) {
    repo.pages.single.complete(rows);
    await tester.pumpAndSettle();
  }
}

Future<void> scrollToEnd(WidgetTester tester) async {
  final list = find.byType(ListView);
  for (var i = 0; i < 12; i++) {
    final position = tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)).first,
        )
        .position;
    if (position.extentAfter == 0) break;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
  }
  await tester.pump();
}
