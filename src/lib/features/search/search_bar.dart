import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Debounces typed queries and restores the library immediately on clear.
class NoteSearchBar extends StatefulWidget {
  const NoteSearchBar({super.key, required this.onQueryChanged});

  final ValueChanged<String> onQueryChanged;

  @override
  State<NoteSearchBar> createState() => _NoteSearchBarState();
}

class _NoteSearchBarState extends State<NoteSearchBar> {
  final _controller = TextEditingController();
  Timer? _timer;
  String _lastQuery = '';

  void _changed(String input) {
    _timer?.cancel();
    final query = input.trim();
    if (query == _lastQuery) return;
    if (query.isEmpty) {
      _submit(query);
    } else {
      _timer = Timer(const Duration(milliseconds: 250), () => _submit(query));
    }
  }

  void _submit(String query) {
    _lastQuery = query;
    widget.onQueryChanged(query);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
    child: TextField(
      controller: _controller,
      onChanged: _changed,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Tìm ghi chú, sách, tác giả',
        prefixIcon: const Icon(Icons.search),
        border: const OutlineInputBorder(),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, child) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Xóa tìm kiếm',
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    _changed('');
                  },
                ),
        ),
      ),
    ),
  );
}
