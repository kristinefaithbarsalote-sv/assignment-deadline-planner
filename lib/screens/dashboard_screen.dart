import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../services/task_storage.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/task_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
  });

  @override
  State<DashboardScreen> createState() =>
      DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    refreshTasks();
  }

  void refreshTasks() {
    if (!mounted) {
      return;
    }

    setState(() {
      _tasks = TaskStorage.getTasks();
    });
  }

  bool _isSameDay(
    DateTime first,
    DateTime second,
  ) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  Future<void> _deleteTask(
    Task task,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Delete Assignment?',
          ),
          content: Text(
            'Are you sure you want to delete "${task.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              child: const Text(
                'Delete',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await TaskStorage.deleteTask(
        task.id,
      );

      refreshTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();

    // All unfinished assignments.
    final int pending = _tasks.where(
      (task) {
        return !task.isCompleted;
      },
    ).length;

    // Assignments due today whose deadline
    // has NOT passed yet.
    final int dueToday = _tasks.where(
      (task) {
        return !task.isCompleted &&
            _isSameDay(
              task.dueDate,
              now,
            ) &&
            task.dueDate.isAfter(now);
      },
    ).length;

    // Any unfinished assignment whose exact
    // due date/time has already passed.
    final int overdue = _tasks.where(
      (task) {
        return !task.isCompleted &&
            task.dueDate.isBefore(now);
      },
    ).length;

    // Finished assignments.
    final int completed = _tasks.where(
      (task) {
        return task.isCompleted;
      },
    ).length;

    // Future unfinished assignments.
    final List<Task> upcoming = _tasks.where(
      (task) {
        return !task.isCompleted &&
            task.dueDate.isAfter(now);
      },
    ).take(4).toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            refreshTasks();
          },
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1100,
              ),
              child: ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  22,
                  24,
                  22,
                  100,
                ),
                children: [
                  // HEADER
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient:
                              const LinearGradient(
                            colors: [
                              Color(0xFF0F9D8A),
                              Color(0xFF35C2A8),
                            ],
                          ),
                          borderRadius:
                              BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.school_rounded,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(width: 13),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Student Planner',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight:
                                    FontWeight.w700,
                                color:
                                    Color(0xFF14302B),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Your academic workspace',
                              style: TextStyle(
                                fontSize: 12,
                                color:
                                    Color(0xFF6B8A85),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(30),
                          border: Border.all(
                            color: const Color(
                              0xFFD9EBE7,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons
                                  .calendar_today_outlined,
                              size: 15,
                              color:
                                  Color(0xFF0F9D8A),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              DateFormat(
                                'MMM d, yyyy',
                              ).format(now),
                              style:
                                  const TextStyle(
                                fontSize: 12,
                                fontWeight:
                                    FontWeight.w500,
                                color:
                                    Color(0xFF557570),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // WELCOME BANNER
                  Container(
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      gradient:
                          const LinearGradient(
                        begin:
                            Alignment.topLeft,
                        end:
                            Alignment.bottomRight,
                        colors: [
                          Color(0xFF0B8574),
                          Color(0xFF2BB59E),
                        ],
                      ),
                      borderRadius:
                          BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color:
                              const Color(0xFF0F9D8A)
                                  .withValues(
                            alpha: 0.20,
                          ),
                          blurRadius: 25,
                          offset:
                              const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                _greeting(),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  fontWeight:
                                      FontWeight.w500,
                                ),
                              ),

                              const SizedBox(height: 7),

                              const Text(
                                'Stay on top of\nyour deadlines.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  height: 1.15,
                                  fontWeight:
                                      FontWeight.w700,
                                ),
                              ),

                              const SizedBox(height: 10),

                              const Text(
                                'Plan your assignments, organize your workload, and submit on time.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 20),

                        Container(
                          width: 95,
                          height: 95,
                          decoration: BoxDecoration(
                            color: Colors.white
                                .withValues(
                              alpha: 0.14,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons
                                .auto_stories_rounded,
                            size: 45,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // OVERVIEW TITLE
                  const Text(
                    'Overview',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF14302B),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // STAT CARDS
                  LayoutBuilder(
                    builder: (
                      context,
                      constraints,
                    ) {
                      final bool wide =
                          constraints.maxWidth >=
                              760;

                      return GridView.count(
                        crossAxisCount:
                            wide ? 4 : 2,
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio:
                            wide ? 1.85 : 1.45,
                        children: [
                          DashboardStatCard(
                            title: 'Pending',
                            value: pending,
                            icon: Icons
                                .pending_actions_rounded,
                            color:
                                const Color(0xFF2F80ED),
                          ),

                          DashboardStatCard(
                            title: 'Due Today',
                            value: dueToday,
                            icon:
                                Icons.today_rounded,
                            color:
                                const Color(0xFFF2A33A),
                          ),

                          DashboardStatCard(
                            title: 'Overdue',
                            value: overdue,
                            icon: Icons
                                .warning_amber_rounded,
                            color:
                                const Color(0xFFE65B65),
                          ),

                          DashboardStatCard(
                            title: 'Completed',
                            value: completed,
                            icon:
                                Icons.task_alt_rounded,
                            color:
                                const Color(0xFF2E9E6B),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // UPCOMING HEADER
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Upcoming Deadlines',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight:
                                FontWeight.w700,
                            color:
                                Color(0xFF14302B),
                          ),
                        ),
                      ),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFDDF3EF,
                          ),
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${upcoming.length} upcoming',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight:
                                FontWeight.w600,
                            color:
                                Color(0xFF0F9D8A),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // EMPTY UPCOMING STATE
                  if (upcoming.isEmpty)
                    Container(
                      padding:
                          const EdgeInsets.symmetric(
                        vertical: 42,
                        horizontal: 24,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(
                            0xFFDCEDE9,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration:
                                const BoxDecoration(
                              color:
                                  Color(0xFFE3F5F1),
                              shape:
                                  BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons
                                  .event_available_rounded,
                              size: 32,
                              color:
                                  Color(0xFF0F9D8A),
                            ),
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            'You\'re all caught up!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.w600,
                              color:
                                  Color(0xFF14302B),
                            ),
                          ),

                          const SizedBox(height: 6),

                          const Text(
                            'No upcoming deadlines yet.\nTap New Task to create an assignment.',
                            textAlign:
                                TextAlign.center,
                            style: TextStyle(
                              height: 1.5,
                              fontSize: 13,
                              color:
                                  Color(0xFF6B8A85),
                            ),
                          ),
                        ],
                      ),
                    )

                  // UPCOMING TASKS
                  else
                    ...upcoming.map(
                      (task) {
                        return TaskCard(
                          task: task,
                          onToggle: () async {
                            await TaskStorage
                                .toggleTask(
                              task,
                            );

                            refreshTasks();
                          },
                          onDelete: () {
                            _deleteTask(
                              task,
                            );
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final int hour =
        DateTime.now().hour;

    if (hour < 12) {
      return 'Good morning';
    }

    if (hour < 18) {
      return 'Good afternoon';
    }

    return 'Good evening';
  }
}