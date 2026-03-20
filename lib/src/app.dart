import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'about/app_metadata.dart';
import 'app_scope.dart';
import 'l10n.dart';
import '../l10n/app_localizations.dart';
import 'widgets/onboarding_overlay.dart';
import 'screens/library_screen.dart';
import 'state/app_state.dart';

class ChecklistApp extends StatelessWidget {
  ChecklistApp({
    super.key,
    required this.appState,
    this.home,
    this.appMetadataProvider = const PackageInfoAppMetadataProvider(),
    GlobalKey<NavigatorState>? navigatorKey,
  }) : navigatorKey = navigatorKey ?? GlobalKey<NavigatorState>();

  final AppState appState;
  final Widget? home;
  final AppMetadataProvider appMetadataProvider;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  Widget build(BuildContext context) {
    const canvasColor = Color(0xFFF3F1EA);
    const seedColor = Color(0xFF6C7A60);
    final baseTheme = ThemeData(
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
    return AppScope(
      notifier: appState,
      child: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            locale: appState.locale,
            builder: (context, child) {
              final readableTheme = _applyReadableSizing(Theme.of(context));

              return Theme(
                data: readableTheme,
                child: Stack(
                  children: [
                    child ?? const SizedBox.shrink(),
                    if (appState.isOnboardingActive)
                      BlockSemantics(
                        child: OnboardingOverlay(
                          state: appState,
                          navigatorKey: navigatorKey,
                        ),
                      ),
                  ],
                ),
              );
            },
            onGenerateTitle: (context) => context.l10n.appName,
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            theme: baseTheme,
            home:
                home ?? LibraryScreen(appMetadataProvider: appMetadataProvider),
          );
        },
      ),
    );
  }
}

ThemeData _applyReadableSizing(ThemeData theme) {
  return theme.copyWith(
    textTheme: _increaseTextTheme(theme.textTheme, 2),
    primaryTextTheme: _increaseTextTheme(theme.primaryTextTheme, 2),
    appBarTheme: theme.appBarTheme.copyWith(
      iconTheme: const IconThemeData(size: 26),
      actionsIconTheme: const IconThemeData(size: 26),
    ),
  );
}

TextTheme _increaseTextTheme(TextTheme textTheme, double delta) {
  TextStyle? bump(TextStyle? style) {
    if (style == null || style.fontSize == null) {
      return style;
    }

    return style.copyWith(fontSize: style.fontSize! + delta);
  }

  return textTheme.copyWith(
    displayLarge: bump(textTheme.displayLarge),
    displayMedium: bump(textTheme.displayMedium),
    displaySmall: bump(textTheme.displaySmall),
    headlineLarge: bump(textTheme.headlineLarge),
    headlineMedium: bump(textTheme.headlineMedium),
    headlineSmall: bump(textTheme.headlineSmall),
    titleLarge: bump(textTheme.titleLarge),
    titleMedium: bump(textTheme.titleMedium),
    titleSmall: bump(textTheme.titleSmall),
    bodyLarge: bump(textTheme.bodyLarge),
    bodyMedium: bump(textTheme.bodyMedium),
    bodySmall: bump(textTheme.bodySmall),
    labelLarge: bump(textTheme.labelLarge),
    labelMedium: bump(textTheme.labelMedium),
    labelSmall: bump(textTheme.labelSmall),
  );
}
