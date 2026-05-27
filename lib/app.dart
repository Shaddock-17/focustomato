import 'package:flutter/material.dart' show Icons;
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/home_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/stats_screen.dart';
import 'utils/constants.dart';

class FocusTomatoApp extends StatelessWidget {
  const FocusTomatoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('zh', 'CN'),
        Locale('en', 'US'),
      ],
      theme: const CupertinoThemeData(
        brightness: Brightness.light,
        primaryColor: AppConstants.focusColor,
        scaffoldBackgroundColor: AppConstants.bgColor,
        barBackgroundColor: AppConstants.bgColor,
        textTheme: CupertinoTextThemeData(
          textStyle: TextStyle(color: AppConstants.textPrimary),
        ),
      ),
      home: CupertinoTabScaffold(
        tabBar: CupertinoTabBar(
          activeColor: AppConstants.focusColor,
          inactiveColor: AppConstants.textSecondary,
          backgroundColor: CupertinoColors.white,
          border: const Border(top: BorderSide(color: AppConstants.dividerColor, width: 0.5)),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.timer_outlined, size: 22), label: '计时'),
            BottomNavigationBarItem(icon: Icon(Icons.checklist_rtl_outlined, size: 22), label: '任务'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined, size: 22), label: '统计'),
          ],
        ),
        tabBuilder: (context, index) {
          switch (index) {
            case 0:
              return const HomeScreen();
            case 1:
              return const TasksScreen();
            case 2:
              return const StatsScreen();
            default:
              return const HomeScreen();
          }
        },
      ),
    );
  }
}
