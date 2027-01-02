import 'package:flutter_test/flutter_test.dart';
import 'package:quoteshelf/features/editor/join_lines.dart';

void main() {
  for (final (name, lines, expected) in [
    (
      '1 joins an unfinished sentence',
      ['Học', 'tập suốt đời'],
      'Học tập suốt đời',
    ),
    ('2 mends a split word', ['bất-', 'tận'], 'bấttận'),
    (
      '3 joins after a comma or semicolon',
      ['Học,', 'Hỏi;', 'Hiểu'],
      'Học, Hỏi; Hiểu',
    ),
    (
      '4 breaks after a sentence',
      ['Xong rồi.', 'Câu mới'],
      'Xong rồi.\nCâu mới',
    ),
    (
      '5 breaks after a question even before lower case',
      ['Thật ư?', 'thật'],
      'Thật ư?\nthật',
    ),
    (
      '6 keeps lines starting upper case or with digits',
      ['Chương một', 'Mở đầu', '2026'],
      'Chương một\nMở đầu\n2026',
    ),
    (
      '7 knows Vietnamese lower case',
      ['Đi một ngày', 'đàng'],
      'Đi một ngày đàng',
    ),
    ('8 drops spaces and blank lines', ['  Một ', '   ', 'hai'], 'Một hai'),
  ]) {
    test(name, () => expect(joinLines(lines), expected));
  }

  test('9 accepts one line or none', () {
    expect(joinLines(['Một']), 'Một');
    expect(joinLines([]), '');
  });
}
