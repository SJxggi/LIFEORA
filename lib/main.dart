import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_config.dart';
import 'screens/journal_screen.dart';
import 'screens/planner_screen.dart';
import 'screens/template_studio_screen.dart';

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
    return LifeoraAppConfig(
      isDark: isDark,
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

  void _openPage(int index) {
    setState(() => selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        onOpenPlanner: () => _openPage(1),
        onOpenTemplates: () => _openPage(2),
        onOpenJournal: () => _openPage(3),
      ),
      const PlannerScreen(),
      TemplateStudioScreen(preferences: widget.preferences),
      JournalScreen(preferences: widget.preferences),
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
        onDestinationSelected: _openPage,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Planner',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Templates',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Journal',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onOpenPlanner,
    required this.onOpenTemplates,
    required this.onOpenJournal,
  });

  final VoidCallback onOpenPlanner;
  final VoidCallback onOpenTemplates;
  final VoidCallback onOpenJournal;

  String _dateLabel() {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF35483F)
                    : const Color(0xFFE5EBE4),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.spa_rounded,
                color: isDark
                    ? const Color(0xFFC2D2C6)
                    : const Color(0xFF607C6D),
              ),
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'L I F E O R A',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'A little better, every day.',
                    style: TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Daily reflection',
              onPressed: onOpenJournal,
              icon: const Icon(Icons.edit_note_rounded),
            ),
          ],
        ),
        const SizedBox(height: 30),
        Text(
          'Find your\nquiet rhythm.',
          style: theme.textTheme.headlineMedium?.copyWith(fontSize: 32),
        ),
        const SizedBox(height: 8),
        Text(
          'A calm space to plan, focus and grow.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        _DailyFocusCard(dateLabel: _dateLabel()),
        const SizedBox(height: 25),
        Row(
          children: [
            Expanded(
              child: Text('Your space', style: theme.textTheme.titleLarge),
            ),
            Text(
              'Make it meaningful',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.calendar_month_rounded,
                title: 'Planner',
                subtitle: 'Organise your day',
                tint: const Color(0xFFE5EBE4),
                iconColor: const Color(0xFF607C6D),
                onTap: onOpenPlanner,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.grid_view_rounded,
                title: 'Templates',
                subtitle: 'Start with a plan',
                tint: const Color(0xFFF0E6DD),
                iconColor: const Color(0xFF9A7662),
                onTap: onOpenTemplates,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickActionCard(
                icon: Icons.menu_book_rounded,
                title: 'Journal',
                subtitle: 'Reflect and write',
                tint: const Color(0xFFF1E5E7),
                iconColor: const Color(0xFFAB777F),
                onTap: onOpenJournal,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: _QuietNoteCard(),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.fromLTRB(19, 18, 19, 18),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF202D37)
                : const Color(0xFFECE8DE),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.format_quote_rounded,
                size: 28,
                color: isDark
                    ? const Color(0xFFA7BDAE)
                    : const Color(0xFF718879),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Small steps, repeated daily, become meaningful change.',
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.45,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'A NOTE TO YOURSELF',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DailyFocusCard extends StatelessWidget {
  const _DailyFocusCard({required this.dateLabel});

  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 178,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF354A53), Color(0xFF24333D)]
              : const [Color(0xFF899F91), Color(0xFF647E73)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -22,
            top: -40,
            child: Container(
              width: 175,
              height: 175,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                  width: 1.2,
                ),
              ),
            ),
          ),
          Positioned(
            right: 18,
            top: 20,
            child: Container(
              width: 95,
              height: 95,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 35,
            bottom: 19,
            child: Icon(
              Icons.landscape_rounded,
              size: 100,
              color: Colors.white.withValues(alpha: 0.17),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.wb_twilight_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      dateLabel.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                const Text(
                  'One thing at a time.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Give today your calm attention.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color tint;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: isDark ? iconColor.withValues(alpha: 0.22) : tint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: isDark ? Colors.white : iconColor),
              ),
              const SizedBox(height: 13),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuietNoteCard extends StatelessWidget {
  const _QuietNoteCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF293B42)
            : const Color(0xFFE7E9E2),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.spa_outlined,
            color: isDark
                ? const Color(0xFFB7CDBD)
                : const Color(0xFF718879),
            size: 25,
          ),
          const SizedBox(height: 13),
          Text(
            'Breathe.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 3),
          Text(
            'You do not have to do everything at once.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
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
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Your space', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          'Make LIFEORA feel like yours.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        Card(
          child: SwitchListTile(
            value: isDark,
            onChanged: (_) => onToggleTheme(),
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark theme'),
            subtitle: const Text('A quiet, low-light appearance.'),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          child: ListTile(
            leading: Icon(Icons.offline_bolt_outlined),
            title: Text('Offline-first foundation'),
            subtitle: Text('Your core workspace works locally on this device.'),
          ),
        ),
        const SizedBox(height: 12),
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
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            const Chip(
              label: Text('Coming in the next development stage'),
            ),
          ],
        ),
      ),
    );
  }
}
