import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

class UpdateInfo {
  final String version;
  final String downloadUrl;

  const UpdateInfo({required this.version, required this.downloadUrl});
}

class UpdateService {
  static const releaseUrl =
      'https://github.com/Yochanan7/PersonalTimer/releases/latest';

  static Future<UpdateInfo?> checkForUpdate() async {
    final package = await PackageInfo.fromPlatform();

    final request = http.Request('GET', Uri.parse(releaseUrl))
      ..followRedirects = false;

    final response = await request.send().timeout(const Duration(seconds: 20));

    await response.stream.drain<void>();

    final location = response.headers['location'];

    if (response.statusCode != 302 || location == null) {
      throw Exception('Unable to check latest release.');
    }

    final uri = Uri.parse(releaseUrl).resolve(location);
    final tag = uri.pathSegments.last;

    if (!RegExp(r'^v[0-9]+\.[0-9]+\.[0-9]+$').hasMatch(tag)) {
      throw Exception('Invalid release version.');
    }

    final latest = tag.substring(1);

    if (!_isNewer(latest, package.version)) return null;

    return UpdateInfo(
      version: latest,
      downloadUrl:
          'https://github.com/Yochanan7/PersonalTimer/releases/download/$tag/app-release.apk',
    );
  }

  static bool _isNewer(String latest, String current) {
    final a = latest.split('.').map(int.parse).toList();
    final b = current.split('.').map(int.parse).toList();

    for (var i = 0; i < 3; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;

      if (x != y) return x > y;
    }

    return false;
  }

  static Future<void> downloadAndInstall(UpdateInfo update) async {
    final response = await http
        .get(Uri.parse(update.downloadUrl))
        .timeout(const Duration(minutes: 5));

    if (response.statusCode != 200) {
      throw Exception('APK download failed.');
    }

    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/personaltimer-update.apk');

    await file.writeAsBytes(response.bodyBytes, flush: true);

    final result = await OpenFilex.open(
      file.path,
      type: 'application/vnd.android.package-archive',
    );

    if (result.type != ResultType.done) {
      throw Exception('Installer failed: ${result.message}');
    }
  }
}
