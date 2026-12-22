import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdmobService {
  static Future<NativeAd?> nativeAdDashboardBanner({
    required Function(Ad ad) onAdLoaded,
    required Function(Ad ad, LoadAdError error) onAdFailedToLoad,
  }) async {
    final adUnitId = UserConstant.currentVendor.adUnits?.nativeAd ?? '';

    if (adUnitId.isEmpty) {
      return null;
    }

    final nativeAd = NativeAd(
      factoryId: 'listTile',
      adUnitId: adUnitId,
      // nativeTemplateStyle: NativeTemplateStyle(
      //   templateType: TemplateType.medium,
      // ),
      listener: NativeAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
      request: const AdRequest(),
    );

    try {
      await nativeAd.load();
      return nativeAd;
    } catch (e) {
      nativeAd.dispose();
      return null;
    }
  }
}
