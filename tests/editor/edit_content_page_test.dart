import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quoteshelf/features/editor/edit_content_page.dart';

void main() {
  late List<String> received;
  var done = false;
  bool? result;

  setUp(() {
    received = [];
    done = false;
    result = null;
  });

  Future<void> open(WidgetTester tester, {String? imagePath}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.push(
                context,
                MaterialPageRoute<bool>(
                  builder: (_) => EditContentPage(
                    initialText: 'Chữ có sẵn',
                    imagePath: imagePath,
                    onNext: (text) async {
                      received.add(text);
                      return done;
                    },
                  ),
                ),
              );
            },
            child: const Text('Mở'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.text('Tiếp'));
    await tester.pumpAndSettle();
  }

  testWidgets('1 passes on the edited text', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), '  Chữ đã sửa #hay \n');
    await tester.pump();
    await next(tester);

    expect(received, ['Chữ đã sửa #hay']);
  });

  testWidgets('2 disables next for an empty text', (tester) async {
    await open(tester);
    for (final text in ['', '  \n ']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    }
  });

  testWidgets('3 closes after saving', (tester) async {
    done = true;
    await open(tester);
    await next(tester);

    expect(find.byType(EditContentPage), findsNothing);
    expect(result, isTrue);
  });

  testWidgets('4 keeps the text when not saved', (tester) async {
    await open(tester);
    await next(tester);

    expect(find.byType(EditContentPage), findsOneWidget);
    expect(find.text('Chữ có sẵn'), findsOneWidget);
  });

  testWidgets('5 enlarges the photo and comes back', (tester) async {
    await open(tester, imagePath: 'photo.jpg');
    await tester.enterText(find.byType(TextField), 'Đã sửa');
    await tester.tap(
      find.ancestor(of: find.byType(Image), matching: find.byType(InkWell)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(find.text('Đã sửa'), findsOneWidget);
  });

  testWidgets('6 shows no photo without a path', (tester) async {
    await open(tester);

    expect(find.byType(Image), findsNothing);
  });
}
