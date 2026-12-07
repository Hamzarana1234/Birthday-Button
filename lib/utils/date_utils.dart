import 'package:intl/intl.dart';

import '../models/birthday_model.dart';

DateTime nextBirthday(DateTime dateOfBirth, {DateTime? from}) {
  final today = from ?? DateTime.now();
  final nowDay = DateTime(today.year, today.month, today.day);
  var year = nowDay.year;
  var day = dateOfBirth.day;
  if (dateOfBirth.month == DateTime.february &&
      day == 29 &&
      !_isLeapYear(year)) {
    day = 28;
  }
  var result = DateTime(year, dateOfBirth.month, day);
  if (result.isBefore(nowDay)) {
    year++;
    day = dateOfBirth.day;
    if (dateOfBirth.month == DateTime.february &&
        day == 29 &&
        !_isLeapYear(year)) {
      day = 28;
    }
    result = DateTime(year, dateOfBirth.month, day);
  }
  return result;
}

bool _isLeapYear(int year) =>
    year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

int daysUntilBirthday(DateTime dateOfBirth, {DateTime? from}) {
  final today = from ?? DateTime.now();
  final start = DateTime(today.year, today.month, today.day);
  return nextBirthday(dateOfBirth, from: start).difference(start).inDays;
}

int ageOnNextBirthday(DateTime dateOfBirth, {DateTime? from}) =>
    nextBirthday(dateOfBirth, from: from).year - dateOfBirth.year;

String ordinal(int value) {
  final mod100 = value % 100;
  if (mod100 >= 11 && mod100 <= 13) return '${value}th';
  switch (value % 10) {
    case 1:
      return '${value}st';
    case 2:
      return '${value}nd';
    case 3:
      return '${value}rd';
    default:
      return '${value}th';
  }
}

String birthdayCountdown(Birthday birthday) {
  final days = daysUntilBirthday(birthday.dateOfBirth);
  if (days == 0) return 'Today';
  if (days == 1) return 'Tomorrow';
  return 'In $days days';
}

String formatBirthdayDate(DateTime date) => DateFormat('MMMM d').format(date);

List<Birthday> sortByNextBirthday(Iterable<Birthday> birthdays) {
  final sorted = birthdays.toList();
  sorted.sort((a, b) {
    final dateOrder = nextBirthday(a.dateOfBirth)
        .compareTo(nextBirthday(b.dateOfBirth));
    return dateOrder != 0 ? dateOrder : a.name.compareTo(b.name);
  });
  return sorted;
}
