import 'package:material_ui/material_ui.dart';

import '../../db/note.dart';
import '../../db/notes_repo.dart';
import '../capture/capture_sheet.dart';
import 'note_detail_page.dart';
import 'note_list.dart';

/// Shows the library for a single account.
class HomePage extends StatefulWidget {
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
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Bumped after a save so the list loads again.
  int _saves = 0;

  Future<void> _capture() async {
    final saved = await startCapture(
      context,
      repository: widget.repository,
      pick: widget.pick,
    );
    if (saved && mounted) setState(() => _saves++);
  }

  void _open(Note note) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          NoteDetailPage(repository: widget.repository, noteId: note.id),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('KeepLine'),
      actions: [
        if (widget.onSignOut != null)
          IconButton(
            tooltip: 'Đăng xuất',
            icon: const Icon(Icons.logout),
            onPressed: widget.onSignOut,
          ),
      ],
    ),
    body: SafeArea(
      child: NoteList(
        key: ValueKey((widget.repository, _saves)),
        repository: widget.repository,
        emptyText: 'Chưa có gì. Bấm + để chụp',
        onTap: _open,
      ),
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Thêm ảnh',
      onPressed: _capture,
      child: const Icon(Icons.add),
    ),
  );
}
