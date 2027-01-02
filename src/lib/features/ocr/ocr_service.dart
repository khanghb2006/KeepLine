import 'dart:math';
import 'dart:ui';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// One line of text found in a photo, measured in the photo's pixels.
class OcrLine {
  const OcrLine(this.text, this.box, {this.angle = 0, this._corners});

  final String text;

  /// Upright rectangle around the line.
  final Rect box;

  /// How far the text is turned, in degrees clockwise.
  final double angle;

  final List<Offset>? _corners;

  /// The line's four corners, clockwise from the top left of the text.
  List<Offset> get corners =>
      _corners ?? [box.topLeft, box.topRight, box.bottomRight, box.bottomLeft];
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
        for (final line in block.lines)
          OcrLine(
            line.text,
            line.boundingBox,
            angle: line.angle ?? 0,
            corners: line.cornerPoints.length == 4
                ? [
                    for (final point in line.cornerPoints)
                      Offset(point.x.toDouble(), point.y.toDouble()),
                  ]
                : null,
          ),
    ]);
  } finally {
    await recognizer.close();
  }
}

/// Orders lines top to bottom, and left to right within one row, as seen by
/// someone reading the text, however it is turned in the photo.
List<OcrLine> sortLines(List<OcrLine> lines) {
  if (lines.isEmpty) return [];
  // The median ignores the odd line that is turned differently.
  final angles = [for (final line in lines) line.angle]..sort();
  final turn = angles[angles.length ~/ 2] * pi / 180;
  final upright = {for (final line in lines) line: _turnBack(line, turn)};

  final byHeight = [...lines]
    ..sort((a, b) => upright[a]!.center.dy.compareTo(upright[b]!.center.dy));

  // Comparing tops alone would swap the parts of a row in a tilted photo, so
  // lines whose centre falls inside each other's height share a row.
  final rows = <List<OcrLine>>[];
  for (final line in byHeight) {
    final box = upright[line]!;
    final first = rows.isEmpty ? null : upright[rows.last.first];
    if (first != null &&
        (box.center.dy < first.bottom || first.center.dy > box.top)) {
      rows.last.add(line);
    } else {
      rows.add([line]);
    }
  }

  return [
    for (final row in rows)
      ...row..sort((a, b) => upright[a]!.left.compareTo(upright[b]!.left)),
  ];
}

/// The rectangle [line] covers once the photo is turned back by [turn] radians.
Rect _turnBack(OcrLine line, double turn) {
  final points = [
    for (final corner in line.corners)
      Offset(
        corner.dx * cos(turn) + corner.dy * sin(turn),
        corner.dy * cos(turn) - corner.dx * sin(turn),
      ),
  ];
  final xs = points.map((point) => point.dx);
  final ys = points.map((point) => point.dy);
  return Rect.fromLTRB(
    xs.reduce(min),
    ys.reduce(min),
    xs.reduce(max),
    ys.reduce(max),
  );
}
