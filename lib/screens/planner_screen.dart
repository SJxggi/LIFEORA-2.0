import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlannerTask {
  const PlannerTask({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.isCompleted,
  });

  final String id;
  final String title;
  final DateTime dueDate;
  final bool isCompleted;

  PlannerTask copyWith({
    String? title,
    DateTime? dueDate,
    bool? isCompleted,
  }) {
    return PlannerTask(
      id: id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dueDate': dueDate.toIso8601String(),
        'isCompleted': isCompleted,
      };

  factory PlannerTask.fromJson(Map<String, dynamic> json) {
    return PlannerTask(
      id: json['id'] as String,
      title: json['title'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  static const String _storageKey = 'lifeora_planner_tasks_v1';

  List<PlannerTask> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedData = preferences.getString(_storageKey);

      if (savedData != null && savedData.isNotEmpty) {
        final decoded = jsonDecode(savedData) as List<dynamic>;
        _tasks = decoded
            .map((item) =>
                PlannerTask.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      _tasks = [];
    }

    if (!mounted) return;
    setState(() {
      _tasks.sort(_compareTasks);
      _isLoading = false;
    });
  }

  int _compareTasks(PlannerTask a, PlannerTask b) {
    if (a.isCompleted != b.isCompleted) {
      return a.isCompleted ? 1 : -1;
    }
    return a.dueDate.compareTo(b.dueDate);
  }

  Future<void> _saveTasks() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_tasks.map((task) => task.toJson()).toList());
    await preferences.setString(_storageKey, encoded);
  }

  Future<void> _showTaskDialog({PlannerTask? task}) async {
    String titleText = task?.title ?? '';
    DateTime selectedDate =
        task?.dueDate ?? DateUtils.dateOnly(DateTime.now());

    final result = await showDialog<PlannerTask>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(task == null ? 'Add a task' : 'Edit task'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    initialValue: titleText,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 80,
                    onChanged: (value) => titleText = value,
                    decoration: const InputDecoration(
                      labelText: 'Task title',
                      hintText: 'What do you need to do?',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: dialogContext,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() {
                          selectedDate = DateUtils.dateOnly(picked);
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(_formatDate(selectedDate)),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final title = titleText.trim();
                    if (title.isEmpty) return;

                    Navigator.pop(
                      dialogContext,
                      PlannerTask(
                        id: task?.id ??
                            DateTime.now().microsecondsSinceEpoch.toString(),
                        title: title,
                        dueDate: selectedDate,
                        isCompleted: task?.isCompleted ?? false,
                      ),
                    );
                  },
                  child: Text(task == null ? 'Add task' : 'Save changes'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null || !mounted) return;

    setState(() {
      final existingIndex =
          _tasks.indexWhere((item) => item.id == result.id);
      if (existingIndex >= 0) {
        _tasks[existingIndex] = result;
      } else {
        _tasks.add(result);
      }
      _tasks.sort(_compareTasks);
    });

    await _saveTasks();
  }

  Future<void> _toggleTask(PlannerTask task, bool value) async {
    setState(() {
      final index = _tasks.indexWhere((item) => item.id == task.id);
      if (index >= 0) {
        _tasks[index] = task.copyWith(isCompleted: value);
        _tasks.sort(_compareTasks);
      }
    });
    await _saveTasks();
  }

  Future<void> _deleteTask(PlannerTask task) async {
    setState(() {
      _tasks.removeWhere((item) => item.id == task.id);
    });
    await _saveTasks();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task deleted')),
    );
  }

  String _formatDate(DateTime date) {
    final today = DateUtils.dateOnly(DateTime.now());
    final target = DateUtils.dateOnly(date);

    if (target == today) return 'Today';
    if (target == today.add(const Duration(days: 1))) return 'Tomorrow';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${target.day} ${months[target.month - 1]} ${target.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completedCount = _tasks.where((task) => task.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Planner',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTaskDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add task'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
              ? _buildEmptyState(theme)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              color: theme.colorScheme.primary,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${_tasks.length - completedCount} tasks remaining',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '$completedCount completed',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${_tasks.isEmpty ? 0 : ((completedCount / _tasks.length) * 100).round()}%',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Your tasks',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final task in _tasks)
                      Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.fromLTRB(
                            8, 5, 4, 5,
                          ),
                          leading: Checkbox(
                            value: task.isCompleted,
                            onChanged: (value) {
                              if (value != null) {
                                _toggleTask(task, value);
                              }
                            },
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: task.isCompleted
                                  ? theme.colorScheme.onSurfaceVariant
                                  : null,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 13,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 5),
                                Text(_formatDate(task.dueDate)),
                              ],
                            ),
                          ),
                          trailing: PopupMenuButton<String>(
                            tooltip: 'Task options',
                            onSelected: (value) {
                              if (value == 'edit') {
                                _showTaskDialog(task: task);
                              } else if (value == 'delete') {
                                _deleteTask(task);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: ListTile(
                                  dense: true,
                                  leading: Icon(Icons.edit_outlined),
                                  title: Text('Edit'),
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: ListTile(
                                  dense: true,
                                  leading: Icon(Icons.delete_outline),
                                  title: Text('Delete'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Icon(
                Icons.event_note_rounded,
                size: 38,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Your planner is clear.',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first task and give your day a little direction.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _showTaskDialog(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create first task'),
            ),
          ],
        ),
      ),
    );
  }
}
