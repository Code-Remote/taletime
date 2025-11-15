import 'dart:ui';

import 'package:taletime/core/presentation/theme/theme.dart';

enum ColorSchemeStyle {
  none,
  lavender,
  freshWind,
  dutchOrange,
  bisqueCookie,
  mossGreen,
  powderBlue,
  colombiaMint,
  blue,
  pink,
  yellow,
  aqua,
  purple,
}

const Map<ColorSchemeStyle, String> colorSchemeStyleNames = {
  ColorSchemeStyle.lavender: 'lavender',
  ColorSchemeStyle.freshWind: 'fresh-wind',
  ColorSchemeStyle.dutchOrange: 'dutch-orange',
  ColorSchemeStyle.powderBlue: 'powder-blue',
  ColorSchemeStyle.mossGreen: 'moss-green',
  ColorSchemeStyle.bisqueCookie: 'bisque-cookie',
  ColorSchemeStyle.colombiaMint: 'colombia-mint',
  ColorSchemeStyle.blue: 'blue',
  ColorSchemeStyle.pink: 'pink',
  ColorSchemeStyle.yellow: 'yellow',
  ColorSchemeStyle.aqua: 'aqua',
  ColorSchemeStyle.purple: 'purple',
};

const Map<String, ColorSchemeStyle> colorSchemeStyleNamesToColor = {
   'lavender' : ColorSchemeStyle.lavender,
   'fresh-wind' : ColorSchemeStyle.freshWind,
   'dutch-orange' : ColorSchemeStyle.dutchOrange,
   'powder-blue' : ColorSchemeStyle.powderBlue,
   'moss-green' : ColorSchemeStyle.mossGreen,
   'bisque-cookie' : ColorSchemeStyle.bisqueCookie,
   'colombia-mint' : ColorSchemeStyle.colombiaMint,
   'blue' : ColorSchemeStyle.blue,
   'pink' : ColorSchemeStyle.pink,
   'yellow' : ColorSchemeStyle.yellow,
   'aqua' : ColorSchemeStyle.aqua,
   'purple' : ColorSchemeStyle.purple,
};

const Map<ColorSchemeStyle, Color> colorSchemeStyleColors = {
  ColorSchemeStyle.lavender: AppColors.themeLavender10,
  ColorSchemeStyle.freshWind: AppColors.themeFreshWind10,
  ColorSchemeStyle.dutchOrange: AppColors.themeDutchOrange10,
  ColorSchemeStyle.powderBlue: AppColors.themePowderBlue10,
  ColorSchemeStyle.mossGreen: AppColors.themeMossGreen10,
  ColorSchemeStyle.bisqueCookie: AppColors.themeBisqueCookie10,
  ColorSchemeStyle.colombiaMint: AppColors.themeColombiaMint10,
  ColorSchemeStyle.blue: AppColors.quickLinkBlueBackground,
  ColorSchemeStyle.pink: AppColors.quickLinkPinkBackground,
  ColorSchemeStyle.yellow: AppColors.quickLinkYellowBackground,
  ColorSchemeStyle.aqua: AppColors.quickLinkAquaBackground,
  ColorSchemeStyle.purple: AppColors.quickLinkPurpleBackground,
};

const Map<ColorSchemeStyle, Color> colorSchemeStyleIcons = {
  ColorSchemeStyle.lavender: AppColors.themePurple60,
  ColorSchemeStyle.freshWind: AppColors.themeFreshWind60,
  ColorSchemeStyle.dutchOrange: AppColors.themeDutchOrange60,
  ColorSchemeStyle.powderBlue: AppColors.themeBlue60,
  ColorSchemeStyle.mossGreen: AppColors.themeMossGreen60,
  ColorSchemeStyle.bisqueCookie: AppColors.themeBisqueCookie60,
  ColorSchemeStyle.colombiaMint: AppColors.themeColombiaMint60,
  ColorSchemeStyle.blue: AppColors.quickLinkBlueLabel,
  ColorSchemeStyle.pink: AppColors.quickLinkPinkLabel,
  ColorSchemeStyle.yellow: AppColors.quickLinkYellowLabel,
  ColorSchemeStyle.aqua: AppColors.quickLinkAquaLabel,
  ColorSchemeStyle.purple: AppColors.quickLinkPurpleLabel,
};
