import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../services/task_storage.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({
    super.key,
  });

  @override
  State<AddTaskScreen> createState() =>
      _AddTaskScreenState();
}

class _AddTaskScreenState
    extends State<AddTaskScreen> {
  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final TextEditingController _titleController =
      TextEditingController();

  final TextEditingController _subjectController =
      TextEditingController();

  final TextEditingController
      _descriptionController =
      TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  String _priority = 'Medium';

  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime now = DateTime.now();

    final DateTime? result =
        await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(
        now.year,
        now.month,
        now.day,
      ),
      lastDate: DateTime(
        now.year + 10,
        12,
        31,
      ),
    );

    if (result != null) {
      setState(() {
        _selectedDate = result;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? result =
        await showTimePicker(
      context: context,
      initialTime:
          _selectedTime ?? TimeOfDay.now(),
    );

    if (result != null) {
      setState(() {
        _selectedTime = result;
      });
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      _showMessage(
        'Please select a due date.',
      );
      return;
    }

    if (_selectedTime == null) {
      _showMessage(
        'Please select a due time.',
      );
      return;
    }

    final DateTime dueDate = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (dueDate.isBefore(DateTime.now())) {
      _showMessage(
        'The deadline cannot be in the past.',
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final Task task = Task(
        id: DateTime.now()
            .microsecondsSinceEpoch
            .toString(),
        title: _titleController.text.trim(),
        subject: _subjectController.text.trim(),
        description:
            _descriptionController.text.trim(),
        dueDate: dueDate,
        priority: _priority,
        isCompleted: false,
        createdAt: DateTime.now(),
      );

      await TaskStorage.addTask(task);

      if (!mounted) {
        return;
      }

      Navigator.pop(
        context,
        true,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _saving = false;
      });

      _showMessage(
        'Unable to save the assignment.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Assignment',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Assignment Details',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(
                      fontWeight:
                          FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Add the details and deadline for your assignment.',
                style: TextStyle(
                  color: Color(0xFF6B8A85),
                ),
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _titleController,
                textInputAction:
                    TextInputAction.next,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Assignment Title',
                  hintText:
                      'Example: Final Project',
                  prefixIcon: Icon(
                    Icons.assignment_outlined,
                  ),
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Assignment title is required.';
                  }

                  if (value.trim().length < 3) {
                    return 'Enter at least 3 characters.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller:
                    _subjectController,
                textInputAction:
                    TextInputAction.next,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Subject / Course',
                  hintText:
                      'Example: APP DEV',
                  prefixIcon: Icon(
                    Icons.school_outlined,
                  ),
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Subject is required.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller:
                    _descriptionController,
                minLines: 3,
                maxLines: 5,
                decoration:
                    const InputDecoration(
                  labelText: 'Description',
                  hintText:
                      'Add notes or instructions...',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(
                    Icons.notes_rounded,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons
                            .calendar_today_rounded,
                      ),
                      title: const Text(
                        'Due Date',
                      ),
                      subtitle: Text(
                        _selectedDate == null
                            ? 'Select a date'
                            : DateFormat(
                                'EEEE, MMMM d, yyyy',
                              ).format(
                                _selectedDate!,
                              ),
                      ),
                      trailing: const Icon(
                        Icons
                            .chevron_right_rounded,
                      ),
                      onTap: _selectDate,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons
                            .access_time_rounded,
                      ),
                      title: const Text(
                        'Due Time',
                      ),
                      subtitle: Text(
                        _selectedTime == null
                            ? 'Select a time'
                            : _selectedTime!
                                .format(context),
                      ),
                      trailing: const Icon(
                        Icons
                            .chevron_right_rounded,
                      ),
                      onTap: _selectTime,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration:
                    const InputDecoration(
                  labelText: 'Priority',
                  prefixIcon: Icon(
                    Icons.flag_outlined,
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Low',
                    child: Text(
                      'Low Priority',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Medium',
                    child: Text(
                      'Medium Priority',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'High',
                    child: Text(
                      'High Priority',
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() {
                    _priority = value;
                  });
                },
              ),

              const SizedBox(height: 30),

              FilledButton.icon(
                onPressed:
                    _saving ? null : _saveTask,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.save_outlined,
                      ),
                label: Text(
                  _saving
                      ? 'Saving...'
                      : 'Save Assignment',
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}