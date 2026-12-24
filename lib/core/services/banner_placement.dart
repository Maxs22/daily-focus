/// Screen positions that may own a banner, and the navigation tab of each.
enum BannerPlacement {
  pomodoro(0),
  statisticsTop(1),
  statisticsBottom(1);

  const BannerPlacement(this.tab);

  final int tab;
}

/// Pure rule: a banner is active only if it is on screen's tree and its tab is
/// the selected one. Offscreen tabs of the IndexedStack never request ads.
class BannerVisibility {
  /// Selected navigation tab, null when the main screen is gone.
  int? tab = 0;
  final Set<BannerPlacement> _mounted = {};

  void mount(BannerPlacement placement) => _mounted.add(placement);
  void unmount(BannerPlacement placement) => _mounted.remove(placement);

  bool isActive(BannerPlacement placement) =>
      _mounted.contains(placement) && placement.tab == tab;
}
