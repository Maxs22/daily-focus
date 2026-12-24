import 'package:daily_focus/core/services/banner_placement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a banner is active only when mounted on the selected tab', () {
    final visibility = BannerVisibility();
    visibility.mount(BannerPlacement.pomodoro);
    visibility.mount(BannerPlacement.statisticsTop);
    expect(visibility.isActive(BannerPlacement.pomodoro), isTrue);
    expect(visibility.isActive(BannerPlacement.statisticsTop), isFalse);
    expect(visibility.isActive(BannerPlacement.statisticsBottom), isFalse);

    visibility.tab = 1;
    expect(visibility.isActive(BannerPlacement.pomodoro), isFalse);
    expect(visibility.isActive(BannerPlacement.statisticsTop), isTrue);
    expect(visibility.isActive(BannerPlacement.statisticsBottom), isFalse);

    visibility.mount(BannerPlacement.statisticsBottom);
    expect(visibility.isActive(BannerPlacement.statisticsBottom), isTrue);
    visibility.unmount(BannerPlacement.statisticsBottom);
    expect(visibility.isActive(BannerPlacement.statisticsBottom), isFalse);
  });

  test('intervals and settings never own a banner', () {
    final visibility = BannerVisibility();
    BannerPlacement.values.forEach(visibility.mount);
    for (final tab in [2, 3, null]) {
      visibility.tab = tab;
      expect(BannerPlacement.values.where(visibility.isActive), isEmpty);
    }
  });
}
