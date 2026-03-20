import 'package:url_launcher/url_launcher.dart';

typedef LinkOpener = Future<bool> Function(Uri uri);

final privacyPolicyUri = Uri.parse('https://gallantguo.com/allcheck/privacy/');
final supportUri = Uri.parse('https://gallantguo.com/allcheck/support/');

Future<bool> launchExternalLink(Uri uri) {
  return launchUrl(uri, mode: LaunchMode.platformDefault);
}
