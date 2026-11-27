import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/core.dart';
import 'data/data.dart';

class App extends StatelessWidget {
  final GoRouter router;
  final String title;
  const App({super.key, required this.router, this.title = firmName});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
        valueListenable: themeMode,
        builder: (_, mode, __) => MaterialApp.router(
          title: title,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: mode,
          routerConfig: router,
        ),
      );
}