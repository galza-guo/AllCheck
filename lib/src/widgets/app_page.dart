import 'package:flutter/material.dart';

import '../theme/app_layout.dart';

class AppContentFrame extends StatelessWidget {
  const AppContentFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.maxPageWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

class AllCheckAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AllCheckAppBar({
    super.key,
    this.title,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
  });

  final Widget? title;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final controlInset = AppLayout.headerControlInset(context);
    final canPop = automaticallyImplyLeading && Navigator.canPop(context);
    const headerButtonTheme = IconButtonThemeData(
      style: ButtonStyle(
        fixedSize: WidgetStatePropertyAll(
          Size.square(AppLayout.headerHitTarget),
        ),
        iconSize: WidgetStatePropertyAll(AppLayout.headerIconSize),
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
    final leadingControlInset = switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS =>
        (controlInset - AppLayout.appleBackGlyphCompensation).clamp(
          0.0,
          double.infinity,
        ),
      _ => controlInset,
    };

    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: true,
      leadingWidth: canPop
          ? leadingControlInset + AppLayout.headerHitTarget
          : null,
      leading: canPop
          ? Padding(
              padding: EdgeInsetsDirectional.only(start: leadingControlInset),
              child: const IconButtonTheme(
                data: headerButtonTheme,
                child: BackButton(),
              ),
            )
          : null,
      title: title,
      actionsPadding: EdgeInsetsDirectional.only(end: controlInset),
      actions: actions
          ?.map(
            (action) => IconButtonTheme(data: headerButtonTheme, child: action),
          )
          .toList(growable: false),
    );
  }
}

class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.maxContentWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

class AppSurfaceCard extends StatelessWidget {
  const AppSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppLayout.cardPadding),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppLayout.cardRadius),
        border: Border.all(
          color: Theme.of(
            context,
          ).colorScheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
