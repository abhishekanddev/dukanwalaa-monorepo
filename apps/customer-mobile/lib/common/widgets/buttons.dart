import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

Widget flatButton(text, onClick,
    {fontSize,
    textColor,
    bgColor,
    width,
    height,
    padding,
    borderRadius,
    borderColor,
    borderWidth}) {
  return SizedBox(
    width: width,
    height: height,
    child: ElevatedButton(
      onPressed: onClick,
      style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.all(0),
          backgroundColor: bgColor ?? MyColor.black,
          elevation: 1.0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 1.0)),
          side: BorderSide(
              color: borderColor ?? MyColor.transparent,
              width: borderWidth ?? 1),
          textStyle: mediumTextStyle(
              textColor: textColor ?? MyColor.black,
              fontSize: fontSize ?? 18.sp)),
      child: Container(
        margin: padding,
        child: Center(
          child: regularDynamic(
              textSize: fontSize, text, textColor: textColor ?? MyColor.white),
        ),
      ),
    ),
  );
}

Widget flatButtonMedium(text, onClick,
    {fontSize,
    textColor,
    bgColor,
    width,
    height,
    borderRadius,
    borderColor,
    borderWidth}) {
  return SizedBox(
    width: width,
    height: height,
    child: ElevatedButton(
      onPressed: onClick,
      style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.all(0),
          backgroundColor: bgColor ?? MyColor.black,
          elevation: 1.0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius ?? 1)),
          side: BorderSide(
              color: borderColor ?? MyColor.transparent,
              width: borderWidth ?? 1),
          textStyle: mediumTextStyle(
              textColor: textColor ?? MyColor.black,
              fontSize: fontSize ?? 18.sp)),
      child: Center(
        child: mediumDynamic(
            textSize: fontSize, text, textColor: textColor ?? MyColor.white),
      ),
    ),
  );
}

Widget flatButtonMedium2(text, onClick,
    {fontSize, textColor, bgColor, width, height}) {
  return Card(
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(1.w))),
    color: bgColor,
    child: Container(
      padding: EdgeInsets.all(3.w),
      width: width,
      height: height,
      child: Center(
        child: InkWell(
          onTap: onClick,
          child: mediumDynamic(text, textColor: textColor, textSize: fontSize),
        ),
      ),
    ),
  );
}

Widget backArrowButton({size, color}) {
  return InkWell(
    onTap: () => {Get.back()},
    child: Icon(
      size: size,
      Icons.arrow_back,
      color: color ?? MyColor.white,
    ),
  );
}

Widget customButton({
  required VoidCallback onPressed,
  required Widget textWidget,
  Color bgColor = Colors.blue,
  double? width,
  double? height,
  double? fontSize,
  double? borderRadius,
  EdgeInsetsGeometry? padding,
  Widget? leadingIcon,
  Widget? trailingIcon,
  bool isEnabled = true,
  Color? borderColor,
  double? borderWidth,
}) {
  return Padding(
    padding: padding ?? EdgeInsets.zero,
    child: SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: isEnabled ? bgColor : bgColor.withOpacity(0.5),
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 8.0),
            side: borderColor != null
                ? BorderSide(color: borderColor, width: borderWidth ?? 1.0)
                : BorderSide.none,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              leadingIcon,
              SizedBox(width: 1.w),
            ],
            textWidget,
            if (trailingIcon != null) ...[
              SizedBox(width: 1.w),
              trailingIcon,
            ],
          ],
        ),
      ),
    ),
  );
}
