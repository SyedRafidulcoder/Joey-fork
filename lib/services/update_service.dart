import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Offers a newer APK from the repo. Only active in builds made by apk.yml.
class UpdateService {
  static const _build = int.fromEnvironment('APK_BUILD');
  static const _base =
      'https://raw.githubusercontent.com/SyedRafidulcoder/Joey-fork/master/apk';

  static Future<void> check(BuildContext context) async {
    if (_build == 0 || defaultTargetPlatform != TargetPlatform.android) return;
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(Uri.parse('$_base/version.json'));
      final response = await request.close();
      if (response.statusCode != 200) return;
      final body = await response.transform(utf8.decoder).join();
      final latest = (jsonDecode(body) as Map<String, dynamic>)['build'] as int;
      if (latest <= _build || !context.mounted) return;

      final update = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Update available'),
          content: const Text(
            'Download the new version, then open the file to install it.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Download'),
            ),
          ],
        ),
      );
      if (update == true) {
        await launchUrl(
          Uri.parse('$_base/joey.apk?build=$latest'),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      debugPrint('Update check failed: $e');
    } finally {
      client.close();
    }
  }
}
