import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  Color _priorityColor() {
    switch (task.priority) {
      case 'High':
        return const Color(0xFFE65B65);
      case 'Low':
        return const Color(0xFF2E9E6B);
      default:
        return const Color(0xFFF2A33A);
    }
  }

  bool get _isOverdue {
    return !task.isCompleted &&
        task.dueDate.isBefore(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat(
      'MMM d, yyyy • h:mm a',
    );

    final priorityColor = _priorityColor();

    return Card(
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: task.isCompleted,
              onChanged: (_) {
                onToggle();
              },
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      color: task.isCompleted
                          ? const Color(0xFF9DB3AF)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.subject,
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFF6B8A85),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 16,
                        color: _isOverdue
                            ? Color(0xFFE65B65)
                            : const Color(0xFF6B8A85),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          dateFormat.format(
                            task.dueDate,
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            color: _isOverdue
                                ? Color(0xFFE65B65)
                                : const Color(0xFF557570),
                            fontWeight: _isOverdue
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color:
                              priorityColor.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${task.priority} Priority',
                          style: TextStyle(
                            color: priorityColor,
                            fontSize: 11,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_isOverdue)
                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE65B65).withValues(
                              alpha: 0.10,
                            ),
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Overdue',
                            style: TextStyle(
                              color: Color(0xFFE65B65),
                              fontSize: 11,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ),
                      if (task.isCompleted)
                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF2E9E6B).withValues(
                              alpha: 0.10,
                            ),
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Completed',
                            style: TextStyle(
                              color: Color(0xFF2E9E6B),
                              fontSize: 11,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Delete',
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}