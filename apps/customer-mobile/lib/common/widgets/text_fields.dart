import 'dart:async';

import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// TextInputFormatter that handles various phone number formats
/// This formatter handles:
/// 1. Clean 10-digit numbers
/// 2. Numbers with country codes (with special handling for common country codes)
/// 3. Numbers with standard formatting (spaces, dashes, parentheses)
/// 4. Numbers that start with 0 (common in some countries)
/// 5. Any other format (taking the last 10 digits if more than 10)
class PhoneNumberFormatter extends TextInputFormatter {
  /// Static method to format a phone number string
  /// This can be used outside of the TextInputFormatter context
  static String formatPhoneNumber(String phoneNumber) {
    // If the number is already a clean 10-digit number, return it as is
    if (phoneNumber.length == 10 && RegExp(r'^\d{10}$').hasMatch(phoneNumber)) {
      return phoneNumber;
    }

    // Extract only digits from the phone number
    final digitsOnly = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

    // Special handling for phone numbers with country codes
    if (phoneNumber.startsWith('+') && digitsOnly.length > 10) {
      // Define common country codes to handle specifically
      final Map<String, int> countryCodes = {
        '+1': 1,    // US/Canada
        '+91': 2,   // India - the specific case from issue description
        '+44': 2,   // UK
        '+86': 2,   // China
        '+61': 2,   // Australia
        '+49': 2,   // Germany
        '+33': 2,   // France
        '+81': 2,   // Japan
        '+82': 2,   // South Korea
        '+55': 2,   // Brazil
        '+52': 2,   // Mexico
        '+34': 2,   // Spain
        '+39': 2,   // Italy
        '+7': 1,    // Russia
        '+65': 2,   // Singapore
        '+971': 3,  // UAE
        '+966': 3,  // Saudi Arabia
        '+27': 2,   // South Africa
      };

      // Find matching country code
      String? matchedPrefix;
      int codeDigits = 0;

      for (final prefix in countryCodes.keys) {
        if (phoneNumber.startsWith(prefix)) {
          matchedPrefix = prefix;
          codeDigits = countryCodes[prefix]!;
          break;
        }
      }

      if (matchedPrefix != null) {
        // If we have a known country code, extract the number without the code
        if (digitsOnly.length >= 10 + codeDigits) {
          // Take exactly 10 digits after the country code
          return digitsOnly.substring(codeDigits, codeDigits + 10);
        } else {
          // If there aren't enough digits after the code, take what's available
          return digitsOnly.substring(codeDigits);
        }
      }
    }

    // Handle numbers with standard formatting (spaces, dashes, parentheses)
    if (phoneNumber.contains(' ') || phoneNumber.contains('-') || 
        phoneNumber.contains('(') || phoneNumber.contains(')')) {
      return digitsOnly.length > 10 
          ? digitsOnly.substring(digitsOnly.length - 10) 
          : digitsOnly;
    }

    // Handle numbers that start with 0 (common in some countries)
    if (digitsOnly.startsWith('0') && digitsOnly.length == 11) {
      return digitsOnly.substring(1);
    }

    // For any other format, take the last 10 digits if there are more than 10
    return digitsOnly.length > 10 
        ? digitsOnly.substring(digitsOnly.length - 10) 
        : digitsOnly;
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final formattedNumber = formatPhoneNumber(newValue.text);

    return TextEditingValue(
      text: formattedNumber,
      selection: TextSelection.collapsed(offset: formattedNumber.length),
    );
  }
}

Widget phoneNumberTextField({
  required TextEditingController textController,
  double fontSize = 18.0,
  Color textColor = MyColor.black,
  bool enable = true,
  Function(String)? onSubmit,
  Function(String)? onChange,
  String? errorText,
  TextInputType keyboardType = TextInputType.phone,
  String prefix = '+91 ',
  Icon? prefixIcon = const Icon(Icons.phone),
  bool showError = true, // Option to show/hide error text
  EdgeInsetsGeometry padding =
      const EdgeInsets.symmetric(vertical: 8.0), // Customizable padding
  Color borderColor = MyColor.black, // Customizable border color
  double borderRadius = 10.0, // Customizable border radius
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextField(
        controller: textController,
        onChanged: onChange,
        onSubmitted: onSubmit,
        onTapOutside: (_) => hideKeyboard,
        // Hide keyboard on tap outside
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(
              color: borderColor,
              width: 1,
              style: BorderStyle.solid,
            ),
          ),
          prefixText: prefix,
          // Prefix for phone code (like +91)
          // labelText: Strings.mobile,
          // Accessing the static getter correctly
          prefixIcon: prefixIcon,
          // Customizable prefix icon
          errorText: showError && errorText != null && errorText.isNotEmpty
              ? errorText
              : null, // Display error text if any
        ),
        maxLength: 10,
        // Limit to 10 digits for mobile numbers
        maxLines: 1,
        keyboardType: keyboardType,
        autofillHints: const [AutofillHints.telephoneNumber],
        enabled: enable,
        // Enable or disable the field
        style: mediumTextStyle(fontSize: fontSize.sp, textColor: textColor),
        // Add the PhoneNumberFormatter to handle 13-digit numbers
        inputFormatters: [
          PhoneNumberFormatter(),
        ],
      ),
      if (showError && errorText != null && errorText.isNotEmpty)
        Padding(
          padding: padding,
          child: Text(
            errorText,
            style: TextStyle(
              color: Colors.red,
              fontSize: 14.0.sp,
            ),
          ),
        ),
    ],
  );
}

