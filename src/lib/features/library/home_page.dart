import 'package:material_ui/material_ui.dart';

import '../../db/note.dart';
import '../../db/notes_repo.dart';
import '../capture/capture_sheet.dart';
import '../search/search_bar.dart';
import 'note_detail_page.dart';

/// Shows the library for a single account.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.repository,
    this.onSignOut,
    this.pick = pickPhoto,
  });

  final NoteRepository repository;

  /// Shows the sign-out button when given.
  final VoidCallback? onSignOut;

  /// Replaced by a fake in tests.
  final PickPhoto pick;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('KeepLine'),
      actions: [
        if (onSignOut != null)
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: onSignOut,
          ),
      ],
    ),
    body: SafeArea(
      child: _Library(key: ObjectKey(repository), repository: repository),
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Thêm ảnh',
      onPressed: () => startCapture(context, pick: pick),
      child: const Icon(Icons.add),
    ),
  );
}

class _Library extends StatefulWidget {
  const _Library({super.key, required this.repository});

  final NoteRepository repository;

  @override
  State<_Library> createState() => _LibraryState();
}

class _LibraryState extends State<_Library> {
  String _query = '';
  int _generation = 0;
  final _scroll = ScrollController();
  final _notes = <String, Note>{};
  int _offset = 0;
  bool _hasMore = true;
  bool _loading = false;
  bool _failed = false;
  late Stream<List<Note>> _stream;
  late Future<void> _pending;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadMore);
    _startPage();
  }

  void _startPage() {
    _loading = true;
    _failed = false;
    _pending = _fetch(++_generation);
    _stream = _pending.then((_) => _notes.values.toList()).asStream();
  }

  // Only the active subscription can append to this query's rows.
  Future<void> _fetch(int generation) async {
    try {
      final repo = widget.repository;
      final source = _query.isEmpty
          ? repo.watchNotes(offset: _offset)
          : repo.searchNotes(_query, offset: _offset);
      final page = await source.first;
      if (!mounted || generation != _generation) return;
      for (final note in page) {
        _notes[note.id] = note;
      }
      _offset += page.length;
      _hasMore = page.length == notePageSize;
      _loading = false;
    } catch (_) {
      if (!mounted || generation != _generation) return;
      _loading = false;
      _failed = true;
    }
  }

  void _loadMore() {
    if (_loading ||
        _failed ||
        !_hasMore ||
        _scroll.position.extentAfter > 100) {
      return;
    }
    setState(_startPage);
  }

  void _reset(String query) {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _query = query;
      _offset = 0;
      _notes.clear();
      _hasMore = true;
      _startPage();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      NoteSearchBar(onQueryChanged: _reset),
      Expanded(
        child: StreamBuilder<List<Note>>(
          stream: _stream,
          builder: (context, snapshot) {
            final rows = _offset == 0
                ? const <Note>[]
                : snapshot.data ?? _notes.values.toList();
            if (rows.isEmpty) return Center(child: _status());
            return RefreshIndicator(
              onRefresh: () {
                _reset(_query);
                return _pending;
              },
              child: ListView.builder(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: rows.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == rows.length) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(child: _status()),
                    );
                  }
                  final note = rows[index];
                  return ListTile(
                    key: ValueKey(note.id),
                    leading: Icon(
                      note.type == 'quote'
                          ? Icons.format_quote
                          : Icons.description_outlined,
                    ),
                    title: Text(
                      note.preview,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: note.source.isEmpty ? null : Text(note.source),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => NoteDetailPage(
                          repository: widget.repository,
                          noteId: note.id,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    ],
  );

  Widget _status() {
    if (_failed) return RetryMessage(onRetry: () => setState(_startPage));
    if (_loading) return const CircularProgressIndicator();
    if (_hasMore) {
      return TextButton(
        onPressed: () => setState(_startPage),
        child: const Text('Tải thêm'),
      );
    }
    return Text(
      _query.isEmpty ? 'Chưa có gì. Bấm + để chụp' : 'Không tìm thấy',
    );
  }
}
