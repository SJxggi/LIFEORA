import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LifeoraStore.create();
  runApp(LifeoraApp(store: store));
}

class LifeoraStore extends ChangeNotifier {
  LifeoraStore(this.prefs)
      : habits = _decodeList(prefs.getString('habits')),
        tasks = _decodeList(prefs.getString('tasks')),
        journal = _decodeList(prefs.getString('journal')),
        darkMode = prefs.getBool('darkMode') ?? false;

  final SharedPreferences prefs;
  final List<Map<String, dynamic>> habits;
  final List<Map<String, dynamic>> tasks;
  final List<Map<String, dynamic>> journal;
  bool darkMode;

  static List<Map<String, dynamic>> _decodeList(String? raw) {
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<LifeoraStore> create() async =>
      LifeoraStore(await SharedPreferences.getInstance());

  Future<void> _save(String key, List<Map<String, dynamic>> value) async {
    await prefs.setString(key, jsonEncode(value));
    notifyListeners();
  }

  Future<void> addHabit(String name) async {
    habits.add({'name': name, 'done': false});
    await _save('habits', habits);
  }

  Future<void> toggleHabit(int index) async {
    habits[index]['done'] = !(habits[index]['done'] as bool);
    await _save('habits', habits);
  }

  Future<void> addTask(String title, String priority) async {
    tasks.add({'title': title, 'priority': priority, 'done': false});
    await _save('tasks', tasks);
  }

  Future<void> toggleTask(int index) async {
    tasks[index]['done'] = !(tasks[index]['done'] as bool);
    await _save('tasks', tasks);
  }

  Future<void> removeTask(int index) async {
    tasks.removeAt(index);
    await _save('tasks', tasks);
  }

  Future<void> addJournal(String text) async {
    journal.insert(0, {
      'text': text,
      'date': DateTime.now().toIso8601String(),
    });
    await _save('journal', journal);
  }

  Future<void> setDarkMode(bool value) async {
    darkMode = value;
    await prefs.setBool('darkMode', value);
    notifyListeners();
  }
}

class LifeoraApp extends StatelessWidget {
  const LifeoraApp({super.key, required this.store});
  final LifeoraStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'LIFEORA',
        themeMode: store.darkMode ? ThemeMode.dark : ThemeMode.light,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: MainShell(store: store),
      ),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    const sage = Color(0xFF66836F);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: sage,
        brightness: brightness,
        surface: dark ? const Color(0xFF171D19) : const Color(0xFFF7F6F1),
      ),
      scaffoldBackgroundColor:
          dark ? const Color(0xFF121713) : const Color(0xFFF7F6F1),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: dark ? const Color(0xFF202922) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.store});
  final LifeoraStore store;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(store: widget.store, openTab: (i) => setState(() => selected = i)),
      HabitsPage(store: widget.store),
      TasksPage(store: widget.store),
      FocusPage(),
      ProfilePage(store: widget.store),
    ];
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          child: KeyedSubtree(key: ValueKey(selected), child: pages[selected]),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (i) => setState(() => selected = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.spa_outlined), selectedIcon: Icon(Icons.spa_rounded), label: 'Habits'),
          NavigationDestination(icon: Icon(Icons.checklist_rounded), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer_rounded), label: 'Focus'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store, required this.openTab});
  final LifeoraStore store;
  final ValueChanged<int> openTab;

  @override
  Widget build(BuildContext context) {
    final done = store.habits.where((h) => h['done'] == true).length;
    final total = store.habits.length;
    final progress = total == 0 ? 0.0 : done / total;
    final date = DateTime.now();
    final greeting = date.hour < 12 ? 'Good morning' : date.hour < 17 ? 'Good afternoon' : 'Good evening';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('LIFEORA', style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2.2, fontWeight: FontWeight.w800, color: const Color(0xFF66836F))),
            const SizedBox(height: 8),
            Text('$greeting ✨', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text('Make today meaningful.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ])),
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFFE5EDE4),
            child: const Icon(Icons.spa_rounded, color: Color(0xFF52765D)),
          ),
        ]),
        const SizedBox(height: 24),
        _ProgressCard(progress: progress, done: done, total: total),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Your daily space', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          TextButton(onPressed: () => openTab(1), child: const Text('See habits')),
        ]),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.38,
          children: [
            _FeatureCard(title: 'Habits', subtitle: 'Build consistency', icon: Icons.spa_rounded, color: const Color(0xFFE5EDE4), onTap: () => openTab(1)),
            _FeatureCard(title: 'Tasks', subtitle: 'Stay organised', icon: Icons.checklist_rounded, color: const Color(0xFFE5E7F3), onTap: () => openTab(2)),
            _FeatureCard(title: 'Focus', subtitle: 'Find your flow', icon: Icons.timer_rounded, color: const Color(0xFFF1E3E8), onTap: () => openTab(3)),
            _FeatureCard(title: 'Journal', subtitle: 'Reflect and grow', icon: Icons.menu_book_rounded, color: const Color(0xFFE1ECEC), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => JournalPage(store: store)))),
          ],
        ),
        const SizedBox(height: 20),
        Card(child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            const Icon(Icons.wb_sunny_outlined, color: Color(0xFFC49356), size: 28),
            const SizedBox(width: 12),
            Expanded(child: Text("You don't have to do everything. Just begin.", style: Theme.of(context).textTheme.bodyMedium)),
          ]),
        )),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress, required this.done, required this.total});
  final double progress;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(colors: [Color(0xFFE5EDE4), Color(0xFFD9E7DC)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text("TODAY'S PROGRESS", style: TextStyle(color: Color(0xFF58705E), letterSpacing: 1.2, fontWeight: FontWeight.w700, fontSize: 11)),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${(progress * 100).round()}%', style: const TextStyle(color: Color(0xFF294438), fontSize: 38, fontWeight: FontWeight.w800)),
          const SizedBox(width: 8),
          const Padding(padding: EdgeInsets.only(bottom: 8), child: Text('completed', style: TextStyle(color: Color(0xFF60796A)))),
          const Spacer(),
          const Icon(Icons.eco_rounded, color: Color(0xFF66836F), size: 36),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(value: progress, minHeight: 9, backgroundColor: Colors.white.withOpacity(.65), color: const Color(0xFF66836F)),
        ),
        const SizedBox(height: 9),
        Text('$done of $total habits completed', style: const TextStyle(color: Color(0xFF60796A), fontSize: 12)),
      ]),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.title, required this.subtitle, required this.icon, required this.color, required this.onTap});
  final String title, subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(24),
    child: InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Icon(icon, color: const Color(0xFF536E5C), size: 27),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Color(0xFF34483A), fontWeight: FontWeight.w700, fontSize: 17)),
            Text(subtitle, style: const TextStyle(color: Color(0xFF687C6D), fontSize: 11)),
          ]),
        ]),
      ),
    ),
  );
}

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key, required this.store});
  final LifeoraStore store;

  Future<void> _add(BuildContext context) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New habit'),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'e.g. Read for 20 minutes')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Add')),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) await store.addHabit(name);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
      _PageHeader(title: 'Your habits', subtitle: 'Small actions, steady growth.', action: IconButton.filledTonal(onPressed: () => _add(context), icon: const Icon(Icons.add))),
      const SizedBox(height: 18),
      if (store.habits.isEmpty) const _EmptyState(icon: Icons.spa_outlined, title: 'Start with one small habit', subtitle: 'Add a habit you want to build.'),
      ...List.generate(store.habits.length, (i) {
        final habit = store.habits[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(child: CheckboxListTile(
            value: habit['done'] as bool,
            onChanged: (_) => store.toggleHabit(i),
            title: Text(habit['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Today'),
            secondary: const CircleAvatar(backgroundColor: Color(0xFFE5EDE4), child: Icon(Icons.eco_outlined, color: Color(0xFF66836F))),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          )),
        );
      }),
    ]),
  );
}

