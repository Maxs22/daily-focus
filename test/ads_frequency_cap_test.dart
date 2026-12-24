import 'package:daily_focus/core/config/admob_config.dart';
import 'package:daily_focus/core/services/interstitial_frequency_cap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a completed routine always shows, unless ads or consent are off', () {
    final cap = InterstitialFrequencyCap(clock: () => DateTime(2026));
    bool ask({bool ads = true, bool consent = true}) => cap.shouldShow(
          isFirstSession: true,
          adsEnabled: ads,
          consentReady: consent,
          requireRoutineCount: false,
        );
    cap.markShown();
    expect(ask(), isTrue);
    expect(ask(ads: false), isFalse);
    expect(ask(consent: false), isFalse);
  });

  late DateTime now;
  late InterstitialFrequencyCap cap;

  setUp(() {
    now = DateTime(2026, 1, 1, 12);
    cap = InterstitialFrequencyCap(clock: () => now);
  });

  bool ask({bool first = false, bool enabled = true, bool consent = true}) =>
      cap.shouldShow(
        isFirstSession: first,
        adsEnabled: enabled,
        consentReady: consent,
      );

  test('first routine of a session is not enough: needs 2 routines', () {
    cap.registerRoutine();
    expect(ask(), isFalse);
    cap.registerRoutine();
    expect(ask(), isTrue);
  });

  test('never in the first session', () {
    cap.registerRoutine();
    cap.registerRoutine();
    expect(ask(first: true), isFalse);
  });

  test('never when ads are disabled or consent is not ready', () {
    cap.registerRoutine();
    cap.registerRoutine();
    expect(ask(enabled: false), isFalse);
    expect(ask(consent: false), isFalse);
    expect(ask(), isTrue);
  });

  test('after showing, needs 2 more routines AND 3 minutes', () {
    cap.registerRoutine();
    cap.registerRoutine();
    expect(ask(), isTrue);
    cap.markShown();

    cap.registerRoutine();
    cap.registerRoutine();
    expect(ask(), isFalse, reason: '3 minutes have not passed');

    now = now.add(const Duration(minutes: 2, seconds: 59));
    expect(ask(), isFalse);
    now = now.add(const Duration(seconds: 1));
    expect(ask(), isTrue);
  });

  test('after showing, time alone is not enough without 2 routines', () {
    cap.registerRoutine();
    cap.registerRoutine();
    cap.markShown();
    now = now.add(const Duration(hours: 1));
    cap.registerRoutine();
    expect(ask(), isFalse);
  });

  test('a refused check does not consume the routine counter', () {
    cap.registerRoutine();
    cap.registerRoutine();
    expect(ask(consent: false), isFalse);
    expect(ask(), isTrue);
  });

  group('AdMobConfig unit id validation', () {
    test('rejects empty and malformed interstitial/rewarded ids', () {
      for (final bad in ['', 'x', 'ca-app-pub-123/456', 'ca-app-pub-9060321586438242~1420669787']) {
        expect(AdMobConfig.isValidInterstitialId(bad), isFalse, reason: bad);
        expect(AdMobConfig.isValidRewardedId(bad), isFalse, reason: bad);
      }
    });

    test('accepts well-formed ids', () {
      expect(AdMobConfig.isValidInterstitialId('ca-app-pub-3940256099942544/1033173712'), isTrue);
      expect(AdMobConfig.isValidRewardedId('ca-app-pub-3940256099942544/5224354917'), isTrue);
    });
  });
}
