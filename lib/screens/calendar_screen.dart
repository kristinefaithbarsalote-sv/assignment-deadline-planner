import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/task.dart';
import '../services/task_storage.dart';
import '../widgets/task_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
  });

  @override
  State<CalendarScreen> createState() =>
      CalendarScreenState();
}

class CalendarScreenState
    extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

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

  List<Task> _tasksForDay(
    DateTime day,
  ) {
    return _tasks.where((task) {
      return task.dueDate.year == day.year &&
          task.dueDate.month == day.month &&
          task.dueDate.day == day.day;
    }).toList();
  }

  Future<void> _deleteTask(
    Task task,
  ) async {
    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Delete Assignment',
          ),
          content: Text(
            'Delete "${task.title}"?',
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
    final List<Task> selectedTasks =
        _tasksForDay(
      _selectedDay,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Deadline Calendar',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Card(
            margin:
                const EdgeInsets.fromLTRB(
              16,
              8,
              16,
              12,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: TableCalendar<Task>(
                firstDay:
                    DateTime.utc(2020, 1, 1),
                lastDay:
                    DateTime.utc(2035, 12, 31),
                focusedDay: _focusedDay,

                selectedDayPredicate:
                    (day) {
                  return isSameDay(
                    _selectedDay,
                    day,
                  );
                },

                eventLoader: _tasksForDay,

                onDaySelected: (
                  selectedDay,
                  focusedDay,
                ) {
                  setState(() {
                    _selectedDay =
                        selectedDay;
                    _focusedDay =
                        focusedDay;
                  });
                },

                onPageChanged:
                    (focusedDay) {
                  _focusedDay =
                      focusedDay;
                },

                headerStyle:
                    const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),

                calendarStyle:
                    CalendarStyle(
                  todayDecoration:
                      BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(
                          alpha: 0.35,
                        ),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration:
                      BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration:
                      BoxDecoration(
                    color: const Color(0xFFF2A33A),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 4,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat(
                      'EEEE, MMMM d',
                    ).format(
                      _selectedDay,
                    ),
                    style:
                        const TextStyle(
                      fontSize: 17,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${selectedTasks.length} task${selectedTasks.length == 1 ? '' : 's'}',
                  style: TextStyle(
                    color:
                        const Color(0xFF6B8A85),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),

          Expanded(
            child: selectedTasks.isEmpty
                ? Center(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(
                        30,
                      ),
                      child: Column(
                        mainAxisSize:
                            MainAxisSize.min,
                        children: [
                          Icon(
                            Icons
                                .event_busy_outlined,
                            size: 64,
                            color: const Color(0xFF9DB3AF),
                          ),
                          const SizedBox(
                            height: 14,
                          ),
                          const Text(
                            'No assignments',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight:
                                  FontWeight
                                      .w600,
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Text(
                            'There are no deadlines scheduled for this date.',
                            textAlign:
                                TextAlign
                                    .center,
                            style: TextStyle(
                              color: const Color(0xFF6B8A85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),
                    itemCount:
                        selectedTasks.length,
                    itemBuilder:
                        (context, index) {
                      final Task task =
                          selectedTasks[
                              index];

                      return TaskCard(
                        task: task,
                        onToggle:
                            () async {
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
          ),
        ],
      ),
    );
  }
}