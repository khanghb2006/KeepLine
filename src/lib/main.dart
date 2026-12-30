import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'db/notes_repo.dart';
import 'features/library/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_ANON_KEY');
  if (url.isEmpty || key.isEmpty) {
    runApp(const MyApp());
    return;
  }
  await Supabase.initialize(url: url, publishableKey: key);
  runApp(MyApp(client: Supabase.instance.client));
}

/// Scope the navigator and all its routes to the current account.
class MyApp extends StatelessWidget {
  const MyApp({super.key, this.client, this.repository});

  final SupabaseClient? client;
  final NoteRepository? repository;

  @override
  Widget build(BuildContext context) {
    final db = client;
    if (db == null) return _app(repository);
    final repo = SupabaseNoteRepository(db);
    return StreamBuilder<String?>(
      initialData: db.auth.currentUser?.id,
      stream: db.auth.onAuthStateChange
          .map((event) => event.session?.user.id)
          .distinct(),
      builder: (context, snapshot) {
        final uid = snapshot.data;
        return _app(uid == null ? null : repo, key: ValueKey(uid));
      },
    );
  }

  Widget _app(NoteRepository? repo, {Key? key}) => MaterialApp(
    key: key,
    title: 'Sổ Câu Hay',
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    home: repo == null
        ? Scaffold(
            appBar: AppBar(title: const Text('Sổ Câu Hay')),
            body: const Center(child: Text('Đăng nhập để xem thư viện')),
          )
        : HomePage(repository: repo, key: ObjectKey(repo)),
  );
}
