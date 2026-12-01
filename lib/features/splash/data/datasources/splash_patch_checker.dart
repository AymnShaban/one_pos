import 'package:flutter/foundation.dart';
import 'package:restart_app/restart_app.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

class SplashPatchChecker {
  SplashPatchChecker({ShorebirdUpdater? updater}) : _injected = updater;

  final ShorebirdUpdater? _injected;

  static const Duration checkTimeout = Duration(seconds: 6);
  static const Duration downloadTimeout = Duration(seconds: 30);

  Future<void> run({required VoidCallback onDownloading}) async {
    try {
      final updater = _injected ?? ShorebirdUpdater();
      if (!updater.isAvailable) return;

      final status = await updater.checkForUpdate().timeout(checkTimeout);
      _log('status = $status');
      if (status != UpdateStatus.outdated) return;

      onDownloading();
      await updater.update().timeout(downloadTimeout);
      _log('patch downloaded');

      if (defaultTargetPlatform == TargetPlatform.android) {
        await Restart.restartApp();
      }
    } catch (e) {
      _log('skipped: $e');
    }
  }

  void _log(String message) {
    if (kDebugMode) debugPrint('[SplashPatch] $message');
  }
}
