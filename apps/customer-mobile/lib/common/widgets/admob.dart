import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

Widget nativeDashboardBannerWidget(
    {NativeAd? nativeAd,
    bool isAdLoaded = false,
    double? height,
    double width = double.infinity}) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 1.w),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(2.w),
      color: Colors.white,
      boxShadow: const [
        BoxShadow(
          color: Colors.black12,
          blurRadius: 4,
          spreadRadius: 2,
        ),
      ],
    ),
    width: double.infinity,
    height: 18.h,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(2.w),
      child: isAdLoaded && nativeAd != null
          ? SizedBox(
              height: height ?? 18.h,
              width: width,
              child: AdWidget(ad: nativeAd),
            )
          : const SizedBox.shrink(),
    ),
  );
}
