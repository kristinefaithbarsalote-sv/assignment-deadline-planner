import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/task_storage.dart';
import '../widgets/task_card.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({
    super.key,
  });

  @override
  State<TaskListScreen> createState() =>
      TaskListScreenState();
}

class TaskListScreenState
    extends State<TaskListScreen> {
  List<Task> _tasks = [];

  String _filter = 'All';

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

  List<Task> get _filteredTasks {
    final DateTime now = DateTime.now();

    switch (_filter) {
      case 'Pending':
        return _tasks.where((task) {
          return !task.isCompleted;
        }).toList();

      case 'Completed':
        return _tasks.where((task) {
          return task.isCompleted;
        }).toList();

      case 'Overdue':
        return _tasks.where((task) {
          return !task.isCompleted &&
              task.dueDate.isBefore(now);
        }).toList();

      case 'High':
        return _tasks.where((task) {
          return task.priority == 'High';
        }).toList();

      default:
        return _tasks;
    }
  }

  Future<void> _toggleTask(
    Task task,
  ) async {
    await TaskStorage.toggleTask(task);

    refreshTasks();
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

    if (confirmed != true) {
      return;
    }

    await TaskStorage.deleteTask(
      task.id,
    );

    refreshTasks();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Assignment deleted.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Task> tasks =
        _filteredTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Assignments',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 55,
            child: ListView(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              scrollDirection:
                  Axis.horizontal,
              children: [
                'All',
                'Pending',
                'Completed',
                'Overdue',
                'High',
              ].map((filter) {
                return Padding(
                  padding:
                      const EdgeInsets.only(
                    right: 8,
                  ),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected:
                        _filter == filter,
                    onSelected: (_) {
                      setState(() {
                        _filter = filter;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: () async {
                      refreshTasks();
                    },
                    child:
                        ListView.builder(
                      padding:
                          const EdgeInsets.all(
                        16,
                      ),
                      itemCount:
                          tasks.length,
                      itemBuilder:
                          (context, index) {
                        final Task task =
                            tasks[index];

                        return TaskCard(
                          task: task,
                          onToggle: () {
                            _toggleTask(
                              task,
                            );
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
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 72,
              color: const Color(0xFF9DB3AF),
            ),
            const SizedBox(height: 16),
            const Text(
              'No assignments found',
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                    FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Assignments matching this filter will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF6B8A85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}