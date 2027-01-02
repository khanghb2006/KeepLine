import 'package:supabase_flutter/supabase_flutter.dart';

import 'note.dart';

const notePageSize = 30;

/// All library operations run under the caller's session.
abstract interface class NoteRepository {
  Stream<List<Note>> watchNotes({int offset = 0});
  Stream<List<Note>> searchNotes(String q, {int offset = 0});
  Future<Note?> getNote(String id);
  Future<Note> addNote(Map<String, dynamic> fields);
  Future<Note> updateNote(String id, Map<String, dynamic> fields);
  Future<void> deleteNote(String id);
  Future<Tag> addTag(String name);
  Future<void> setNoteTags(String noteId, Set<String> tagIds);
  Future<Book> upsertBook(Book book);
}

/// Maps PostgREST rows and search RPC results to library models.
class SupabaseNoteRepository implements NoteRepository {
  SupabaseNoteRepository(this._client);

  final SupabaseClient _client;
  static const _columns =
      'id,type,title,content,page,image_path,created_at,books(id,title,author)';
  static const _writable = {
    'type',
    'title',
    'content',
    'book_id',
    'page',
    'image_path',
  };

  Map<String, dynamic> _fields(Map<String, dynamic> fields) {
    if (fields.isEmpty || !fields.keys.every(_writable.contains)) {
      throw ArgumentError('Invalid note fields');
    }
    return fields;
  }

  Stream<List<Note>> _page(
    PostgrestFilterBuilder<PostgrestList> query,
    int offset,
  ) async* {
    RangeError.checkNotNegative(offset, 'offset');
    final rows = await query
        .order('created_at', ascending: false)
        .order('id', ascending: true)
        .range(offset, offset + notePageSize - 1);
    yield rows.map(Note.fromJson).toList();
  }

  @override
  Stream<List<Note>> watchNotes({int offset = 0}) =>
      _page(_client.from('notes').select(_columns), offset);

  @override
  Stream<List<Note>> searchNotes(String q, {int offset = 0}) {
    final term = q.trim();
    if (term.isEmpty) return watchNotes(offset: offset);
    return _page(
      _client.rpc<PostgrestList>('search_notes', params: {'q': term}),
      offset,
    );
  }

  @override
  Future<Note?> getNote(String id) async {
    final row = await _client
        .from('notes')
        .select(_columns)
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : Note.fromJson(row);
  }

  @override
  Future<Note> addNote(Map<String, dynamic> fields) async {
    final row = await _client
        .from('notes')
        .insert(_fields(fields))
        .select(_columns)
        .single();
    return Note.fromJson(row);
  }

  @override
  Future<Note> updateNote(String id, Map<String, dynamic> fields) async {
    final row = await _client
        .from('notes')
        .update(_fields(fields))
        .eq('id', id)
        .select(_columns)
        .single();
    return Note.fromJson(row);
  }

  @override
  Future<void> deleteNote(String id) async {
    await _client.from('notes').delete().eq('id', id).select('id').single();
  }

  @override
  Future<Tag> addTag(String name) async {
    final row = await _client
        .from('tags')
        .insert({'name': name.trim()})
        .select('id,name')
        .single();
    return Tag(row['id'] as String, row['name'] as String);
  }

  @override
  Future<Book> upsertBook(Book book) async {
    final books = _client.from('books');
    final row = book.id == null
        ? await books.insert(book.toJson()).select().single()
        : await books
              .update(book.toJson())
              .eq('id', book.id!)
              .select()
              .single();
    return Book.fromJson(row);
  }

  @override
  Future<void> setNoteTags(String noteId, Set<String> tagIds) async {
    final links = _client.from('note_tags');
    final rows = await links.select('tag_id').eq('note_id', noteId);
    final current = rows.map((row) => row['tag_id'] as String).toSet();
    final added = tagIds.difference(current);
    final removed = current.difference(tagIds);
    if (added.isNotEmpty) {
      await links.insert([
        for (final tagId in added) {'note_id': noteId, 'tag_id': tagId},
      ]);
    }
    if (removed.isNotEmpty) {
      await links
          .delete()
          .eq('note_id', noteId)
          .inFilter('tag_id', removed.toList());
    }
  }
}