class TasksPage extends StatelessWidget {
  const TasksPage({super.key, required this.store});
  final LifeoraStore store;

  Future<void> _add(BuildContext context) async {
    final controller = TextEditingController();
    String priority = 'Normal';
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setLocal) => AlertDialog(
        title: const Text('New task'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'What needs doing?')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: priority,
            decoration: const InputDecoration(labelText: 'Priority'),
            items: ['Low', 'Normal', 'High'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
            onChanged: (v) => setLocal(() => priority = v ?? 'Normal'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, {'title': controller.text.trim(), 'priority': priority}), child: const Text('Add')),
        ],
      )),
    );
    if (result != null && (result['title'] ?? '').isNotEmpty) {
      await store.addTask(result['title']!, result['priority']!);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
      _PageHeader(title: 'Your tasks', subtitle: 'One thing at a time.', action: IconButton.filledTonal(onPressed: () => _add(context), icon: const Icon(Icons.add))),
      const SizedBox(height: 18),
      if (store.tasks.isEmpty) const _EmptyState(icon: Icons.checklist_rounded, title: 'A clear space to begin', subtitle: 'Add your first task.'),
      ...List.generate(store.tasks.length, (i) {
        final task = store.tasks[i];
        final done = task['done'] as bool;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Dismissible(
            key: ValueKey('${task['title']}-$i'),
            onDismissed: (_) => store.removeTask(i),
            background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(22)), child: const Icon(Icons.delete_outline)),
            child: Card(child: CheckboxListTile(
              value: done,
              onChanged: (_) => store.toggleTask(i),
              title: Text(task['title'] as String, style: TextStyle(fontWeight: FontWeight.w600, decoration: done ? TextDecoration.lineThrough : null)),
              subtitle: Text('${task['priority']} priority'),
              secondary: const Icon(Icons.circle_outlined, color: Color(0xFF66836F)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            )),
          ),
        );
      }),
    ]),
  );
}

