import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../db/notes_repo.dart';
import 'photo_action_page.dart';

/// Returns the path of the picked photo, or null when the user cancels.
typedef PickPhoto = Future<String?> Function(ImageSource source);

Future<String?> pickPhoto(ImageSource source) async {
  // 2048 px is enough for OCR and keeps the upload to the AI small.
  final file = await ImagePicker().pickImage(
    source: source,
    maxWidth: 2048,
    maxHeight: 2048,
    imageQuality: 90,
  );
  return file?.path;
}

/// Asks for a source, picks a photo and opens it with the available actions.
/// Returns true when something was saved.
Future<bool> startCapture(
  BuildContext context, {
  required NoteRepository repository,
  PickPhoto pick = pickPhoto,
}) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Chụp ảnh'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Chọn từ thư viện'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null || !context.mounted) return false;

  try {
    final path = await pick(source);
    if (path == null || !context.mounted) return false;
    final saved = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => PhotoActionPage(path: path, repository: repository),
      ),
    );
    if (saved != true || !context.mounted) return false;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Đã lưu')));
    return true;
  } on PlatformException {
    if (!context.mounted) return false;
    final message = source == ImageSource.camera
        ? 'Không mở được camera'
        : 'Không mở được thư viện ảnh';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    return false;
  }
}
