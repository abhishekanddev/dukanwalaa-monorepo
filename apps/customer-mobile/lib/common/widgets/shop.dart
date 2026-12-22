import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/model/vendor.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

Widget rowShop(Vendor vendor, onTap) {
  return Card(
    margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
    child: ListTile(
      onTap: () async {
        onTap(vendor);
      },
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(1.h)),
      title: boldDynamic(vendor.businessName,
          textColor: MyColor.black, textSize: 16.sp),
      subtitle: regularDynamic('${vendor.businessAddress} ${vendor.businessPinCode}',
          textColor: MyColor.black, textSize: 14.sp),
      trailing: Icon(
        Icons.arrow_forward_ios,
        color: MyColor.black,
        size: 3.h,
      ),
      // shape: Sh,
    ),
  );
}
