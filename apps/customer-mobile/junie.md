# Dukanwalaa App Development Guidelines

This document outlines the coding standards and best practices for the Dukanwalaa customer app. Following these guidelines ensures consistency, maintainability, and a better user experience.

## Common Components Usage

### Text Components

Always use the text components from `lib/common/widgets/texts.dart` instead of directly using Flutter's `Text` widget:

✅ **DO**:
```dart
regularDynamic(
  'Your text here',
  textSize: 16.sp,
  textColor: MyColor.black,
)
```

❌ **DON'T**:
```dart
Text(
  'Your text here',
  style: TextStyle(
    fontSize: 16,
    color: Colors.black,
  ),
)
```

Available text components:
- `regularDynamic()` - For regular text (FontWeight.w400)
- `lightDynamic()` - For light text (FontWeight.w300)
- `mediumDynamic()` - For medium text (FontWeight.w500)
- `semiBoldDynamic()` - For semi-bold text (FontWeight.w600)
- `boldDynamic()` - For bold text (FontWeight.w700)
- `extraBoldDynamic()` - For extra bold text (FontWeight.w800)

### Colors

Always use colors from `lib/common/constant/color.dart` instead of hardcoding colors:

✅ **DO**:
```dart
color: MyColor.green3E
```

❌ **DON'T**:
```dart
color: Color(0xFF247E3E)
```

If a specific color is not available in the `MyColor` class, add it to the class following the naming convention:
```dart
static const blue42 = Color(0xFF4285F4);
```

### Buttons

Use button components from `lib/common/widgets/buttons.dart` instead of creating custom buttons:

✅ **DO**:
```dart
flatButton(
  'Continue',
  () => handleContinue(),
  bgColor: MyColor.green3E,
  textColor: MyColor.white,
  fontSize: 16.sp,
  borderRadius: 12,
)
```

❌ **DON'T**:
```dart
ElevatedButton(
  onPressed: () => handleContinue(),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.green,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  child: Text('Continue'),
)
```

### Text Fields

Use text field components from `lib/common/widgets/text_fields.dart`:

✅ **DO**:
```dart
phoneNumberTextField(
  textController: controller.mobileTextController,
  onChange: (value) => controller.validateMobile(value),
  borderRadius: 12,
)
```

## Responsive Design

### No Hardcoded Sizes

Always use responsive sizing with the `responsive_sizer` package:

✅ **DO**:
- Use `16.sp` for text sizes
- Use `2.w` for horizontal spacing/padding
- Use `2.h` for vertical spacing/padding
- Use `50.w` for width as percentage of screen width
- Use `30.h` for height as percentage of screen height

❌ **DON'T**:
- Don't use hardcoded values like `fontSize: 16`
- Don't use hardcoded padding like `padding: EdgeInsets.all(16)`

## String Management

### No Hardcoded Strings

For frequently used or important strings, use the string constants from `lib/utility/strings.dart` instead of hardcoding them:

✅ **DO**:
```dart
Text(Strings.welcome)
```

❌ **DON'T**:
```dart
Text('Welcome')
```

If a string is not available in the `Strings` class, consider adding it for reusability and easier localization.



## General Best Practices

1. Use GetX for state management and navigation
2. Keep UI components separated from business logic
3. Use reactive programming with `.obs` variables and `Obx()` widgets
4. Follow the MVC pattern (Model-View-Controller)
5. Implement proper error handling and loading states
6. Use proper commenting for complex logic
7. Optimize performance by minimizing rebuilds

By following these guidelines, we ensure a consistent, maintainable, and high-quality codebase for the Dukanwalaa customer app.