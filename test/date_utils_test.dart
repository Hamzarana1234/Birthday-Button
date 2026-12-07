import 'package:birthday_reminder/models/birthday_model.dart';
import 'package:birthday_reminder/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('birthday date helpers', () {
    test('selects the nearest birthday and returns a countdown', () {
      final birthday = Birthday(
        name: 'Ali',
        dateOfBirth: DateTime(1998, 12, 9),
      );

      expect(
        daysUntilBirthday(birthday.dateOfBirth, from: DateTime(2026, 12, 7)),
        2,
      );
    });

    test('uses the next year when this year’s birthday has passed', () {
      expect(
        nextBirthday(DateTime(2000, 3, 10), from: DateTime(2026, 3, 11)),
        DateTime(2027, 3, 10),
      );
    });

    test('formats ordinal suffixes for teen and non-teen ages', () {
      expect(ordinal(21), '21st');
      expect(ordinal(22), '22nd');
      expect(ordinal(13), '13th');
    });
  });
}
