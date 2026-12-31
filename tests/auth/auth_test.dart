import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quoteshelf/db/note.dart';
import 'package:quoteshelf/db/auth_service.dart';
import 'package:quoteshelf/main.dart';

import '../library/fake_notes.dart';

class FakeAuth implements AuthService {
  FakeAuth([this.currentUserId]);

  final _changes = StreamController<String?>.broadcast();
  int signInCalls = 0;
  Future<void> Function()? onSignIn;

  @override
  String? currentUserId;

  @override
  Stream<String?> get userIdChanges => _changes.stream;

  void emit(String? userId) {
    currentUserId = userId;
    _changes.add(userId);
  }

  @override
  Future<void> signInWithGoogle() async {
    signInCalls++;
    await onSignIn?.call();
  }

  @override
  Future<void> signOut() async => emit(null);
}

/// Serves only the notes of whoever is signed in.
class UserNotes extends FakeNotes {
  UserNotes(this.auth);

  final FakeAuth auth;

  @override
  Stream<List<Note>> watchNotes({int offset = 0}) =>
      Stream.value([sample(1, title: 'Ghi chú của ${auth.currentUserId}')]);
}

void main() {
  final loginButton = find.text('Đăng nhập bằng Google');
  final logoutButton = find.byTooltip('Đăng xuất');

  Future<void> open(WidgetTester tester, FakeAuth auth) async {
    await tester.pumpWidget(MyApp(auth: auth, repository: UserNotes(auth)));
    await tester.pumpAndSettle();
  }

  bool loginEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed != null;

  testWidgets('01 signed out shows the login page', (tester) async {
    await open(tester, FakeAuth());
    expect(loginButton, findsOneWidget);
    expect(logoutButton, findsNothing);
  });

  testWidgets('02 an existing session goes straight home', (tester) async {
    await open(tester, FakeAuth('a'));
    expect(find.text('Ghi chú của a'), findsOneWidget);
    expect(logoutButton, findsOneWidget);
    expect(loginButton, findsNothing);
  });

  testWidgets('03 a successful sign-in opens home', (tester) async {
    final auth = FakeAuth();
    auth.onSignIn = () async => auth.emit('a');
    await open(tester, auth);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Ghi chú của a'), findsOneWidget);
  });

  testWidgets('04 cancelling stays on the login page quietly', (tester) async {
    final auth = FakeAuth();
    await open(tester, auth);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(loginButton, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(loginEnabled(tester), isTrue);
  });

  testWidgets('05 a failed sign-in shows a message', (tester) async {
    final auth = FakeAuth()..onSignIn = () async => throw Exception('network');
    await open(tester, auth);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập thất bại, thử lại'), findsOneWidget);
    expect(loginEnabled(tester), isTrue);
  });

  testWidgets('06 a second tap is ignored while signing in', (tester) async {
    final pending = Completer<void>();
    final auth = FakeAuth()..onSignIn = () => pending.future;
    await open(tester, auth);
    await tester.tap(loginButton);
    await tester.pump();
    await tester.tap(loginButton);
    await tester.pump();
    expect(auth.signInCalls, 1);
    expect(loginEnabled(tester), isFalse);
    pending.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('07 signing out returns to the login page', (tester) async {
    await open(tester, FakeAuth('a'));
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();
    expect(loginButton, findsOneWidget);
  });

  testWidgets('08 losing the session closes the detail page', (tester) async {
    final auth = FakeAuth('a');
    final repo = UserNotes(auth)..detail = (_) async => sample(1);
    await tester.pumpWidget(MyApp(auth: auth, repository: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ghi chú của a'));
    await tester.pumpAndSettle();
    expect(find.text('Nội dung 1'), findsOneWidget);
    auth.emit(null);
    await tester.pumpAndSettle();
    expect(loginButton, findsOneWidget);
    expect(find.text('Nội dung 1'), findsNothing);
  });

  testWidgets('09 switching accounts drops the previous notes', (tester) async {
    final auth = FakeAuth('a');
    await open(tester, auth);
    auth.emit(null);
    await tester.pumpAndSettle();
    auth.emit('b');
    await tester.pumpAndSettle();
    expect(find.text('Ghi chú của b'), findsOneWidget);
    expect(find.text('Ghi chú của a'), findsNothing);
  });

  testWidgets('10 missing configuration is reported', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(loginButton);
    await tester.pumpAndSettle();
    expect(find.text('Thiếu cấu hình'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
