import 'package:material_ui/material_ui.dart';

import '../../db/note.dart';
import '../../db/notes_repo.dart';

/// Loads the current version of a note when opened.
class NoteDetailPage extends StatefulWidget {
  const NoteDetailPage({
    super.key,
    required this.repository,
    required this.noteId,
  });

  final NoteRepository repository;
  final String noteId;

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  late Future<Note?> _note = widget.repository.getNote(widget.noteId);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Chi tiết')),
    body: SafeArea(
      child: FutureBuilder<Note?>(
        future: _note,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: RetryMessage(
                onRetry: () => setState(() {
                  _note = widget.repository.getNote(widget.noteId);
                }),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final note = snapshot.data;
          if (note == null) {
            return const Center(child: Text('Không tìm thấy ghi chú'));
          }
          final theme = Theme.of(context).textTheme;
          final saved = note.createdAt.toLocal();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (note.title?.trim().isNotEmpty == true)
                Text(note.title!, style: theme.headlineSmall),
              const SizedBox(height: 12),
              SelectableText(note.content, style: theme.bodyLarge),
              if (note.type == 'problem' &&
                  note.answer?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 24),
                Text('Đáp án', style: theme.titleMedium),
                SelectableText(note.answer!),
              ],
              const Divider(height: 36),
              if (note.source.isNotEmpty) Text(note.source),
              if (note.page?.trim().isNotEmpty == true)
                Text('Trang ${note.page}'),
              Text('Ngày lưu ${saved.day}/${saved.month}/${saved.year}'),
            ],
          );
        },
      ),
    ),
  );
}

/// Offers a retry for the failed list page or detail request.
class RetryMessage extends StatelessWidget {
  const RetryMessage({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Text('Không tải được ghi chú. Kiểm tra kết nối mạng.'),
      TextButton(onPressed: onRetry, child: const Text('Thử lại')),
    ],
  );
}
