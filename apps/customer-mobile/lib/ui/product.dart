import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:shimmer/shimmer.dart';

import '../../common/constant/color.dart';
import '../../common/widgets/cart.dart';
import '../../common/widgets/full_screen_image.dart';
import '../../common/widgets/product.dart';
import '../../common/widgets/texts.dart';
import '../../controller/product.dart';
import '../../model/product.dart' as product;
import '../../services/cart.dart';
import '../../utility/cache_manager.dart';
import '../../utility/custom_image_widgets.dart';

class Product extends GetView<ProductController> {
  const Product({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProductController>(
      builder: (controller) {
        return Scaffold(
          backgroundColor: MyColor.colorPrimaryLight,
          body: SafeArea(
            child: Stack(
              children: [
                controller.isLoading.value
                    ? _productDetailShimmer()
                    : _productDetailContent(),
                cartCard(onResume: () {
                  CartService.updateCartCard();
                  controller.getProductCartDetail();
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Main Product Content
  Widget _productDetailContent() {
    final p = controller.product!;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _imageCarousel(p),
          SizedBox(height: 2.h),
          _productInfoCard(p),
          _highlightsCard(p),
          _attributesCard(p),
          _sellerInfoCard(p),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }

  /// Product Image Carousel
  Widget _imageCarousel(product.Product product) {
    return Stack(
      children: [
        CarouselSlider.builder(
          itemCount: product.images?.length ?? 0,
          itemBuilder: (context, index, _) {
            final imageUrl = product.images?[index] ?? '';
            return GestureDetector(
              onTap: () => Get.to(FullScreenImageView(imageUrl: imageUrl)),
              child: loadNetworkImage(url: imageUrl, boxFit: BoxFit.cover),
            );
          },
          options: CarouselOptions(height: 30.h, autoPlay: false),
        ),
        Positioned(
          left: 5.w,
          top: 5.w,
          child: InkWell(
            onTap: () => Get.back(),
            child: const Icon(Icons.arrow_back_ios, color: Colors.white),
          ),
        ),
      ],
    );
  }

  /// Product Info + Add To Cart
  Widget _productInfoCard(product.Product p) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 3.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.w)),
      color: MyColor.white,
      child: Padding(
        padding: EdgeInsets.all(3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              p.name ?? '',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 17.sp,
                color: MyColor.black, // Default color from semiBoldTextStyle
              ),
              maxLines: 2,
            ),
            SizedBox(height: 1.h),
            _addToCartSection(p),
          ],
        ),
      ),
    );
  }

  /// Add to Cart Section
  Widget _addToCartSection(product.Product p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            p.unit ?? '',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14.sp,
              color: MyColor.black, // Default color from mediumTextStyle
            ),
          ),
          Row(
            children: [
              Text(
                '₹${p.discountPrice}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16.sp,
                  color: MyColor.black,
                ),
              ),
              SizedBox(width: 2.w),
              Text(
                '${p.price}',
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 14.sp,
                  color: MyColor.black3D,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          )
        ]),
        p.stock == 0
            ? _outOfStockButton()
            : productAddRemoveCardBig(
                controller.isAddedInCart,
                (qty, action) =>
                    controller.upsertCartItem(qty, p, action: action),
                controller.cartQty),
      ],
    );
  }

  Widget _outOfStockButton() {
    return Container(
      width: 32.w,
      height: 5.h,
      decoration: BoxDecoration(
        color: MyColor.grey7D,
        borderRadius: BorderRadius.circular(3.w),
      ),
      child: Center(
        child: Text(
          'Out of stock',
          style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 15.sp,
            color: MyColor.black,
          ),
        ),
      ),
    );
  }

  /// Highlights Section
  Widget _highlightsCard(product.Product p) {
    return _infoCard(
      title: 'Highlights',
      children: [
        _infoRow('Description', p.description),
        _infoRow('Unit', p.unit),
      ],
    );
  }

  /// Product Attributes Section
  Widget _attributesCard(product.Product p) {
    if (p.attributes?.entries.isEmpty ?? true) return SizedBox();
    final attributes = p.attributes!;
    return _infoCard(
      title: 'Info',
      children: attributes.entries
          .where((e) => e.key != 'Shelf Life')
          .map((e) => _infoRow(e.key, e.value))
          .toList(),
    );
  }

  /// Seller Info Section
  Widget _sellerInfoCard(product.Product p) {
    final vendor = CacheManager().readVendor();
    return _infoCard(
      title: 'Seller',
      children: [
        _infoRow('Name', vendor?.businessName),
        _infoRow('Address',
            '${vendor?.businessAddress}, ${vendor?.businessPinCode}'),
        _infoRow('Mobile', '+91 ${vendor?.businessMobile}'),
        _infoRow('FSSAI', vendor?.fssai),
        _infoRow('GSTIN', vendor?.gstin),
      ],
    );
  }

  /// Reusable Info Card Container
  Widget _infoCard({required String title, required List<Widget> children}) {
    return Card(
      margin: EdgeInsets.all(2.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.w)),
      color: MyColor.blueEC,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 2.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16.sp,
                  color: MyColor.black, // Default color from boldTextStyle
                ),
              ),
            ),
            Divider(
              thickness: .1,
              height: 2.h,
              color: MyColor.black3D,
            ),
            ...children,
          ],
        ),
      ),
    );
  }

  /// Single Row in Info Card
  Widget _infoRow(String label, String? value) {
    if (value == null || value.isEmpty) return SizedBox();
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22.w,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14.sp,
                color: MyColor.black, // Default color from mediumTextStyle
              ),
            ),
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 14.sp,
                color: MyColor.black, // Default color from regularTextStyle
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Simple Loading Shimmer
  Widget _productDetailShimmer() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Image shimmer
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: 30.h,
              width: double.infinity,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 2.h),
          // Product info shimmer
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Column(
                children: [
                  Container(
                    height: 2.5.h,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                  SizedBox(height: 1.h),
                  Container(
                    height: 2.h,
                    width: 40.w,
                    color: Colors.white,
                  ),
                  SizedBox(height: 2.h),
                  Container(
                    height: 5.h,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 2.h),
          // Info card shimmer
          ...List.generate(3, (_) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              child: Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  height: 10.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                ),
              ),
            );
          }),
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}
