import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Structural checks only: these tests do not read .env files or exercise
// release-mode dotenv overrides.
void main() {
  final config = File('lib/core/config/admob_config.dart').readAsStringSync();
  final constants = File('lib/core/constants/app_constants.dart').readAsStringSync();
  bool hasConstant(String source, String name, String value) => RegExp(
    "static const String $name = '$value';",
  ).hasMatch(source);

  test(
    'Android production fallback and deprecated constant use new banner ID',
    () {
      expect(
        hasConstant(config, '_prodBannerAndroid',
            'ca-app-pub-9060321586438242/1635859645') &&
            hasConstant(constants, 'bannerAdUnitIdAndroid',
                'ca-app-pub-9060321586438242/1635859645'),
        isTrue,
      );
    },
  );
  test('Pomodoro has its own banner unit with a production fallback', () {
    expect(
      hasConstant(config, '_prodBannerPomodoroAndroid',
          'ca-app-pub-9060321586438242/5913420504'),
      isTrue,
    );
  });
  test('Statistics has its own banner unit with a production fallback', () {
    expect(
      hasConstant(config, '_prodBannerStatisticsAndroid',
          'ca-app-pub-9060321586438242/3037488499'),
      isTrue,
    );
  });
  test(
    'iOS production banner IDs remain unchanged',
    () {
      expect(
        hasConstant(config, '_prodBannerIOS',
            'ca-app-pub-9060321586438242/1042122189') &&
            hasConstant(constants, 'bannerAdUnitIdIOS',
                'ca-app-pub-9060321586438242/1042122189'),
        isTrue,
      );
    },
  );
  test(
    'development sample IDs remain unchanged on both platforms',
    () {
      expect(
        hasConstant(config, '_devAppIdAndroid',
            'ca-app-pub-3940256099942544~3347511713') &&
            hasConstant(config, '_devAppIdIOS',
                'ca-app-pub-3940256099942544~1458002511') &&
            hasConstant(config, '_devBannerAndroid',
                'ca-app-pub-3940256099942544/6300978111') &&
            hasConstant(config, '_devBannerIOS',
                'ca-app-pub-3940256099942544/2934735716'),
        isTrue,
      );
    },
  );
  test(
    'release gating and Android environment fallback wiring remain unchanged',
    () {
      expect(
        config.contains('static bool get isDevelopment => !kReleaseMode;') &&
            config.contains('if (isDevelopment) return _devBannerAndroid;') &&
            config.contains("dotenv.get('ADMOB_BANNER_ANDROID', fallback: "
                'isDevelopment ? _devBannerAndroid : _prodBannerAndroid)') &&
            config.contains(
                'return isDevelopment ? _devBannerAndroid : _prodBannerAndroid;'),
        isTrue,
      );
    },
  );
}
