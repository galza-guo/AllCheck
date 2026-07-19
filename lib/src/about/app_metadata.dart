import 'package:package_info_plus/package_info_plus.dart';

class AppMetadata {
  const AppMetadata({required this.version, required this.buildNumber});

  final String version;
  final String buildNumber;

  String get versionLabel => '${_displayVersion(version)} ($buildNumber)';

  static String _displayVersion(String version) {
    final segments = version.split('.');
    if (segments.length == 3 && segments.last == '0') {
      return '${segments[0]}.${segments[1]}';
    }
    return version;
  }
}

abstract interface class AppMetadataProvider {
  Future<AppMetadata> load();
}

class PackageInfoAppMetadataProvider implements AppMetadataProvider {
  const PackageInfoAppMetadataProvider();

  @override
  Future<AppMetadata> load() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return AppMetadata(
      version: packageInfo.version,
      buildNumber: packageInfo.buildNumber,
    );
  }
}
