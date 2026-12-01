import 'package:flutter/widgets.dart';

abstract final class AppLanguages {
  static const List<Locale> supported = [
    Locale('en'),
    Locale('ar'),
    Locale('fr'),
    Locale('fa'),
    Locale('ur'),
    Locale('hi'),
  ];

  static const Map<String, String> nativeNames = {
    'ar': 'العربية',
    'en': 'English',
    'fr': 'Français',
    'fa': 'فارسی',
    'ur': 'اردو',
    'hi': 'हिन्दी',
  };

  static const Set<String> rtlCodes = {'ar', 'fa', 'ur'};

  static const Set<String> backendCodes = {'ar', 'en', 'fr'};

  static bool isRtl(String languageCode) => rtlCodes.contains(languageCode);

  static TextDirection directionOf(String languageCode) =>
      isRtl(languageCode) ? TextDirection.rtl : TextDirection.ltr;

  static String backendCode(String languageCode) =>
      backendCodes.contains(languageCode) ? languageCode : 'en';
}
