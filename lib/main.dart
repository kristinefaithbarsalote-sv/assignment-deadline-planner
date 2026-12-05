import 'package:flutter/material.dart';

import 'screens/main_screen.dart';
import 'services/task_storage.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await TaskStorage.initialize();
  await NotificationService.initialize();
  await NotificationService.restoreReminders(TaskStorage.getTasks());

  runApp(
    const AssignmentPlannerApp(),
  );
}

class AssignmentPlannerApp extends StatelessWidget {
  const AssignmentPlannerApp({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0F9D8A);
    const backgroundColor = Color(0xFFF2FAF8);

    return MaterialApp(
      title: 'Assignment & Deadline Planner',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,

        fontFamily: 'Arial',

        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.light,
        ),

        scaffoldBackgroundColor: backgroundColor,

        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          backgroundColor: backgroundColor,
          surfaceTintColor: Colors.transparent,
          foregroundColor: Color(0xFF14302B),
        ),

        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFFD9EBE7),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: primaryColor,
              width: 1.8,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFFE65B65),
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(
              color: Color(0xFFE65B65),
              width: 1.8,
            ),
          ),
        ),

        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        floatingActionButtonTheme:
            const FloatingActionButtonThemeData(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 4,
        ),

        navigationBarTheme: NavigationBarThemeData(
          height: 72,
          backgroundColor: Colors.white,
          indicatorColor:
              primaryColor.withValues(alpha: 0.12),
          surfaceTintColor: Colors.transparent,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) {
              return TextStyle(
                fontSize: 12,
                fontWeight: states.contains(
                  WidgetState.selected,
                )
                    ? FontWeight.w600
                    : FontWeight.w500,
                color: states.contains(
                  WidgetState.selected,
                )
                    ? primaryColor
                    : const Color(0xFF6B8A85),
              );
            },
          ),
        ),
      ),

      home: const MainScreen(),
    );
  }
}