import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Lets the user correct a text before saving it.
class EditContentPage extends StatefulWidget {
  const EditContentPage({
    super.key,
    required this.initialText,
    required this.onNext,
    this.imagePath,
  });

  final String initialText;

  /// The photo the text was read from, shown for comparison.
  final String? imagePath;

  /// Takes the edited text; true closes the editor with true.
  final Future<bool> Function(String text) onNext;

  @override
  State<EditContentPage> createState() => _EditContentPageState();
}

class _EditContentPageState extends State<EditContentPage> {
  late final _text = TextEditingController(text: widget.initialText);

  Future<void> _next() async {
    final done = await widget.onNext(_text.text.trim());
    if (done && mounted) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sửa nội dung')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (widget.imagePath != null) _Thumbnail(widget.imagePath!),
            Expanded(
              child: TextField(
                controller: _text,
                expands: true,
                maxLines: null,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Nhập nội dung',
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Thêm #hashtag để dễ tìm lại'),
            const SizedBox(height: 8),
            ValueListenableBuilder(
              valueListenable: _text,
              builder: (context, value, _) => FilledButton(
                onPressed: value.text.trim().isEmpty ? null : _next,
                child: const Text('Tiếp'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A small view of the photo that opens a zoomable one.
class _Thumbnail extends StatelessWidget {
  const _Thumbnail(this.path);

  final String path;

  Widget _image() => Image.file(
    File(path),
    fit: BoxFit.contain,
    errorBuilder: (_, _, _) => const Center(child: Text('Không mở được ảnh')),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => Dialog.fullscreen(
          child: Scaffold(
            appBar: AppBar(leading: const CloseButton()),
            body: InteractiveViewer(maxScale: 6, child: _image()),
          ),
        ),
      ),
      child: SizedBox(height: 120, width: double.infinity, child: _image()),
    ),
  );
}
