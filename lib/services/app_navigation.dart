import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../screens/card_preview_screen.dart';

class AppNavigation {
  static final navigatorKey = GlobalKey<NavigatorState>();
  static bool _isReady = false;
  static String? _pendingPayload;

  static Future<void> openBirthday(String? payload) async {
    if (!_isReady) {
      _pendingPayload = payload;
      return;
    }
    final id = int.tryParse(payload ?? '');
    if (id == null) return;
    final birthday = await DatabaseHelper.instance.getById(id);
    if (birthday == null) return;
    navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => CardPreviewScreen(birthday: birthday),
      ),
    );
  }

  static void markReady() {
    _isReady = true;
    final payload = _pendingPayload;
    _pendingPayload = null;
    if (payload != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => openBirthday(payload),
      );
    }
  }
}
