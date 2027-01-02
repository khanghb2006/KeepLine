import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../ocr/ocr_service.dart';
import '../select/select_page.dart';

/// Shows a picked photo and what can be done with it.
class PhotoActionPage extends StatefulWidget {
  const PhotoActionPage({
    super.key,
    required this.path,
    this.readText = recognize,
  });

  final String path;
  final RecognizeText readText;

  @override
  State<PhotoActionPage> createState() => _PhotoActionPageState();
}

class _PhotoActionPageState extends State<PhotoActionPage> {
  bool _reading = false;

  Future<void> _readText() async {
    setState(() => _reading = true);
    List<OcrLine>? lines;
    try {
      lines = await widget.readText(widget.path);
    } on PlatformException {
      // Reported below: lines stays null.
    }
    // The user may have left while the photo was being read.
    if (!mounted) return;
    setState(() => _reading = false);

    if (lines == null) {
      _showMessage('Không đọc được chữ');
    } else if (lines.isEmpty) {
      _showMessage('Không thấy chữ trong ảnh');
    } else {
      await _selectLines(lines);
    }
  }

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _selectLines(List<OcrLine> lines) async {
    final selected = await Navigator.push(
      context,
      MaterialPageRoute<List<OcrLine>>(
        builder: (_) => SelectPage(path: widget.path, lines: lines),
      ),
    );
    if (selected == null || !mounted) return;
    // Temporary; KL-11 opens the editor with these lines instead.
    _showMessage('Đã chọn ${selected.length} dòng');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ảnh đã chọn')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Image.file(
                File(widget.path),
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    const Center(child: Text('Không mở được ảnh')),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: _reading ? null : _readText,
                child: _reading
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Lấy chữ'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
