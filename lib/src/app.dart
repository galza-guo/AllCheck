import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'about/app_metadata.dart';
import 'app_scope.dart';
import 'l10n.dart';
import '../l10n/app_localizations.dart';
import 'notifications/checklist_reminder_scheduler.dart';
import 'widgets/onboarding_overlay.dart';
import 'screens/library_screen.dart';
import 'screens/run_screen.dart';
import 'state/app_state.dart';
import 'theme/app_layout.dart';

class ChecklistApp extends StatelessWidget {
  ChecklistApp({
    super.key,
    required this.appState,
    this.home,
    this.appMetadataProvider = const PackageInfoAppMetadataProvider(),
    this.reminderTapController,
    GlobalKey<NavigatorState>? navigatorKey,
  }) : navigatorKey = navigatorKey ?? GlobalKey<NavigatorState>();

  final AppState appState;
  final Widget? home;
  final AppMetadataProvider appMetadataProvider;
  final ReminderTapController? reminderTapController;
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppLayout.cardRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppLayout.compactRadius),
          borderSide: BorderSide.none,
        ),
      ),
    );
    final app = AppScope(
      notifier: appState,
      child: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            locale: appState.locale,
            builder: (context, child) {
              final readableTheme = _applyReadableSizing(Theme.of(context));
              final mediaQuery = _applyMacOSWindowPadding(
                MediaQuery.of(context),
              );

              return MediaQuery(
                data: mediaQuery,
                child: Theme(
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
    final tapController = reminderTapController;
    final content = tapController == null
        ? app
        : _ReminderNavigationHandler(
            appState: appState,
            navigatorKey: navigatorKey,
            tapController: tapController,
            child: app,
          );
    return _CloudSyncLifecycle(appState: appState, child: content);
  }
}

MediaQueryData _applyMacOSWindowPadding(MediaQueryData mediaQuery) {
  if (defaultTargetPlatform != TargetPlatform.macOS) {
    return mediaQuery;
  }

  const titleBarControlsHeight = 28.0;
  return mediaQuery.copyWith(
    padding: mediaQuery.padding.copyWith(
      top: math.max(mediaQuery.padding.top, titleBarControlsHeight),
    ),
    viewPadding: mediaQuery.viewPadding.copyWith(
      top: math.max(mediaQuery.viewPadding.top, titleBarControlsHeight),
    ),
  );
}

class _CloudSyncLifecycle extends StatefulWidget {
  const _CloudSyncLifecycle({required this.appState, required this.child});

  final AppState appState;
  final Widget child;

  @override
  State<_CloudSyncLifecycle> createState() => _CloudSyncLifecycleState();
}

class _CloudSyncLifecycleState extends State<_CloudSyncLifecycle>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(widget.appState.syncNow()),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.appState.syncNow());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _ReminderNavigationHandler extends StatefulWidget {
  const _ReminderNavigationHandler({
    required this.appState,
    required this.navigatorKey,
    required this.tapController,
    required this.child,
  });

  final AppState appState;
  final GlobalKey<NavigatorState> navigatorKey;
  final ReminderTapController tapController;
  final Widget child;

  @override
  State<_ReminderNavigationHandler> createState() =>
      _ReminderNavigationHandlerState();
}

class _ReminderNavigationHandlerState
    extends State<_ReminderNavigationHandler> {
  String? _pendingChecklistId;
  bool _openScheduled = false;

  @override
  void initState() {
    super.initState();
    widget.tapController.addListener(_handleReminderTap);
    _handleReminderTap();
  }

  @override
  void didUpdateWidget(_ReminderNavigationHandler oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tapController == widget.tapController) {
      return;
    }
    oldWidget.tapController.removeListener(_handleReminderTap);
    widget.tapController.addListener(_handleReminderTap);
    _handleReminderTap();
  }

  @override
  void dispose() {
    widget.tapController.removeListener(_handleReminderTap);
    super.dispose();
  }

  void _handleReminderTap() {
    _pendingChecklistId =
        widget.tapController.takePendingChecklistId() ?? _pendingChecklistId;
    if (_pendingChecklistId == null || _openScheduled) {
      return;
    }
    _openScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _openPending());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _openPending() async {
    _openScheduled = false;
    if (!mounted || _pendingChecklistId == null) {
      return;
    }
    final navigator = widget.navigatorKey.currentState;
    if (navigator == null) {
      _handleReminderTap();
      return;
    }

    final checklistId = _pendingChecklistId!;
    _pendingChecklistId = null;
    if (widget.appState.isPracticing) {
      navigator.popUntil((route) => route.isFirst);
      await widget.appState.dismissPractice();
      if (!mounted) return;
    }
    if (!widget.appState.checklists.any(
      (checklist) => checklist.id == checklistId,
    )) {
      return;
    }
    await widget.appState.openForUse(checklistId);
    if (!mounted ||
        !navigator.mounted ||
        !widget.appState.checklists.any((c) => c.id == checklistId)) {
      return;
    }
    navigator.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RunScreen(
          checklistId: checklistId,
          hiddenResetMode: widget.appState.hiddenResetMode,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

ThemeData _applyReadableSizing(ThemeData theme) {
  return theme.copyWith(
    textTheme: _increaseTextTheme(theme.textTheme, 2),
    primaryTextTheme: _increaseTextTheme(theme.primaryTextTheme, 2),
    appBarTheme: theme.appBarTheme.copyWith(
      iconTheme: const IconThemeData(size: AppLayout.headerIconSize),
      actionsIconTheme: const IconThemeData(size: AppLayout.headerIconSize),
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
