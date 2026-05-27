import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/timer_provider.dart';
import 'providers/task_provider.dart';
import 'providers/stats_provider.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Run app first, then init services in background
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TimerProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => StatsProvider()),
      ],
      child: const FocusTomatoApp(),
    ),
  );

  // Initialize database with timeout (non-blocking)
  DatabaseService().getDatabase().timeout(
    const Duration(seconds: 5),
    onTimeout: () {
      debugPrint('Database init timed out');
      return null;
    },
  ).catchError((e) {
    debugPrint('Database init failed: $e');
  });

  // Initialize notifications (non-fatal if fails)
  try {
    await NotificationService().init();
  } catch (e) {
    debugPrint('Notification init failed: $e');
  }
}
