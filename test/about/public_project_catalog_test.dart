import 'package:checklist/src/about/public_project_catalog.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'bundled catalog keeps every project and filters the current app by id',
    () async {
      final projects = await PublicProjectCatalog.load();
      final visibleProjects = projects
          .where((project) => project.id != currentProjectCatalogId)
          .toList();

      expect(projects, hasLength(10));
      expect(
        projects.where((project) => project.id == 'allcheck'),
        hasLength(1),
      );
      expect(visibleProjects, hasLength(9));
      expect(
        visibleProjects.map((project) => project.id),
        isNot(contains('allcheck')),
      );
    },
  );

  test(
    'uses catalog localizations, display-cased platforms, and web fallbacks',
    () {
      final project = PublicProject.fromJson({
        'id': 'example',
        'name': {'zh-Hans': '简体', 'zh-Hant': '繁體', 'en': 'English'},
        'tagline': {'zh-Hans': '简介', 'zh-Hant': '簡介', 'en': 'Tagline'},
        'platforms': ['web', 'macos', 'windows', 'linux', 'ios'],
        'link': 'itms-apps://itunes.apple.com/app/id123',
        'webLink': 'https://apps.apple.com/us/app/example/id123',
        'icon': {
          'light': 'example-light.png',
          'dark': 'example-dark.png',
          'alt': {'zh-Hans': '图标', 'zh-Hant': '圖示', 'en': 'Example icon'},
        },
      });

      expect(project.localizedName(const Locale('zh')), '简体');
      expect(
        project.localizedName(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        '繁體',
      );
      expect(project.localizedTagline(const Locale('fr')), 'Tagline');
      expect(project.platformLabels, [
        'Web',
        'macOS',
        'Windows',
        'Linux',
        'iOS',
      ]);
      expect(
        project.destinationFor(TargetPlatform.macOS),
        Uri.parse('https://apps.apple.com/us/app/example/id123'),
      );
      expect(
        project.destinationFor(TargetPlatform.iOS),
        Uri.parse('itms-apps://itunes.apple.com/app/id123'),
      );
      expect(
        project.icon.assetPathFor(Brightness.dark),
        'assets/project_catalog/icons/example-dark.png',
      );
    },
  );
}
