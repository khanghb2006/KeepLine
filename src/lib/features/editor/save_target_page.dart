import 'package:material_ui/material_ui.dart';

import '../../db/note.dart';
import '../../db/notes_repo.dart';
import '../library/note_list.dart';

/// Keeps passages saved into one note apart.
const passageSeparator = '\n\n———\n\n';

/// Saves [text] as a new note or at the end of a saved one; pops true.
class SaveTargetPage extends StatefulWidget {
  const SaveTargetPage({
    super.key,
    required this.repository,
    required this.text,
  });

  final NoteRepository repository;
  final String text;

  @override
  State<SaveTargetPage> createState() => _SaveTargetPageState();
}

class _SaveTargetPageState extends State<SaveTargetPage> {
  bool _saving = false;

  Future<void> _save(Future<void> Function() write) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await write();
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Không lưu được')));
    }
  }

  void _create() => _save(
    () => widget.repository.addNote({'type': 'quote', 'content': widget.text}),
  );

  Future<void> _append(Note target) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm vào mục này?'),
        content: Text(
          target.preview,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await _save(() async {
      // The list may be old, so append to what is stored now.
      final note = await widget.repository.getNote(target.id);
      if (note == null) throw StateError('The note no longer exists');
      await widget.repository.updateNote(note.id, {
        'content': '${note.content}$passageSeparator${widget.text}',
      });
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(title: const Text('Lưu vào đâu')),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: _saving,
          child: Column(
            children: [
              if (_saving) const LinearProgressIndicator(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: _create,
                  icon: const Icon(Icons.add),
                  label: const Text('Tạo mới'),
                ),
              ),
              const Text('Hoặc thêm vào mục đã lưu'),
              Expanded(
                child: NoteList(
                  repository: widget.repository,
                  emptyText: 'Chưa có mục nào',
                  onTap: _append,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
