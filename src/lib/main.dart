import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'db/auth_service.dart';
import 'db/notes_repo.dart';
import 'features/auth/login_page.dart';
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
  final client = Supabase.instance.client;
  runApp(
    MyApp(
      auth: SupabaseAuthService(
        client.auth,
        webClientId: const String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
      ),
      repository: SupabaseNoteRepository(client),
    ),
  );
}

/// Scope the navigator and all its routes to the current account.
class MyApp extends StatelessWidget {
  const MyApp({super.key, this.auth, this.repository});

  final AuthService? auth;
  final NoteRepository? repository;

  @override
  Widget build(BuildContext context) {
    final service = auth;
    if (service == null) return _app(repository);
    return StreamBuilder<String?>(
      initialData: service.currentUserId,
      stream: service.userIdChanges,
      builder: (context, snapshot) {
        final uid = snapshot.data;
        return _app(uid == null ? null : repository, key: ValueKey(uid));
      },
    );
  }

  Widget _app(NoteRepository? repo, {Key? key}) => MaterialApp(
    key: key,
    title: 'Sổ Câu Hay',
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    home: repo == null
        ? LoginPage(auth: auth)
        : HomePage(
            repository: repo,
            onSignOut: auth?.signOut,
            key: ObjectKey(repo),
          ),
  );
}
