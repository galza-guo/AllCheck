import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const currentProjectCatalogId = 'allcheck';

class PublicProjectCatalog {
  const PublicProjectCatalog._();

  static const assetPath = 'assets/project_catalog/projects-ios.json';

  static Future<List<PublicProject>> load() async {
    final source = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(source);
    if (decoded is! List) {
      throw const FormatException('The public project catalog must be a list.');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(PublicProject.fromJson)
        .toList(growable: false);
  }
}

class PublicProject {
  const PublicProject({
    required this.id,
    required this.name,
    required this.tagline,
    required this.platforms,
    required this.link,
    required this.icon,
    this.webLink,
    this.appStoreId,
  });

  factory PublicProject.fromJson(Map<String, dynamic> json) {
    final link = json['link'];
    final icon = json['icon'];
    if (link is! String || icon is! Map<String, dynamic>) {
      throw const FormatException('A project catalog entry is incomplete.');
    }

    return PublicProject(
      id: json['id'] as String,
      name: _localizedStrings(json['name']),
      tagline: _localizedStrings(json['tagline']),
      platforms: (json['platforms'] as List<Object?>)
          .whereType<String>()
          .toList(growable: false),
      link: Uri.parse(link),
      webLink: json['webLink'] is String
          ? Uri.parse(json['webLink'] as String)
          : null,
      appStoreId: json['appStoreId'] as String?,
      icon: PublicProjectIcon.fromJson(icon),
    );
  }

  final String id;
  final Map<String, String> name;
  final Map<String, String> tagline;
  final List<String> platforms;
  final Uri link;
  final Uri? webLink;
  final String? appStoreId;
  final PublicProjectIcon icon;

  String localizedName(Locale locale) => _localizedValue(name, locale);

  String localizedTagline(Locale locale) => _localizedValue(tagline, locale);

  String localizedIconAlt(Locale locale) => _localizedValue(icon.alt, locale);

  List<String> get platformLabels => platforms
      .map(
        (platform) => switch (platform) {
          'ios' => 'iOS',
          'macos' => 'macOS',
          'windows' => 'Windows',
          'linux' => 'Linux',
          'web' => 'Web',
          _ => _titleCase(platform),
        },
      )
      .toList(growable: false);

  Uri destinationFor(TargetPlatform platform) {
    if (platform == TargetPlatform.iOS) {
      return link;
    }

    return webLink ?? link;
  }
}

class PublicProjectIcon {
  const PublicProjectIcon({required this.light, required this.alt, this.dark});

  factory PublicProjectIcon.fromJson(Map<String, dynamic> json) {
    return PublicProjectIcon(
      light: json['light'] as String,
      dark: json['dark'] as String?,
      alt: _localizedStrings(json['alt']),
    );
  }

  final String light;
  final String? dark;
  final Map<String, String> alt;

  String assetPathFor(Brightness brightness) {
    final filename = brightness == Brightness.dark ? dark ?? light : light;
    return 'assets/project_catalog/icons/$filename';
  }
}

Map<String, String> _localizedStrings(Object? value) {
  if (value is! Map<String, dynamic>) {
    throw const FormatException('A localized catalog value is missing.');
  }

  return value.map((key, value) => MapEntry(key, value as String));
}

String _localizedValue(Map<String, String> values, Locale locale) {
  final languageCode = locale.languageCode;
  final localeKey = switch (languageCode) {
    'zh'
        when locale.scriptCode == 'Hant' ||
            const {'TW', 'HK', 'MO'}.contains(locale.countryCode) =>
      'zh-Hant',
    'zh' => 'zh-Hans',
    'ko' => 'ko',
    'ja' => 'ja',
    _ => 'en',
  };

  return values[localeKey] ?? values['en'] ?? values.values.first;
}

String _titleCase(String value) {
  if (value.isEmpty) {
    return value;
  }

  return '${value[0].toUpperCase()}${value.substring(1)}';
}
