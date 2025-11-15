import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:taletime/core/presentation/theme/colors/app_colors.dart';

class TextColors {
  static const main = Color(0xff23241E);
  static const mainNonActive = Color.fromRGBO(35, 36, 30, 0.3);
  static const error = AppColors.textError;
  static const white = AppColors.textWhite;
}

enum FontFamily { Pally, Lexend }

/// Extension of TextStyle to provide app-specific text styles
/// Usage: TextStyle(fontSize: 16, color: TextColors.main, fontWeight: FontWeight.w600)
class AppTextStyle extends TextStyle {
  const AppTextStyle({
    Color color = TextColors.main,
    double fontSize = 12.0,
    FontWeight fontWeight = FontWeight.w400,
    String fontFamily = 'Pally',
    double? height,
    double letterSpacing = 0,
    TextDecoration decoration = TextDecoration.none,
  }) : super(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontFamily: fontFamily,
          height: height,
          letterSpacing: letterSpacing,
          decoration: decoration,
        );
}