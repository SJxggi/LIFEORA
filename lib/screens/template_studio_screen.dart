import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/template_data.dart';
import '../models/saved_template_plan.dart';
import '../services/template_plan_store.dart';

class TemplateStudioScreen extends StatefulWidget {
  const TemplateStudioScreen({super.key, required this.preferences});
  final SharedPreferences preferences;

  @override
  State<TemplateStudioScreen> createState() => _TemplateStudioScreenState();
}

class _TemplateStudioScreenState extends State<TemplateStudioScreen> {
  late List<SavedTemplatePlan> plans;

  @override
  void initState() {
    super.initState();
    plans = TemplatePlanStore.load(widget.preferences);
  }

  Future<void> openEditor(
    LifeoraTemplate template, {
    SavedTemplatePlan? existing,
  }) async {
    final result = await Navigator.push<SavedTemplatePlan>(
      context,
      MaterialPageRoute(
        builder: (_) => _TemplateEditor(template: template, existing: existing),
      ),
    );
    if (result == null) return;

    final index = plans.indexWhere((item) => item.id == result.id);
    setState(() {
      if (index == -1) {
        plans.insert(0, result);
      } else {
        plans[index] = result;
      }
    });
    await TemplatePlanStore.save(widget.preferences, plans);
  }

  Future<void> deletePlan(SavedTemplatePlan plan) async {
    setState(() => plans.removeWhere((item) => item.id == plan.id));
    await TemplatePlanStore.save(widget.preferences, plans);
  }

  LifeoraTemplate findTemplate(SavedTemplatePlan plan) {
    return lifeoraTemplates.firstWhere(
      (item) => item.name == plan.templateName,
      orElse: () => lifeoraTemplates.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final groups = <String, List<LifeoraTemplate>>{};
    for (final item in lifeoraTemplates) {
      groups.putIfAbsent(item.category, () => []).add(item);
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Template Studio',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    )),
                const SizedBox(height: 6),
                Text('Start with a template, then make it yours.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    )),
                const SizedBox(height: 14),
                Card(
                  child: ListTile(
                    leading: Icon(Icons.auto_awesome_rounded,
                        color: theme.colorScheme.primary),
                    title: const Text('20 free editable templates',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    trailing: Chip(label: Text('${plans.length} saved')),
                  ),
                ),
                const TabBar(
                  tabs: [
                    Tab(text: 'Templates'),
                    Tab(text: 'My Plans'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    for (final group in groups.entries) ...[
                      Text(group.key,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          )),
                      const SizedBox(height: 8),
                      for (final item in group.value)
                        Card(
                          margin: const EdgeInsets.only(bottom: 9),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.primaryContainer,
                              child: Icon(item.icon,
                                  color: theme.colorScheme.onPrimaryContainer),
                            ),
                            title: Text(item.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            subtitle: Text(item.description),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => openEditor(item),
                          ),
                        ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
                plans.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.folder_open_outlined,
                                  size: 48, color: theme.colorScheme.primary),
                              const SizedBox(height: 12),
                              Text('No saved plans yet',
                                  style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 6),
                              const Text(
                                'Choose a template, customize it and save your first plan.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        itemCount: plans.length,
                        itemBuilder: (context, index) {
                          final plan = plans[index];
                          final template = findTemplate(plan);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 9),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: theme.colorScheme.primaryContainer,
                                child: Icon(template.icon,
                                    color: theme.colorScheme.onPrimaryContainer),
                              ),
                              title: Text(plan.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              subtitle: Text(plan.templateName),
                              onTap: () => openEditor(template, existing: plan),
                              trailing: IconButton(
                                tooltip: 'Delete plan',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => deletePlan(plan),
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateEditor extends StatefulWidget {
  const _TemplateEditor({required this.template, this.existing});
  final LifeoraTemplate template;
  final SavedTemplatePlan? existing;

  @override
  State<_TemplateEditor> createState() => _TemplateEditorState();
}

class _TemplateEditorState extends State<_TemplateEditor> {
  late final TextEditingController titleController;
  late final TextEditingController contentController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(
      text: widget.existing?.title ?? widget.template.name,
    );
    contentController = TextEditingController(
      text: widget.existing?.content ??
          'Purpose\nWhat do I want to achieve?\n\n'
              'Main priorities\n1. \n2. \n3. \n\n'
              'Action steps\n- \n- \n- \n\n'
              'Notes and reflection\n',
    );
  }

  void savePlan() {
    final title = titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a plan title.')),
      );
      return;
    }
    final now = DateTime.now().toIso8601String();
    final old = widget.existing;
    Navigator.pop(
      context,
      SavedTemplatePlan(
        id: old?.id ?? now,
        templateName: widget.template.name,
        title: title,
        content: contentController.text,
        createdAt: old?.createdAt ?? now,
        updatedAt: now,
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customize template'),
        actions: [
          TextButton.icon(
            onPressed: savePlan,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(widget.template.category.toUpperCase(),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              )),
          const SizedBox(height: 8),
          Text(widget.template.description),
          const SizedBox(height: 20),
          Text('Plan title',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              )),
          const SizedBox(height: 8),
          TextField(
            controller: titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Give your plan a name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          Text('Your plan',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              )),
          const SizedBox(height: 8),
          TextField(
            controller: contentController,
            minLines: 14,
            maxLines: 24,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Write your plan here...',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: savePlan,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Save my plan'),
          ),
        ],
      ),
    );
  }
}
