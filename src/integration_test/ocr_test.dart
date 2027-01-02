import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:quoteshelf/features/ocr/ocr_service.dart';

// Needs a real Android device: ML Kit does not run on the host.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('1 reads Vietnamese text from a photo', () async {
    final data = await rootBundle.load('test_assets/sample_vi_1.jpg');
    final directory = await Directory.systemTemp.createTemp('ocr');
    addTearDown(() => directory.delete(recursive: true));
    final photo = File('${directory.path}/sample.jpg');
    await photo.writeAsBytes(data.buffer.asUint8List());

    final lines = await recognize(photo.path);

    expect(lines, isNotEmpty);
    expect(lines.map((line) => line.text).join(' '), contains('nguồn'));
  });
}
