import 'package:flutter/material.dart';

abstract final class FinoRadius {
  static const double chip = 12;
  static const double input = 14;
  static const double subtle = 14;
  static const double buttonSecondary = 14;
  static const double buttonPrimary = 16;
  static const double toast = 16;
  static const double fab = 18;
  static const double wrappedCard = 18;
  static const double card = 20;
  static const double modal = 24;
  static const double sheet = 28;
  static const double pill = 999;

  static BorderRadius all(double value) => BorderRadius.circular(value);
  static BorderRadius top(double value) =>
      BorderRadius.vertical(top: Radius.circular(value));
}

abstract final class FinoSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: 16);
  static const EdgeInsets cardPadding = EdgeInsets.all(16);
  static const EdgeInsets cardCompactPadding = EdgeInsets.all(12);
}

/// Parasal tutarlarda hizalama kaymasını önleyen yardımcı extension
extension FinoTabularTextStyle on TextStyle {
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
