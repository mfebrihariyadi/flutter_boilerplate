import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AppPlatformHelper {
  AppPlatformHelper({Future<bool> Function(Uri)? launch})
    : _launch =
          launch ??
          ((uri) => launchUrl(uri, mode: LaunchMode.externalApplication));

  final Future<bool> Function(Uri) _launch;

  Future<({String version, String packageName, String appName})>
  readAppInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (info.version.trim().isEmpty || info.packageName.trim().isEmpty) {
      throw StateError('Missing installed application metadata');
    }
    return (
      version: info.version,
      packageName: info.packageName,
      appName: info.appName,
    );
  }

  Future<bool> openExternal(Uri uri) => _launch(uri);

  static bool isHttpUrl(Uri uri) =>
      const ['http', 'https'].contains(uri.scheme) &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty;
}
