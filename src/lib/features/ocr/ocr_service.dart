import 'dart:ui';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// One line of text found in a photo; [box] is in the photo's pixels.
class OcrLine {
  const OcrLine(this.text, this.box);

  final String text;
  final Rect box;
}

typedef RecognizeText = Future<List<OcrLine>> Function(String path);

/// Reads the text of the photo at [path] on the device, in reading order.
Future<List<OcrLine>> recognize(String path) async {
  // The Latin model covers Vietnamese diacritics.
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final result = await recognizer.processImage(InputImage.fromFilePath(path));
    return sortLines([
      for (final block in result.blocks)
        for (final line in block.lines) OcrLine(line.text, line.boundingBox),
    ]);
  } finally {
    await recognizer.close();
  }
}

/// Orders lines top to bottom, and left to right within one row.
List<OcrLine> sortLines(List<OcrLine> lines) {
  final byHeight = [...lines]
    ..sort((a, b) => a.box.center.dy.compareTo(b.box.center.dy));

  // Comparing tops alone would swap the parts of a row in a tilted photo, so
  // lines whose centre falls inside each other's height share a row.
  final rows = <List<OcrLine>>[];
  for (final line in byHeight) {
    final first = rows.isEmpty ? null : rows.last.first.box;
    if (first != null &&
        (line.box.center.dy < first.bottom || first.center.dy > line.box.top)) {
      rows.last.add(line);
    } else {
      rows.add([line]);
    }
  }

  return [
    for (final row in rows)
      ...row..sort((a, b) => a.box.left.compareTo(b.box.left)),
  ];
}
