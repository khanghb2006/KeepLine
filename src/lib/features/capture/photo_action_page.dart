import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Shows a picked photo and what can be done with it.
class PhotoActionPage extends StatelessWidget {
  const PhotoActionPage({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    // Placeholders until KL-07, KL-17 and KL-19 wire up the actions.
    void notReady() =>
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Chức năng đang làm')));

    return Scaffold(
      appBar: AppBar(title: const Text('Ảnh đã chọn')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Image.file(
                File(path),
                width: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) =>
                    const Center(child: Text('Không mở được ảnh')),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final label in ['Lấy chữ', 'Đọc công thức', 'Giải đề'])
                    FilledButton(onPressed: notReady, child: Text(label)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
