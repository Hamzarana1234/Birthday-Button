import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/birthday_provider.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'services/app_navigation.dart';
import 'services/notification_service.dart';
import 'utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.initialize(AppNavigation.openBirthday);
  runApp(const BirthdayReminderApp());
}

class BirthdayReminderApp extends StatelessWidget {
  const BirthdayReminderApp({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => BirthdayProvider(),
    child: MaterialApp(
      navigatorKey: AppNavigation.navigatorKey,
      title: 'Birthday Reminder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
      routes: {HomeScreen.routeName: (_) => const HomeScreen()},
    ),
  );
}
