import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/services/admob.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:responsive_sizer/responsive_sizer.dart';


class DashboardPageSlider extends StatefulWidget {
  final List<dynamic> items;

  const DashboardPageSlider({super.key, required this.items});

  @override
  State<DashboardPageSlider> createState() => _DashboardPageSliderState();
}

class _DashboardPageSliderState extends State<DashboardPageSlider> {
  NativeAd? _nativeAd;
  bool _isNativeAdLoaded = false;
  final PageController _pageController = PageController(viewportFraction: 0.85);
  late final List<Widget> _pageWidgets;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _initializePages();
    _loadNativeAd();
  }

  void _initializePages() {
    _pageWidgets = widget.items
        .map((item) => _buildItemWidget(item))
        .toList();
  }

  void _loadNativeAd() {
    AdmobService.nativeAdDashboardBanner(
      onAdLoaded: (ad) {
        setState(() {
          _nativeAd = ad as NativeAd;
          _isNativeAdLoaded = true;
        });
      },
      onAdFailedToLoad: (ad, error) {
        ad.dispose();
        kPrint('❌ Native Ad failed to load: ${error.message}');
      },
    );
  }

  Widget _buildAdWidget() {
    return Container(
      // height: 25.h,
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Card(
        color: MyColor.white,
        child: AdWidget(ad: _nativeAd!),
      ),
    );
  }

  Widget _buildItemWidget(dynamic item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: loadNetworkImage(url:  item.imageUrl,boxFit: BoxFit.cover),
      ),
    );
  }

  List<Widget> get _combinedPages {
    if (_isNativeAdLoaded && _nativeAd != null) {
      return [_buildAdWidget(), ..._pageWidgets];
    }
    return _pageWidgets;
  }

  @override
  Widget build(BuildContext context) {
    final pages = _combinedPages;

    if (pages.isEmpty) {
      return  SizedBox(
        height: 1.h,
        // child: const Center(child: Text('No items available')),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 25.h,
          child: PageView.builder(
            controller: _pageController,
            itemCount: pages.length,
            onPageChanged: (index) {
              if (index == pages.length - 1) {
                Future.delayed(const Duration(milliseconds: 30000), () {
                  _pageController.jumpToPage(0); // loop
                });
              }
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              final isCurrent = index == _currentPage;
              return AnimatedScale(
                scale: isCurrent ? 1.0 : 0.9,
                duration: const Duration(milliseconds: 200),
                child: pages[index],
              );
            },
            padEnds: true,
          ),
        ),

        const SizedBox(height: 10),

        _buildDotIndicator(pages.length),
      ],
    );
  }

  Widget _buildDotIndicator(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 12 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive ? Colors.black : Colors.grey.shade400,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    _pageController.dispose();
    super.dispose();
  }
}
