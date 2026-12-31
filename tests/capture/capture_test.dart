import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quoteshelf/features/capture/photo_action_page.dart';
import 'package:quoteshelf/features/library/home_page.dart';

import '../library/fake_notes.dart';

void main() {
  const actions = ['Lấy chữ', 'Đọc công thức', 'Giải đề'];
  late List<ImageSource> picked;
  String? path;
  Object? error;

  setUp(() {
    picked = [];
    path = 'missing.jpg';
    error = null;
  });

  Future<void> openSheet(WidgetTester tester) async {
    final repo = FakeNotes();
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(
          repository: repo,
          pick: (source) async {
            picked.add(source);
            if (error != null) throw error!;
            return path;
          },
        ),
      ),
    );
    repo.pages.single.complete([]);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String option) async {
    await openSheet(tester);
    await tester.tap(find.text(option));
    await tester.pumpAndSettle();
  }

  void expectStillHome() {
    expect(find.byType(PhotoActionPage), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  }

  testWidgets('1 the button offers camera and gallery', (tester) async {
    await openSheet(tester);
    expect(find.text('Chụp ảnh'), findsOneWidget);
    expect(find.text('Chọn từ thư viện'), findsOneWidget);
  });

  for (final (name, option, source) in [
    ('2 camera', 'Chụp ảnh', ImageSource.camera),
    ('3 gallery', 'Chọn từ thư viện', ImageSource.gallery),
  ]) {
    testWidgets('$name opens the photo with its actions', (tester) async {
      await choose(tester, option);
      expect(picked, [source]);
      final page = tester.widget<PhotoActionPage>(find.byType(PhotoActionPage));
      expect(page.path, path);
      for (final label in actions) {
        expect(find.text(label), findsOneWidget);
      }
    });
  }

  testWidgets('4 closing the sheet picks nothing', (tester) async {
    await openSheet(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(picked, isEmpty);
    expectStillHome();
  });

  testWidgets('5 cancelling the picker stays on Home', (tester) async {
    path = null;
    for (final option in ['Chụp ảnh', 'Chọn từ thư viện']) {
      await choose(tester, option);
      expectStillHome();
    }
    expect(picked, [ImageSource.camera, ImageSource.gallery]);
  });

  for (final (name, option, message) in [
    ('6 camera', 'Chụp ảnh', 'Không mở được camera'),
    ('7 gallery', 'Chọn từ thư viện', 'Không mở được thư viện ảnh'),
  ]) {
    testWidgets('$name error shows a message', (tester) async {
      error = PlatformException(code: 'denied');
      await choose(tester, option);
      expect(find.text(message), findsOneWidget);
      expect(find.byType(PhotoActionPage), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('8 an unwired action says it is not ready', (tester) async {
    await choose(tester, 'Chụp ảnh');
    await tester.tap(find.text('Đọc công thức'));
    await tester.pump();
    expect(find.text('Chức năng đang làm'), findsOneWidget);
  });
}
