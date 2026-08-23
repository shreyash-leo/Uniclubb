import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;
}

abstract final class AppRadii {
  static const small = 6.0;
  static const button = 8.0;
  static const input = 10.0;
  static const card = 12.0;
  static const largeCard = 14.0;
  static const modal = 18.0;

  static const buttonBorder = BorderRadius.all(Radius.circular(button));
  static const inputBorder = BorderRadius.all(Radius.circular(input));
  static const cardBorder = BorderRadius.all(Radius.circular(card));
  static const modalBorder = BorderRadius.all(Radius.circular(modal));
}

abstract final class AppSizes {
  static const appBar = 56.0;
  static const bottomNavigation = 64.0;
  static const control = 48.0;
  static const button = 44.0;
  static const compactButton = 36.0;
  static const icon = 20.0;
  static const avatar = 44.0;
  static const storyAvatar = 64.0;
  static const minimumTapTarget = 44.0;
}

abstract final class AppShadows {
  static const card = <BoxShadow>[
    BoxShadow(
      color: Color(0x08000000),
      offset: Offset(0, 1),
      blurRadius: 2,
    ),
    BoxShadow(
      color: Color(0x0A000000),
      offset: Offset(0, 3),
      blurRadius: 10,
    ),
  ];

  static const floating = <BoxShadow>[
    BoxShadow(
      color: Color(0x1F1C1C1E),
      offset: Offset(0, 6),
      blurRadius: 18,
    ),
  ];
}
