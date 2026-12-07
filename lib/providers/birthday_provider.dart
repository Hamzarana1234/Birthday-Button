import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/birthday_model.dart';
import '../services/notification_service.dart';
import '../utils/date_utils.dart';

class BirthdayProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;
  List<Birthday> _birthdays = [];
  List<Birthday> _searchResults = [];
  String _query = '';
  bool _isLoading = false;
  Object? _notificationError;

  List<Birthday> get birthdays =>
      _query.isEmpty ? sortByNextBirthday(_birthdays) : _searchResults;
  List<Birthday> get upcomingBirthdays => birthdays
      .where((birthday) => daysUntilBirthday(birthday.dateOfBirth) > 0)
      .toList();
  List<Birthday> get todaysBirthdays => birthdays
      .where((birthday) => daysUntilBirthday(birthday.dateOfBirth) == 0)
      .toList();
  bool get isLoading => _isLoading;
  String get query => _query;
  Object? get notificationError => _notificationError;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _birthdays = await _database.getAll();
      _searchResults = _query.isEmpty
          ? _birthdays
          : await _database.search(_query);
      _notificationError = null;
      try {
        await NotificationService.instance.rescheduleAll(_birthdays);
      } catch (error, stackTrace) {
        _notificationError = error;
        debugPrint('Could not reschedule birthday notifications: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setQuery(String value) async {
    _query = value.trim();
    if (_query.isEmpty) {
      _searchResults = _birthdays;
      notifyListeners();
      return;
    }
    final results = await _database.search(_query);
    if (_query != value.trim()) return;
    _searchResults = results;
    notifyListeners();
  }

  Future<void> add(Birthday birthday) async {
    await _database.insert(birthday);
    await load();
  }

  Future<void> update(Birthday birthday) async {
    await _database.update(birthday);
    await load();
  }

  Future<void> delete(Birthday birthday) async {
    final id = birthday.id;
    if (id == null) return;
    await _database.delete(id);
    await NotificationService.instance.cancel(id);
    await load();
  }
}