class FocusPage extends StatefulWidget {
  const FocusPage({super.key});
  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> {
  static const int focusLength = 25 * 60;
  int seconds = focusLength;
  Timer? timer;
  bool running = false;

  void toggle() {
    if (running) {
      timer?.cancel();
      setState(() => running = false);
    } else {
      setState(() => running = true);
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (seconds <= 1) {
          t.cancel();
          setState(() { seconds = 0; running = false; });
        } else {
          setState(() => seconds--);
        }
      });
    }
  }

  void reset() {
    timer?.cancel();
    setState(() { seconds = focusLength; running = false; });
  }

  @override
  void dispose() { timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    final progress = 1 - seconds / focusLength;
    return Center(child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('FOCUS TIME', style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2, color: const Color(0xFF66836F), fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text('Give one thing your attention.', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 38),
        SizedBox(width: 245, height: 245, child: Stack(alignment: Alignment.center, children: [
          SizedBox.expand(child: CircularProgressIndicator(value: progress, strokeWidth: 10, backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest, color: const Color(0xFF66836F), strokeCap: StrokeCap.round)),
          Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('$minutes:$secs', style: Theme.of(context).textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w700, fontFeatures: const [])),
            const Text('25 minute session'),
          ]),
        ])),
        const SizedBox(height: 34),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          FilledButton.icon(onPressed: toggle, icon: Icon(running ? Icons.pause_rounded : Icons.play_arrow_rounded), label: Text(running ? 'Pause' : 'Start focus')),
          const SizedBox(width: 12),
          OutlinedButton.icon(onPressed: reset, icon: const Icon(Icons.refresh), label: const Text('Reset')),
        ]),
        if (seconds == 0) const Padding(padding: EdgeInsets.only(top: 20), child: Text('Session complete. Take a short break! 🌿')),
      ]),
    ));
  }
}

class JournalPage extends StatelessWidget {
  const JournalPage({super.key, required this.store});
  final LifeoraStore store;

  Future<void> _add(BuildContext context) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Today's reflection"),
        content: TextField(controller: controller, autofocus: true, maxLines: 5, decoration: const InputDecoration(hintText: 'What is on your mind?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Save entry')),
        ],
      ),
    );
    if (value != null && value.isNotEmpty) await store.addJournal(value);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Journal')),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _add(context), icon: const Icon(Icons.add), label: const Text('New entry')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('A quiet place for your thoughts.'),
        const SizedBox(height: 16),
        if (store.journal.isEmpty) const _EmptyState(icon: Icons.menu_book_outlined, title: 'Your story starts here', subtitle: 'Save a thought or a small win.'),
        ...store.journal.map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(DateTime.tryParse(entry['date'] as String)?.toLocal().toString().split('.').first ?? 'Earlier', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            Text(entry['text'] as String),
          ]))),
        )),
      ]),
    ),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.store});
  final LifeoraStore store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) => ListView(padding: const EdgeInsets.all(20), children: [
      const _PageHeader(title: 'Your space', subtitle: 'Make LIFEORA feel like yours.'),
      const SizedBox(height: 20),
      Card(child: SwitchListTile(
        secondary: const CircleAvatar(backgroundColor: Color(0xFFE5EDE4), child: Icon(Icons.dark_mode_outlined, color: Color(0xFF52765D))),
        title: const Text('Dark mode'),
        subtitle: const Text('A softer look for evenings'),
        value: store.darkMode,
        onChanged: store.setDarkMode,
      )),
      const SizedBox(height: 12),
      Card(child: const ListTile(leading: Icon(Icons.phone_android), title: Text('LIFEORA'), subtitle: Text('Version 0.1.0 · Offline-first'))),
      const SizedBox(height: 12),
      const Text('Your data is stored on this device. This starter version does not sync to the cloud.'),
    ]),
  );
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title, required this.subtitle, this.action});
  final String title, subtitle;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(subtitle, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ])),
    if (action != null) action!,
  ]);
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 18),
    child: Column(children: [
      Icon(icon, size: 42, color: const Color(0xFF66836F)),
      const SizedBox(height: 12),
      Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 5),
      Text(subtitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ]),
  );
}
