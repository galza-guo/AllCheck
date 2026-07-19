import 'package:checklist/l10n/app_localizations.dart';
import 'package:checklist/src/about/more_projects_screen.dart';
import 'package:checklist/src/about/public_project_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows catalog projects except AllCheck and opens their links', (
    tester,
  ) async {
    Uri? openedUri;
    final allCheck = _project(id: 'allcheck', name: 'AllCheck');
    final pocketThreeLines = _project(
      id: 'pocket-senryu',
      name: 'Pocket Three Lines',
      platforms: const ['web'],
      link: 'https://senryu.gallantguo.com/',
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: MoreProjectsScreen(
          catalogLoader: () async => [allCheck, pocketThreeLines],
          linkOpener: (uri) async {
            openedUri = uri;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('More by Me'), findsOneWidget);
    expect(find.text('Pocket Three Lines'), findsOneWidget);
    expect(find.text('Web'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('more-project-allcheck')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('more-project-pocket-senryu')),
    );

    expect(openedUri, Uri.parse('https://senryu.gallantguo.com/'));
  });
}

PublicProject _project({
  required String id,
  required String name,
  List<String> platforms = const ['ios'],
  String link = 'https://example.com',
}) {
  return PublicProject.fromJson({
    'id': id,
    'name': {'en': name},
    'tagline': {'en': 'A short description.'},
    'platforms': platforms,
    'link': link,
    'icon': {
      'light': 'senryu-mark.png',
      'alt': {'en': '$name icon'},
    },
  });
}
