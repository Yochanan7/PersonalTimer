import 'dart:convert';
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
  static const apiUrl =
      'https://api.github.com/repos/Yochanan7/PersonalTimer/releases/latest';

  static Future<UpdateInfo?> checkForUpdate() async {
    final package = await PackageInfo.fromPlatform();

    final response = await http
        .get(
          Uri.parse(apiUrl),
          headers: {'Accept': 'application/vnd.github+json'},
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('GitHub update check failed.');
    }

    final release = jsonDecode(response.body);
    final latest = (release['tag_name'] as String).replaceFirst('v', '');

    if (!_isNewer(latest, package.version)) return null;

    final assets = release['assets'] as List;
    final apk = assets.firstWhere(
      (asset) => asset['name'] == 'app-release.apk',
      orElse: () => throw Exception('APK not found.'),
    );

    return UpdateInfo(
      version: latest,
      downloadUrl: apk['browser_download_url'],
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