Widget otpTextField({
  TextEditingController? textController,
  double? fontSize,
  Color? textColor,
  bool? enable,
  Function(String)? onSubmit,
  Function(String)? onChange,
}) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 10.w), // Add horizontal spacing
    child: TextField(
      textAlign: TextAlign.center,
      onChanged: onChange,
      onSubmitted: onSubmit,
      onTapOutside: (e) => hideKeyboard(),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 2.h),
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), // Round the corners
          borderSide: const BorderSide(
            color: MyColor.black,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), // Rounded focus border
          borderSide: const BorderSide(
            color: MyColor.green3C, // Focused border color
            width: 2,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), // Rounded enabled border
          borderSide: BorderSide(
            color: MyColor.black.withOpacity(0.5), // Lighter border
            width: 1,
          ),
        ),
      ),
      maxLength: 4,
      maxLines: 1,
      keyboardType: TextInputType.number,
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.digitsOnly, // Allow only numbers
      ],
      enabled: enable ?? true,
      style: TextStyle(
        fontSize: fontSize ?? 20.sp,
        color: textColor ?? MyColor.black,
        fontWeight: FontWeight.w600,
      ),
      controller: textController,
    ),
  );
}

// Build individual OTP digit field
Widget buildOtpDigitField(
    TextEditingController controller,
    FocusNode currentFocusNode,
    FocusNode? nextFocusNode,
    FocusNode? previousFocusNode,
    BuildContext context,
    {void Function()? onSubmit}) {
  return SizedBox(
    width: 12.w,
    height: 12.w, // Adjust width for each digit
    child: TextField(
      controller: controller,
      focusNode: currentFocusNode,
      textAlign: TextAlign.center,
      maxLength: 1,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      // Only numbers
      decoration: InputDecoration(
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.green, width: 2),
        ),
      ),
      style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
      onSubmitted: (value) {
        if (value.isNotEmpty && nextFocusNode == null) {
          if (onSubmit != null) onSubmit();
        }
      },
      onChanged: (value) {
        if (value.isNotEmpty && nextFocusNode != null) {
          // Move focus to the next field when a digit is entered
          FocusScope.of(context).requestFocus(nextFocusNode);
        } else if (value.isEmpty && previousFocusNode != null) {
          FocusScope.of(context).requestFocus(previousFocusNode);
        }
        if (value.isNotEmpty && nextFocusNode == null) {
          if (onSubmit != null) onSubmit();
        }
      },
    ),
  );
}

Widget numberField(
    {textController,
    fontSize,
    textColor,
    enable,
    onSubmit,
    onChange,
    maxNumber}) {
  return TextField(
    textAlign: TextAlign.center,
    onChanged: onChange,
    onTapOutside: (e) => hideKeyboard(),
    onSubmitted: onSubmit,
    decoration: InputDecoration(
      isDense: true,
      contentPadding: EdgeInsets.symmetric(vertical: 1.h),
      counterText: '',
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: MyColor.black,
          width: 1,
          style: BorderStyle.solid,
        ),
      ),
    ),
    maxLength: maxNumber,
    maxLines: 1,
    keyboardType: TextInputType.number,
    inputFormatters: <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly
    ],
    // Only numbers can be entered
    enabled: enable ?? true,
    style: mediumTextStyle(
        fontSize: fontSize ?? 18.sp, textColor: textColor ?? MyColor.black),
    controller: textController,
  );
}

Widget searchTextField(
    {textController,
    fontSize,
    textColor,
    enable,
    onSubmit,
    onChange,
    margin,
    bool autofocus = true}) {
  return Container(
    height: 6.h,
    margin: margin ?? EdgeInsets.symmetric(horizontal: 5.w),
    decoration: BoxDecoration(
      color: MyColor.white,
      border: Border.all(color: MyColor.black.withOpacity(.1)),
      borderRadius: BorderRadius.circular(3.w),
    ),
    child: TextField(
      onChanged: onChange,
      onTapOutside: (e) => hideKeyboard(),
      onSubmitted: onSubmit,
      autofocus: autofocus,
      showCursor: true,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
        hintText: Strings.searchHint,
        // Accessing the static getter correctly
        hintStyle: regularTextStyle(
            fontSize: 15.sp, textColor: MyColor.black0C.withOpacity(.6)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(
            50.w,
          ),
          borderSide: BorderSide.none,
        ),
        prefixIcon: Icon(
          Icons.search,
          color: MyColor.black,
          size: 5.w,
        ),
      ),
      maxLines: 1,
      keyboardType: TextInputType.text,
      enabled: enable ?? true,
      style: regularTextStyle(
          fontSize: fontSize ?? 16.sp, textColor: textColor ?? MyColor.black),
      controller: textController,
    ),
  );
}

