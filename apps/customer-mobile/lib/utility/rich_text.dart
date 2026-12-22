import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class RichTextUtil {
  static RichText buildRichText(List<TextData> textList) {
    List<InlineSpan> children = [];
    for (int i = 0; i < textList.length; i++) {
      children.add(
        TextSpan(
          text: textList[i].text,
          style: textList[i].style ??
              regularTextStyle(fontSize: 16.sp, textColor: MyColor.black),
          recognizer: textList[i].onTap != null
              ? (TapGestureRecognizer()..onTap = textList[i].onTap)
              : null,
        ),
      );
      if (i < textList.length - 1) {
        children.add(
          WidgetSpan(
            child: SizedBox(width: 1.w), // Add a SizedBox for spacing
          ),
        );
      }
    }
    return RichText(
      text: TextSpan(
        children: children,
      ),
    );
  }
}

class TextData {
  final String text;
  final TextStyle? style;
  final VoidCallback? onTap;

  TextData({required this.text, this.style, this.onTap});
}
