import 'package:material_ui/material_ui.dart';

import '../../db/auth_service.dart';

/// Offers Google sign-in. A null [auth] means the app is not configured.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.auth});

  final AuthService? auth;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _busy = false;

  Future<void> _signIn() async {
    final auth = widget.auth;
    if (auth == null) return _show('Thiếu cấu hình');
    setState(() => _busy = true);
    try {
      await auth.signInWithGoogle();
    } on MissingConfigException {
      _show('Thiếu cấu hình');
    } catch (error) {
      debugPrint('Sign-in failed: $error');
      _show('Đăng nhập thất bại, thử lại');
    } finally {
      // A successful sign-in has already replaced this page.
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sổ Câu Hay')),
    body: Center(
      child: FilledButton(
        onPressed: _busy ? null : _signIn,
        child: const Text('Đăng nhập bằng Google'),
      ),
    ),
  );
}
