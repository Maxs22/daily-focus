import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Tells whether a watch or band receives this phone's notifications, by
/// looking for a wearable companion app with notification access. It needs no
/// permission, unlike asking Bluetooth for paired devices.
class WatchDetector {
  WatchDetector._();

  static const _channel = MethodChannel('daily_focus/wearable');

  static const _companions = {
    'com.samsung.android.app.watchmanager',
    'com.google.android.apps.wear.companion',
    'com.google.android.wearable.app',
    'com.garmin.android.apps.connectmobile',
    'com.fitbit.FitbitMobile',
    'com.huawei.health',
    'com.xiaomi.wearable',
    'com.xiaomi.hm.health',
    'com.huami.watch.hmwatchmanager',
    'com.zepp.life',
    'com.heytap.health',
    'com.mobvoi.companion.at',
    'com.polar.polarflow',
    'com.withings.wiscale2',
  };

  /// Samsung ships one "plugin" app per watch or band model.
  static bool isCompanion(String package) =>
      _companions.contains(package) ||
      (package.startsWith('com.samsung.') && package.endsWith('plugin'));

  static Future<bool> hasWatch() async {
    try {
      final listeners = await _channel.invokeListMethod<String>(
          'notificationListenerPackages');
      return listeners?.any(isCompanion) ?? false;
    } catch (error) {
      debugPrint('[WatchDetector] $error');
      return false;
    }
  }
}
