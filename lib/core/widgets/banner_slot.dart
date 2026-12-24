import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../services/ads_service.dart';
import '../services/banner_placement.dart';

/// Fixed reserved space for one banner, so loading never shifts content.
class BannerSlot extends StatefulWidget {
  const BannerSlot(this.placement, {super.key});

  final BannerPlacement placement;

  @override
  State<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<BannerSlot> {
  final AdsService? _ads =
      Get.isRegistered<AdsService>() ? Get.find<AdsService>() : null;

  @override
  void initState() {
    super.initState();
    _ads?.mountBanner(widget.placement);
  }

  @override
  void dispose() {
    _ads?.unmountBanner(widget.placement);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ads = _ads;
    if (ads == null) return const SizedBox.shrink();
    return Center(
      child: SizedBox(
        width: AdSize.banner.width.toDouble(),
        height: AdSize.banner.height.toDouble(),
        child: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth < AdSize.banner.width) {
            return const SizedBox.shrink();
          }
          return Obx(() {
            final banner = ads.bannerFor(widget.placement).value;
            return banner == null
                ? const SizedBox.shrink()
                : AdWidget(key: ObjectKey(banner), ad: banner);
          });
        }),
      ),
    );
  }
}
