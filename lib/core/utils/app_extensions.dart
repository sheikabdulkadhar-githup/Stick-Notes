import 'package:flutter/material.dart';

class AppExtensions {
  static const double _screenWidthBase = 360.0;
  static const double _screenHeightBase = 640.0;

  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static double getResponsiveWidth(double baseWidth, BuildContext context) {
    final screenWidth = getScreenWidth(context);
    return (screenWidth / _screenWidthBase) * baseWidth;
  }

  static double getResponsiveHeight(double baseHeight, BuildContext context) {
    final screenHeight = getScreenHeight(context);
    return (screenHeight / _screenHeightBase) * baseHeight;
  }

  static double getResponsiveText(double baseSize, BuildContext context) {
    final screenWidth = getScreenWidth(context);
    return (screenWidth / _screenWidthBase) * baseSize;
  }

  static bool isMobile(BuildContext context) {
    final screenWidth = getScreenWidth(context);
    return screenWidth < 600;
  }

  static bool isTablet(BuildContext context) {
    final screenWidth = getScreenWidth(context);
    return screenWidth >= 600 && screenWidth < 1200;
  }

  static bool isDesktop(BuildContext context) {
    final screenWidth = getScreenWidth(context);
    return screenWidth >= 1200;
  }
}