Widget searchTextFieldNew({
  required TextEditingController textController,
  String? searchHint,
  double? fontSize,
  Color? textColor,
  bool? enable,
  Function(String)? onSubmit,
  Function(String)? onChange,
  EdgeInsets? margin,
  Duration debounceDuration = const Duration(milliseconds: 300),
  bool autofocus = false,
  RxBool? isLoading,
}) {
  Timer? debounceTimer;

  void handleOnChange(String value) {
    // Cancel any existing debounce timer
    if (debounceTimer?.isActive ?? false) debounceTimer!.cancel();

    // Start a new debounce timer
    debounceTimer = Timer(debounceDuration, () {
      if (onChange != null) {
        onChange(value);
      }
    });
  }
  RxBool? isLoadingUpdate= isLoading;
  return Container(
    height: 6.h,
    margin: margin,
    decoration: BoxDecoration(
      color: MyColor.white,
      border: Border.all(color: MyColor.black.withOpacity(.1)),
      borderRadius: BorderRadius.circular(3.w),
    ),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            textCapitalization: TextCapitalization.words,
            onChanged: handleOnChange,
            onTapOutside: (e) => hideKeyboard(),
            onSubmitted: onSubmit,
            autofocus: autofocus,
            showCursor: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              hintText: searchHint ?? Strings.searchHint,
              hintStyle: regularTextStyle(
                fontSize: 15.sp,
                textColor: MyColor.black0C.withOpacity(.6),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(
                  50.w,
                ),
                borderSide: BorderSide.none,
              ),
              prefixIcon: Icon(
                Icons.search,
                color: MyColor.black,
                size: 5.w,
              ),
            ),
            maxLines: 1,
            keyboardType: TextInputType.text,
            enabled: enable ?? true,
            style: regularTextStyle(
              fontSize: fontSize ?? 16.sp,
              textColor: textColor ?? MyColor.black,
            ),
            controller: textController,
          ),
        ),
        Obx(() => Visibility(
            visible: isLoadingUpdate?.value == true,
            child: Container(
                margin: EdgeInsets.all(2.w),
                child: loadingScreen(height: 6.w, width: 6.w))))
      ],
    ),
  );
}

Widget textField({
  TextEditingController? textController,
  double? fontSize,
  Color? textColor,
  bool? enable,
  Function(String)? onSubmit,
  Function(String)? onChange,
  String? labelText,
  String? errorText, // NEW: Error message support
}) {
  return TextField(
    onChanged: onChange,
    onTapOutside: (e) => hideKeyboard(),
    onSubmitted: onSubmit,
    decoration: InputDecoration(
      labelText: labelText, // Fix label handling
      errorText: errorText, // Show error if not null
    ),
    maxLines: 1,
    keyboardType: TextInputType.name,
    enabled: enable ?? true,
    style: mediumTextStyle(
        fontSize: fontSize ?? 16.sp,
        textColor: textColor ?? MyColor.black
    ),
    controller: textController,
  );
}


Widget phoneNumberTextFieldWithoutBorder(
    {textController,
    fontSize,
    textColor,
    enable,
    onSubmit,
    onChange,
    labelText}) {
  return TextField(
    onChanged: onChange,
    onTapOutside: (e) => hideKeyboard(),
    onSubmitted: onSubmit,
    decoration: InputDecoration(
      label: regularDynamic(labelText, textSize: 14.sp),
    ),
    maxLength: 10,
    maxLines: 1,
    keyboardType: TextInputType.phone,
    enabled: enable ?? true,
    style: mediumTextStyle(
        fontSize: fontSize ?? 15.sp, textColor: textColor ?? MyColor.black),
    controller: textController,
  );
}

Widget pinCodeTextFieldWithoutBorder(
    {textController,
    fontSize,
    textColor,
    enable,
    onSubmit,
    onChange,
    labelText}) {
  return TextField(
    onChanged: onChange,
    onTapOutside: (e) => hideKeyboard(),
    onSubmitted: onSubmit,
    autofillHints: const ["241126", "241001", "241204"],
    decoration: InputDecoration(
      counter: const SizedBox(),
      label: regularDynamic(labelText, textSize: 14.sp),
    ),
    maxLength: 6,
    enableSuggestions: true,
    maxLines: 1,
    keyboardType: TextInputType.number,
    enabled: enable ?? true,
    style: mediumTextStyle(
        fontSize: fontSize ?? 15.sp, textColor: textColor ?? MyColor.black),
    controller: textController,
  );
}
