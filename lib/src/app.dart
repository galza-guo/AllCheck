import 'package:flutter/material.dart';

import 'app_scope.dart';
import 'screens/library_screen.dart';
import 'state/app_state.dart';

class ChecklistApp extends StatelessWidget {
  const ChecklistApp({
    super.key,
    required this.appState,
  });

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    const canvasColor = Color(0xFFF3F1EA);
    const seedColor = Color(0xFF6C7A60);

    return AppScope(
      notifier: appState,
      child: MaterialApp(
        title: 'CheckList',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: seedColor,
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: canvasColor,
          appBarTheme: const AppBarTheme(
            backgroundColor: canvasColor,
            surfaceTintColor: Colors.transparent,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            color: Colors.white,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        home: const LibraryScreen(),
      ),
    );
  }
}
