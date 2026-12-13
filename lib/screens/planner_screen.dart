import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/reminder_service.dart';

class PlannerTask {
  const PlannerTask({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.isCompleted,
    this.priority = 'Medium',
    this.reminderAt,
  });

  final String id;
  final String title;
  final DateTime dueDate;
  final bool isCompleted;
  final String priority;
  final DateTime? reminderAt;

  PlannerTask copyWith({bool? isCompleted}) => PlannerTask(
        id: id,
        title: title,
        dueDate: dueDate,
        isCompleted: isCompleted ?? this.isCompleted,
        priority: priority,
        reminderAt: reminderAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dueDate': dueDate.toIso8601String(),
        'isCompleted': isCompleted,
        'priority': priority,
        'reminderAt': reminderAt?.toIso8601String(),
      };

  factory PlannerTask.fromJson(Map<String, dynamic> json) => PlannerTask(
        id: json['id'] as String,
        title: json['title'] as String,
        dueDate: DateTime.parse(json['dueDate'] as String),
        isCompleted: json['isCompleted'] as bool? ?? false,
        priority: json['priority'] as String? ?? 'Medium',
        reminderAt: json['reminderAt'] == null
            ? null
            : DateTime.tryParse(json['reminderAt'] as String),
      );
}

enum _TaskFilter { all, today, upcoming, completed }

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});
  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  static const _storageKey = 'lifeora_planner_tasks_v1';
  final _reminders = ReminderService();
  List<PlannerTask> _tasks = [];
  bool _loading = true;
  String _query = '';
  _TaskFilter _filter = _TaskFilter.all;
  DateTime? _dateFilter;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        _tasks = (jsonDecode(raw) as List<dynamic>)
            .map((e) => PlannerTask.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      _tasks = [];
    }
    if (!mounted) return;
    setState(() {
      _tasks.sort(_sortTasks);
      _loading = false;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_tasks.map((task) => task.toJson()).toList()),
    );
  }

  int _sortTasks(PlannerTask a, PlannerTask b) {
    if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
    final byDate = DateUtils.dateOnly(a.dueDate)
        .compareTo(DateUtils.dateOnly(b.dueDate));
    if (byDate != 0) return byDate;
    int rank(String p) => p == 'High' ? 0 : (p == 'Low' ? 2 : 1);
    return rank(a.priority).compareTo(rank(b.priority));
  }

  List<PlannerTask> get _visibleTasks {
    final today = DateUtils.dateOnly(DateTime.now());
    final q = _query.trim().toLowerCase();
    return (_tasks.where((task) {
      final due = DateUtils.dateOnly(task.dueDate);
      if (_filter == _TaskFilter.today &&
          (task.isCompleted || due != today)) return false;
      if (_filter == _TaskFilter.upcoming &&
          (task.isCompleted || !due.isAfter(today))) return false;
      if (_filter == _TaskFilter.completed && !task.isCompleted) return false;
      if (_dateFilter != null &&
          due != DateUtils.dateOnly(_dateFilter!)) return false;
      if (q.isNotEmpty && !task.title.toLowerCase().contains(q)) return false;
      return true;
    }).toList()..sort(_sortTasks));
  }

  Future<void> _editTask({PlannerTask? task}) async {
    String title = task?.title ?? '';
    String priority = task?.priority ?? 'Medium';
    DateTime due = task?.dueDate ?? DateUtils.dateOnly(DateTime.now());
    DateTime? reminder = task?.reminderAt;

    final result = await showDialog<PlannerTask>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(task == null ? 'Add a task' : 'Edit task'),
          scrollable: true,
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  initialValue: title,
                  autofocus: true,
                  maxLength: 80,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (value) => title = value,
                  decoration: const InputDecoration(
                    labelText: 'Task title',
                    hintText: 'What do you need to do?',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text('Due: ${_formatDate(due)}'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      initialDate: due,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setDialogState(() => due = DateUtils.dateOnly(picked));
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: priority,
                  decoration: const InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'High', child: Text('High')),
                    DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'Low', child: Text('Low')),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => priority = value);
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(reminder == null
                      ? 'Set reminder'
                      : 'Reminder: ${_formatDateTime(reminder!)}'),
                  onPressed: () async {
                    final pickedDate = await showDatePicker(
                      context: dialogContext,
                      initialDate: reminder ?? due,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 1),
                      ),
                      lastDate: DateTime(2100),
                    );
                    if (pickedDate == null || !dialogContext.mounted) return;
                    final pickedTime = await showTimePicker(
                      context: dialogContext,
                      initialTime: reminder == null
                          ? TimeOfDay.now()
                          : TimeOfDay.fromDateTime(reminder!),
                    );
                    if (pickedTime == null) return;
                    setDialogState(() {
                      reminder = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );
                    });
                  },
                ),
                if (reminder != null)
                  TextButton(
                    onPressed: () => setDialogState(() => reminder = null),
                    child: const Text('Remove reminder'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (title.trim().isEmpty) return;
                if (reminder != null && !reminder!.isAfter(DateTime.now())) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Choose a reminder time in the future.'),
                    ),
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  PlannerTask(
                    id: task?.id ??
                        DateTime.now().microsecondsSinceEpoch.toString(),
                    title: title.trim(),
                    dueDate: due,
                    isCompleted: task?.isCompleted ?? false,
                    priority: priority,
                    reminderAt: reminder,
                  ),
                );
              },
              child: Text(task == null ? 'Add task' : 'Save changes'),
            ),
          ],
        ),
      ),
    );

    if (result == null || !mounted) return;
    setState(() {
      final index = _tasks.indexWhere((item) => item.id == result.id);
      if (index == -1) {
        _tasks.add(result);
      } else {
        _tasks[index] = result;
      }
      _tasks.sort(_sortTasks);
    });
    await _save();
    await _syncReminder(result);
  }

  Future<void> _syncReminder(PlannerTask task) async {
    if (task.isCompleted || task.reminderAt == null) {
      await _reminders.cancel(task.id);
      return;
    }
    final allowed = await _reminders.requestPermission();
    if (!allowed) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task saved. Enable notifications to receive reminders.'),
          ),
        );
      }
      return;
    }
    try {
      await _reminders.schedule(
        taskId: task.id,
        title: task.title,
        at: task.reminderAt!,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task reminder scheduled')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task saved, but reminder setup failed.')),
        );
      }
    }
  }

  Future<void> _toggle(PlannerTask task, bool value) async {
    setState(() {
      final i = _tasks.indexWhere((item) => item.id == task.id);
      if (i >= 0) _tasks[i] = task.copyWith(isCompleted: value);
      _tasks.sort(_sortTasks);
    });
    await _save();
    final updated = _tasks.firstWhere((item) => item.id == task.id);
    await _syncReminder(updated);
  }

  Future<void> _delete(PlannerTask task) async {
    setState(() => _tasks.removeWhere((item) => item.id == task.id));
    await _save();
    await _reminders.cancel(task.id);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task deleted')),
      );
    }
  }

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateFilter ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      setState(() => _dateFilter = DateUtils.dateOnly(date));
    }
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

  String _formatDateTime(DateTime date) {
    final h = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final m = date.minute.toString().padLeft(2, '0');
    return '${_formatDate(date)} • $h:$m ${date.hour >= 12 ? 'PM' : 'AM'}';
  }

  String _filterName(_TaskFilter filter) {
    switch (filter) {
      case _TaskFilter.all: return 'All';
      case _TaskFilter.today: return 'Today';
      case _TaskFilter.upcoming: return 'Upcoming';
      case _TaskFilter.completed: return 'Completed';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completed = _tasks.where((t) => t.isCompleted).length;
    final remaining = _tasks.length - completed;
    final progress = _tasks.isEmpty ? 0.0 : completed / _tasks.length;
    final visible = _visibleTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planner', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Choose date',
            onPressed: _chooseDate,
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editTask(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add task'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.check_circle_outline_rounded,
                              color: theme.colorScheme.primary, size: 27),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text('$remaining tasks remaining',
                                style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800)),
                          ),
                          Text('${(progress * 100).round()}%',
                              style: theme.textTheme.titleLarge?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w800)),
                        ]),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(value: progress, minHeight: 7),
                        ),
                        const SizedBox(height: 8),
                        Text('$completed of ${_tasks.length} completed',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search tasks',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () => setState(() => _query = ''),
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _TaskFilter.values.map((filter) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(_filterName(filter)),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                    )).toList(),
                  ),
                ),
                if (_dateFilter != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      avatar: const Icon(Icons.event_outlined, size: 18),
                      label: Text('Date: ${_formatDate(_dateFilter!)}'),
                      onDeleted: () => setState(() => _dateFilter = null),
                    ),
                  ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: Text(
                      _dateFilter == null ? 'Your tasks' : 'Tasks for ${_formatDate(_dateFilter!)}',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text('${visible.length}', style: theme.textTheme.bodyMedium),
                ]),
                const SizedBox(height: 10),
                if (visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
                    child: Column(children: [
                      Icon(_tasks.isEmpty ? Icons.event_note_rounded : Icons.search_off_rounded,
                          size: 42, color: theme.colorScheme.primary),
                      const SizedBox(height: 12),
                      Text(_tasks.isEmpty ? 'Your planner is clear.' : 'Nothing to show',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(
                        _tasks.isEmpty
                            ? 'Add your first task and give your day a little direction.'
                            : 'No tasks match this filter or search.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ]),
                  )
                else
                  for (final task in visible) _taskCard(theme, task),
              ],
            ),
    );
  }

  Widget _taskCard(ThemeData theme, PlannerTask task) {
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(8, 5, 4, 5),
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (value) { if (value != null) _toggle(task, value); },
        ),
        title: Text(task.title, style: TextStyle(
          fontWeight: FontWeight.w700,
          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          color: task.isCompleted ? muted : null,
        )),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(spacing: 10, runSpacing: 5, children: [
            _info(Icons.calendar_today_outlined, _formatDate(task.dueDate), muted),
            _info(Icons.flag_outlined, '${task.priority} priority', muted),
            if (task.reminderAt != null)
              _info(Icons.notifications_active_outlined,
                  _formatDateTime(task.reminderAt!), muted),
          ]),
        ),
        trailing: PopupMenuButton<String>(
          tooltip: 'Task options',
          onSelected: (value) {
            if (value == 'edit') _editTask(task: task);
            if (value == 'delete') _delete(task);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: ListTile(
              dense: true, leading: Icon(Icons.edit_outlined), title: Text('Edit'))),
            PopupMenuItem(value: 'delete', child: ListTile(
              dense: true, leading: Icon(Icons.delete_outline), title: Text('Delete'))),
          ],
        ),
      ),
    );
  }

  Widget _info(IconData icon, String label, Color color) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      );
}
