/// Turns the lines of a printed page back into sentences.
String joinLines(List<String> lines) {
  final parts = [
    for (final line in lines)
      if (line.trim().isNotEmpty) line.trim(),
  ];
  if (parts.isEmpty) return '';

  final text = StringBuffer();
  var previous = parts.first;
  for (final line in parts.skip(1)) {
    // A trailing hyphen marks a word split across two lines.
    if (previous.endsWith('-')) {
      text.write(previous.substring(0, previous.length - 1));
    } else {
      text
        ..write(previous)
        ..write(_continues(previous, line) ? ' ' : '\n');
    }
    previous = line;
  }
  text.write(previous);
  return text.toString();
}

/// Whether [next] carries on the sentence of [line].
bool _continues(String line, String next) {
  if (line.endsWith(',') || line.endsWith(';')) return true;
  if (RegExp(r'[.!?:]$').hasMatch(line)) return false;
  // Without punctuation, a lower-case start means the sentence is unfinished.
  final first = next.substring(0, 1);
  return first != first.toUpperCase();
}
