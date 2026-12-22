import 'package:dukannwalaa/common/constant/color.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

const String fontName = 'Baloo Da 2';

TextStyle lightTextStyle({fontSize, textColor, bool strikeThrough = false}) {
  return GoogleFonts.getFont(fontName,
      fontWeight: FontWeight.w300,
      fontSize: fontSize,
      color: textColor,
      textStyle: strikeThrough
          ? const TextStyle(decoration: TextDecoration.lineThrough)
          : null);
}

TextStyle regularTextStyle({fontSize, textColor, textDecoration}) {
  return GoogleFonts.getFont(fontName,
      fontWeight: FontWeight.w400,
      fontSize: fontSize,
      color: textColor,
      textStyle: TextStyle(decoration: textDecoration));
}

TextStyle mediumTextStyle({fontSize, textColor, decoration}) {
  return GoogleFonts.getFont(fontName,
      fontWeight: FontWeight.w500,
      fontSize: fontSize,
      color: textColor,
      decoration: decoration);
}

TextStyle semiBoldTextStyle({fontSize, textColor}) {
  return GoogleFonts.getFont(
    fontName,
    fontWeight: FontWeight.w600,
    fontSize: fontSize,
    color: textColor,
  );
}

TextStyle boldTextStyle({fontSize, textColor, textDecoration}) {
  return GoogleFonts.getFont(fontName,
      fontWeight: FontWeight.w700,
      fontSize: fontSize,
      color: textColor,
      textStyle: TextStyle(decoration: textDecoration));
}

TextStyle extraBoldTextStyle({fontSize, textColor, textDecoration}) {
  return GoogleFonts.getFont(fontName,
      fontWeight: FontWeight.w800,
      fontSize: fontSize,
      color: textColor,
      textStyle: TextStyle(decoration: textDecoration));
}

Widget regularDynamic(text,
    {textColor, maxLines, textSize, textDecoration, textAlign,textOverFlow}) {
  return Text(
    text.toString(),
    maxLines: maxLines,
    textAlign: textAlign,
    style: regularTextStyle(
        fontSize: textSize,
        textColor: textColor ?? MyColor.black,
        textDecoration: textDecoration),
    overflow: textOverFlow
  );
}

Widget lightDynamic(text,
    {textColor, maxLines, textSize, bool strikeThrough = false, textOverFlow}) {
  return Text(text.toString(),
      maxLines: maxLines,
      style: lightTextStyle(
          fontSize: textSize,
          textColor: textColor ?? MyColor.black,
          strikeThrough: strikeThrough),
      overflow: textOverFlow);
}

Widget regular16(text, {textColor, maxLines, textOverFlow}) {
  return Text(text.toString(),
      maxLines: maxLines,
      style: regularTextStyle(
          fontSize: 16.sp, textColor: textColor ?? MyColor.black),
      overflow: textOverFlow);
}

Widget mediumDynamic(text,
    {textColor, maxLines, textSize, decoration, textAlign, textOverFlow}) {
  return Text(text.toString(),
      textAlign: textAlign ?? TextAlign.center,
      maxLines: maxLines,
      style: mediumTextStyle(
          fontSize: textSize ?? 20.sp,
          textColor: textColor ?? MyColor.black,
          decoration: decoration),
      overflow: textOverFlow);
}

Widget semiBoldDynamic(text, {textColor, maxLines, textSize, textOverFlow,textAlign}) {
  return Text(text,
      maxLines: maxLines,
      textAlign :textAlign,
      style: semiBoldTextStyle(
          fontSize: textSize ?? 20.sp, textColor: textColor ?? MyColor.white),
      overflow: textOverFlow);
}

Widget boldDynamic(text,
    {textColor, maxLines, textSize, textDecoration, textAlign, textOverFlow}) {
  return Text(text.toString(),
      textAlign: textAlign ?? TextAlign.left,
      maxLines: maxLines,
      style: boldTextStyle(
          fontSize: textSize,
          textColor: textColor ?? MyColor.black,
          textDecoration: textDecoration),
      overflow: textOverFlow);
}

Widget extraBoldDynamic(text,
    {textColor, maxLines, textSize, textDecoration, textAlign, textOverFlow}) {
  return Text(text.toString(),
      maxLines: maxLines,
      style: extraBoldTextStyle(
          fontSize: textSize,
          textColor: textColor ?? MyColor.black,
          textDecoration: textDecoration),
      overflow: textOverFlow);
}
