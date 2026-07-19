import 'package:checklist/src/theme/app_layout.dart';
import 'package:checklist/src/widgets/app_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('aligns a trailing glyph and centered title on a narrow page', (
    tester,
  ) async {
    _setLogicalSize(tester, const Size(407, 652));

    await tester.pumpWidget(const _TestApp(platform: TargetPlatform.macOS));

    final contentRect = tester.getRect(find.byKey(const ValueKey('content')));
    final actionIconRect = tester.getRect(find.byIcon(Icons.settings_outlined));
    final actionButtonRect = tester.getRect(
      find.byKey(const ValueKey('header-action')),
    );
    final titleCenter = tester.getCenter(find.byKey(const ValueKey('title')));

    expect(actionIconRect.right, closeTo(contentRect.right, 0.01));
    expect(actionButtonRect.size, const Size.square(AppLayout.headerHitTarget));
    expect(actionButtonRect.right, greaterThan(contentRect.right));
    expect(titleCenter.dx, closeTo(407 / 2, 0.01));
  });

  testWidgets('centers and caps content and controls on a wide page', (
    tester,
  ) async {
    _setLogicalSize(tester, const Size(900, 700));

    await tester.pumpWidget(const _TestApp(platform: TargetPlatform.macOS));

    final contentRect = tester.getRect(find.byKey(const ValueKey('content')));
    final actionIconRect = tester.getRect(find.byIcon(Icons.settings_outlined));

    expect(contentRect.width, AppLayout.maxContentWidth);
    expect(contentRect.center.dx, 450);
    expect(actionIconRect.right, closeTo(contentRect.right, 0.01));
  });

  testWidgets('aligns a back glyph with the leading content guide', (
    tester,
  ) async {
    _setLogicalSize(tester, const Size(900, 700));

    await tester.pumpWidget(const _TestApp(platform: TargetPlatform.macOS));
    await tester.tap(find.byKey(const ValueKey('open-page')));
    await tester.pumpAndSettle();

    final contentRect = tester.getRect(find.byKey(const ValueKey('content')));
    final backIconRect = tester.getRect(
      find.descendant(of: find.byType(BackButton), matching: find.byType(Icon)),
    );
    final backButtonRect = tester.getRect(find.byType(BackButton));

    expect(
      backIconRect.left,
      closeTo(contentRect.left - AppLayout.appleBackGlyphCompensation, 0.01),
    );
    expect(backButtonRect.width, AppLayout.headerHitTarget);
    expect(
      backButtonRect.height,
      greaterThanOrEqualTo(AppLayout.headerHitTarget),
    );
    expect(backButtonRect.left, lessThan(contentRect.left));
  });
}

void _setLogicalSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _TestApp extends StatelessWidget {
  const _TestApp({this.platform});

  final TargetPlatform? platform;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        platform: platform,
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(size: AppLayout.headerIconSize),
          actionsIconTheme: IconThemeData(size: AppLayout.headerIconSize),
        ),
      ),
      home: const _TestPage(showAction: true),
    );
  }
}

class _TestPage extends StatelessWidget {
  const _TestPage({this.showAction = false});

  final bool showAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AllCheckAppBar(
        title: const Text('AllCheck', key: ValueKey('title')),
        actions: showAction
            ? [
                IconButton(
                  key: const ValueKey('header-action'),
                  onPressed: () {},
                  icon: const Icon(Icons.settings_outlined),
                ),
              ]
            : null,
      ),
      body: AppContentFrame(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppLayout.gutter),
          child: Column(
            children: [
              const SizedBox(
                key: ValueKey('content'),
                width: double.infinity,
                height: AppLayout.headerHitTarget,
              ),
              if (showAction)
                FilledButton(
                  key: const ValueKey('open-page'),
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(builder: (_) => const _TestPage()),
                  ),
                  child: const Text('Open'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
