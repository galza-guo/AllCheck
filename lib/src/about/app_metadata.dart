import 'package:package_info_plus/package_info_plus.dart';

class AppMetadata {
  const AppMetadata({
    required this.version,
    required this.buildNumber,
  });

  final String version;
  final String buildNumber;

  String get versionLabel => '$version ($buildNumber)';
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
