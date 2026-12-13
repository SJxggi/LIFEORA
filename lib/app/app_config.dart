import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Shared MaterialApp configuration for LIFEORA.
class LifeoraAppConfig extends StatelessWidget {
  const LifeoraAppConfig({
    super.key,
    required this.isDark,
    required this.home,
  });

  final bool isDark;
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LIFEORA',
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: LifeoraTheme.light,
      darkTheme: LifeoraTheme.dark,
      home: home,
    );
  }
}
