import 'dart:math';

import 'package:flutter/painting.dart';

/// Maps [point], in pixels of a photo of size [image], to its place inside a
/// [frame] that shows the photo centred with [BoxFit.contain].
Offset imagePointToScreen(Offset point, Size image, Size frame) {
  final fitted = applyBoxFit(BoxFit.contain, image, frame);
  final shown = Alignment.center.inscribe(
    fitted.destination,
    Offset.zero & frame,
  );
  return shown.topLeft + point * (shown.width / image.width);
}

/// [imagePointToScreen] for a rectangle.
Rect imageRectToScreen(Rect box, Size image, Size frame) => Rect.fromPoints(
  imagePointToScreen(box.topLeft, image, frame),
  imagePointToScreen(box.bottomRight, image, frame),
);

/// Index of the first outline holding [point], or null.
int? lineAt(Offset point, List<Path> outlines) {
  final index = outlines.indexWhere((outline) => outline.contains(point));
  return index < 0 ? null : index;
}

/// Indexes of the outlines crossed on the way [from] one point [to] another, in
/// the order they are met.
Set<int> linesAlong(Offset from, Offset to, List<Path> outlines) {
  // A fast swipe reports points far apart, so the gap is sampled to avoid
  // jumping over a thin line.
  const spacing = 4;
  final steps = max(1, ((to - from).distance / spacing).ceil());
  return {
    for (var step = 0; step <= steps; step++)
      ?lineAt(Offset.lerp(from, to, step / steps)!, outlines),
  };
}
