import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/journal_entry.dart';
import '../services/journal_store.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, required this.preferences});

  final SharedPreferences preferences;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  late List<JournalEntry> _entries;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _entries = JournalStore.load(widget.preferences);
  }

  List<JournalEntry> get _visibleEntries {
    final query = _query.trim().toLowerCase();
    final result = _entries.where((entry) {
      if (query.isEmpty) return true;
      return entry.title.toLowerCase().contains(query) ||
          entry.content.toLowerCase().contains(query) ||
          entry.mood.toLowerCase().contains(query);
    }).toList();
    result.sort((a, b) => b.entryDate.compareTo(a.entryDate));
    return result;
  }

  Future<void> _openEditor({JournalEntry? entry}) async {
    final result = await Navigator.push<JournalEntry>(
      context,
      MaterialPageRoute(
        builder: (_) => _JournalEditorScreen(existing: entry),
      ),
    );

    if (!mounted || result == null) return;

    final index = _entries.indexWhere((item) => item.id == result.id);
    setState(() {
      if (index == -1) {
        _entries.insert(0, result);
      } else {
        _entries[index] = result;
      }
      _entries.sort((a, b) => b.entryDate.compareTo(a.entryDate));
    });
    await JournalStore.save(widget.preferences, _entries);
  }

  Future<void> _deleteEntry(JournalEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete journal entry?'),
        content: const Text(
          'This entry will be removed from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _entries.removeWhere((item) => item.id == entry.id);
    });
    await JournalStore.save(widget.preferences, _entries);
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = _visibleEntries;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Journal',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'A quiet space for your thoughts.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => _openEditor(),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search entries',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () => setState(() => _query = ''),
                          icon: const Icon(Icons.close_rounded),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    'Your reflections',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_entries.length} ${_entries.length == 1 ? 'entry' : 'entries'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _entries.isEmpty
                              ? Icons.menu_book_outlined
                              : Icons.search_off_rounded,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _entries.isEmpty
                              ? 'Your journal starts here.'
                              : 'No matching entries',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _entries.isEmpty
                              ? 'Write a thought, record a moment or reflect on your day.'
                              : 'Try another word or clear your search.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (_entries.isEmpty) ...[
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => _openEditor(),
                            icon: const Icon(Icons.edit_note_rounded),
                            label: const Text('Write first entry'),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final entry = visible[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding:
                            const EdgeInsets.fromLTRB(16, 9, 6, 9),
                        title: Text(
                          entry.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.content.replaceAll('\n', ' '),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 5,
                                children: [
                                  _EntryTag(
                                    icon: Icons.calendar_today_outlined,
                                    label: _formatDate(entry.entryDate),
                                  ),
                                  _EntryTag(
                                    icon: Icons.mood_outlined,
                                    label: entry.mood,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        onTap: () => _openEditor(entry: entry),
                        trailing: PopupMenuButton<String>(
                          tooltip: 'Entry options',
                          onSelected: (value) {
                            if (value == 'edit') {
                              _openEditor(entry: entry);
                            } else if (value == 'delete') {
                              _deleteEntry(entry);
                            }
                          },
                          itemBuilder: (_) => const [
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
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _EntryTag extends StatelessWidget {
  const _EntryTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}

class _JournalEditorScreen extends StatefulWidget {
  const _JournalEditorScreen({this.existing});

  final JournalEntry? existing;

  @override
  State<_JournalEditorScreen> createState() => _JournalEditorScreenState();
}

class _JournalEditorScreenState extends State<_JournalEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late DateTime _entryDate;
  late String _mood;

  static const List<String> _moods = [
    'Calm',
    'Happy',
    'Grateful',
    'Focused',
    'Hopeful',
    'Tired',
    'Stressed',
  ];

  @override
  void initState() {
    super.initState();
    final entry = widget.existing;
    _titleController = TextEditingController(text: entry?.title ?? '');
    _contentController = TextEditingController(text: entry?.content ?? '');
    _entryDate = entry?.entryDate ?? DateUtils.dateOnly(DateTime.now());
    _mood = entry?.mood ?? 'Calm';
  }

  void _saveEntry() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a title and write something before saving.'),
        ),
      );
      return;
    }

    final now = DateTime.now();
    final old = widget.existing;
    final entry = JournalEntry(
      id: old?.id ?? now.microsecondsSinceEpoch.toString(),
      title: title,
      content: content,
      entryDate: _entryDate,
      mood: _mood,
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    Navigator.pop(context, entry);
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New entry' : 'Edit entry'),
        actions: [
          TextButton.icon(
            onPressed: _saveEntry,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(
            'DATE',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _entryDate,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                setState(() => _entryDate = DateUtils.dateOnly(picked));
              }
            },
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(_formatDate(_entryDate)),
          ),
          const SizedBox(height: 18),
          Text(
            'MOOD',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _mood,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
            items: _moods
                .map(
                  (mood) => DropdownMenuItem(
                    value: mood,
                    child: Text(mood),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _mood = value);
            },
          ),
          const SizedBox(height: 18),
          Text(
            'TITLE',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _titleController,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Give this entry a title',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'YOUR REFLECTION',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contentController,
            minLines: 12,
            maxLines: 20,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Write freely. This space is yours...',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _saveEntry,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Save entry'),
          ),
        ],
      ),
    );
  }
}
