import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_config.dart';
import 'data/template_data.dart';
import 'screens/planner_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(LifeoraApp(preferences: preferences));
}

class LifeoraApp extends StatefulWidget {
  const LifeoraApp({super.key, required this.preferences});

  final SharedPreferences preferences;

  @override
  State<LifeoraApp> createState() => _LifeoraAppState();
}

class _LifeoraAppState extends State<LifeoraApp> {
  late bool isDark = widget.preferences.getBool('darkMode') ?? false;

  void toggleTheme() {
    setState(() => isDark = !isDark);
    widget.preferences.setBool('darkMode', isDark);
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF668C7A);
    return MaterialApp(
      title: 'LIFEORA',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
          surface: const Color(0xFFF7F8F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFE8ECE7)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F8F5),
          surfaceTintColor: Colors.transparent,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
          surface: const Color(0xFF151A18),
        ),
        scaffoldBackgroundColor: const Color(0xFF101412),
        cardTheme: CardThemeData(
          elevation: 0,
          color: const Color(0xFF1B231F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFF2B3931)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF101412),
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: HomeShell(
        isDark: isDark,
        onToggleTheme: toggleTheme,
        preferences: widget.preferences,
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
    required this.preferences,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;
  final SharedPreferences preferences;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onOpenTemplates: () => setState(() => selectedIndex = 2)),
      const PlannerScreen(),
      const TemplateStudioScreen(),
      const SimplePage(
        icon: Icons.menu_book_rounded,
        title: 'Journal',
        subtitle: 'A calm space for notes and reflections.',
      ),
      ProfileScreen(
        isDark: widget.isDark,
        onToggleTheme: widget.onToggleTheme,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: KeyedSubtree(
            key: ValueKey(selectedIndex),
            child: pages[selectedIndex],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_rounded),
            label: 'Planner',
          ),
          NavigationDestination(
            icon: Icon(Icons.dashboard_customize_rounded),
            label: 'Templates',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_stories_rounded),
            label: 'Journal',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenTemplates});

  final VoidCallback onOpenTemplates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.eco_rounded,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LIFEORA',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text('Plan. Focus. Grow.'),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Open profile and settings',
              onPressed: () {},
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text('A fresh start.', style: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
        )),
        const SizedBox(height: 6),
        Text(
          'Make space for what matters today.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.wb_sunny_outlined),
                    SizedBox(width: 8),
                    Text('TODAY', style: TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    )),
                  ],
                ),
                const SizedBox(height: 14),
                Text('Start with one meaningful step.',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    )),
                const SizedBox(height: 8),
                Text(
                  'Your daily overview will grow as you add tasks, habits and goals.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onOpenTemplates,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Explore templates'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text('Your workspace', style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
        )),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(child: OverviewTile(
              icon: Icons.check_circle_outline_rounded,
              title: 'Tasks',
              value: '0',
              note: 'No tasks yet',
            )),
            SizedBox(width: 12),
            Expanded(child: OverviewTile(
              icon: Icons.track_changes_rounded,
              title: 'Habits',
              value: '0',
              note: 'Build a routine',
            )),
          ],
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            Expanded(child: OverviewTile(
              icon: Icons.timer_outlined,
              title: 'Focus',
              value: '25 min',
              note: 'A session at a time',
            )),
            SizedBox(width: 12),
            Expanded(child: OverviewTile(
              icon: Icons.flag_outlined,
              title: 'Goals',
              value: '0',
              note: 'Think long-term',
            )),
          ],
        ),
      ],
    );
  }
}

class OverviewTile extends StatelessWidget {
  const OverviewTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.note,
  });

  final IconData icon;
  final String title;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: 15),
            Text(value, style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            )),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(note, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class TemplateStudioScreen extends StatelessWidget {
  const TemplateStudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = <String, List<LifeoraTemplate>>{};
    for (final template in lifeoraTemplates) {
      categories.putIfAbsent(template.category, () => []).add(template);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text('Template Studio', style: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
        )),
        const SizedBox(height: 6),
        Text(
          'Ready-made plans you can make your own.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.auto_awesome_rounded,
                    color: theme.colorScheme.primary, size: 28),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    '20 free templates',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const Chip(label: Text('All free')),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        for (final entry in categories.entries) ...[
          Text(entry.key, style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          )),
          const SizedBox(height: 10),
          for (final template in entry.value)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 7,
                ),
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    template.icon,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                title: Text(template.name, style: const TextStyle(
                  fontWeight: FontWeight.w700,
                )),
                subtitle: Text(template.description),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (context) => Padding(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(template.name,
                          style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 8),
                        Text(template.description),
                        const SizedBox(height: 12),
                        const Text(
                          'Template preview. Editing and saving plans will be added in a later stage.',
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Got it'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Profile & Settings',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
          )),
        const SizedBox(height: 18),
        Card(
          child: SwitchListTile(
            value: isDark,
            onChanged: (_) => onToggleTheme(),
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark theme'),
            subtitle: const Text('Switch between light and dark appearance.'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.offline_bolt_outlined),
            title: Text('Offline-first foundation'),
            subtitle: Text('Core interface and theme preference work locally.'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline_rounded),
            title: Text('LIFEORA 2.0'),
            subtitle: Text('Version 2.0.0 • Development build'),
          ),
        ),
      ],
    );
  }
}

class SimplePage extends StatelessWidget {
  const SimplePage({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            )),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            const Chip(label: Text('Coming in the next development stage')),
          ],
        ),
      ),
    );
  }
}
