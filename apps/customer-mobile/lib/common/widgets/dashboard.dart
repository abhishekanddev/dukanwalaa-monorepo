import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/controller/dashboard.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

PreferredSize? vendorCard(DashboardController controller, {bottomBarHeight}) {
  // if (controller.vendors.isEmpty) return null;

  return PreferredSize(
    preferredSize: Size.fromHeight(bottomBarHeight),
    child: Container(
      height: bottomBarHeight,
      margin: EdgeInsets.symmetric(vertical: 1.w),
      child: Obx(() {
        List<Vendor> sortedVendors = _sortVendors(controller.vendors);
        return ListView.builder(
          controller: controller.vendorScrollController,
          scrollDirection: Axis.horizontal,
          itemCount: sortedVendors.length,
          itemBuilder: (context, index) {
            return InkWell(
              onTap: () => controller.changeVendor(sortedVendors[index]),
              child: FittedBox(
                child: Card(
                  color:
                      UserConstant.currentVendor.id == sortedVendors[index].id
                          ? MyColor.green5A
                          : MyColor.white,
                  child: Container(
                    margin: EdgeInsets.all(1.w),
                    padding: EdgeInsets.symmetric(horizontal: 2.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        loadNetworkImage(
                            url: sortedVendors[index].businessLogo ?? '',
                            height: 14.w,
                            width: 14.w),
                        Flexible(
                          child: mediumDynamic(
                              textOverFlow: TextOverflow.ellipsis,
                              maxLines: 2,
                              sortedVendors[index].businessName ?? '',
                              textColor: UserConstant.currentVendor.id ==
                                      sortedVendors[index].id
                                  ? MyColor.white
                                  : MyColor.black,
                              textSize: 16.sp),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    ),
  );
}

Widget noVendorAtThisLocation({editAddress}) {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      loadSvgAsset(
          fileName: 'ic_empty_location',
          width: deviceWidth() * .4,
          height: deviceHeight() * .4),
      SizedBox(height: 5.h),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: regularDynamic(Strings.sorryDukanwalaaNotAvailable,
            textSize: 15.sp, textAlign: TextAlign.center),
      ),
      SizedBox(height: 1.h),
      regularDynamic(Strings.weWillBeThereSoon, textSize: 15.sp),
      SizedBox(height: 2.h),
      customButton(
          onPressed: editAddress,
          textWidget: mediumDynamic('Change Address',
              textSize: 16.sp, textColor: MyColor.white),
          bgColor: MyColor.green16)
    ],
  );
}

Widget noAddressFound() {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: mediumDynamic(Strings.noAddressFoundTitle,
            textSize: 16.sp, textAlign: TextAlign.center),
      ),
      SizedBox(height: 1.h),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: regularDynamic(Strings.noAddressFound, textSize: 15.sp),
      ),
      loadSvgAsset(
          fileName: 'ic_empty_location',
          width: deviceWidth() * .5,
          height: deviceHeight() * .5),
      SizedBox(height: 5.h),
    ],
  );
}

Widget noProductFound() {
  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      loadSvgAsset(
          fileName: 'empty-box',
          width: deviceWidth() * .4,
          height: deviceHeight() * .4),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: mediumDynamic(Strings.oppNothingHere,
            textSize: 16.sp, textAlign: TextAlign.center),
      ),
      SizedBox(height: 1.h),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w),
        child: regularDynamic(Strings.noProductDes, textSize: 15.sp),
      ),
      // SizedBox(height: 5.h),
    ],
  );
}

List<Vendor> _sortVendors(List<Vendor> vendors) {
  List<Vendor> sortedVendors = [];
  Vendor? selectedVendor;

  for (Vendor vendor in vendors) {
    if (vendor.id == UserConstant.currentVendor.id) {
      selectedVendor = vendor;
    } else {
      sortedVendors.add(vendor);
    }
  }

  if (selectedVendor != null) {
    sortedVendors.insert(0, selectedVendor);
  }

  return sortedVendors;
}
