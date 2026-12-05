import 'package:flutter/material.dart';

import 'add_task_screen.dart';
import 'calendar_screen.dart';
import 'dashboard_screen.dart';
import 'task_list_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({
    super.key,
  });

  @override
  State<MainScreen> createState() =>
      _MainScreenState();
}

class _MainScreenState
    extends State<MainScreen> {
  int _selectedIndex = 0;

  final _dashboardKey =
      GlobalKey<DashboardScreenState>();

  final _taskListKey =
      GlobalKey<TaskListScreenState>();

  final _calendarKey =
      GlobalKey<CalendarScreenState>();

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();

    _screens = [
      DashboardScreen(
        key: _dashboardKey,
      ),
      TaskListScreen(
        key: _taskListKey,
      ),
      CalendarScreen(
        key: _calendarKey,
      ),
    ];
  }

  void _refreshAllScreens() {
    _dashboardKey.currentState
        ?.refreshTasks();

    _taskListKey.currentState
        ?.refreshTasks();

    _calendarKey.currentState
        ?.refreshTasks();
  }

  Future<void> _openAddTask() async {
    final bool? result =
        await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return const AddTaskScreen();
        },
      ),
    );

    if (result != true) {
      return;
    }

    _refreshAllScreens();

    setState(() {
      _selectedIndex = 0;
    });

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          'Assignment added successfully.',
        ),
      ),
    );
  }

  void _changeScreen(int index) {
    setState(() {
      _selectedIndex = index;
    });

    _refreshAllScreens();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _openAddTask,
        icon: const Icon(
          Icons.add_rounded,
        ),
        label: const Text(
          'New Task',
        ),
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.05,
              ),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected:
              _changeScreen,
          destinations: const [
            NavigationDestination(
              icon: Icon(
                Icons.home_outlined,
              ),
              selectedIcon: Icon(
                Icons.home_rounded,
              ),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(
                Icons
                    .assignment_outlined,
              ),
              selectedIcon: Icon(
                Icons.assignment_rounded,
              ),
              label: 'Tasks',
            ),
            NavigationDestination(
              icon: Icon(
                Icons
                    .calendar_month_outlined,
              ),
              selectedIcon: Icon(
                Icons
                    .calendar_month_rounded,
              ),
              label: 'Calendar',
            ),
          ],
        ),
      ),
    );
  }
}