import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class AppProvider extends ChangeNotifier {
  late Box _settingsBox;
  bool _initialized = false;

  AppProvider() {
    _init();
  }

  void _init() {
    _settingsBox = Hive.box('settings');
    _initialized = true;
    notifyListeners();
  }

  // Theme
  ThemeMode get themeMode {
    final mode = _settingsBox.get('theme_mode', defaultValue: 'light');
    switch (mode) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  void setThemeMode(String mode) {
    _settingsBox.put('theme_mode', mode);
    notifyListeners();
  }

  // Language
  String get language => _settingsBox.get('language', defaultValue: 'hindi');
  void setLanguage(String lang) {
    _settingsBox.put('language', lang);
    notifyListeners();
  }

  // Business Name
  String get businessName =>
      _settingsBox.get('business_name', defaultValue: 'Mera Business');
  void setBusinessName(String name) {
    _settingsBox.put('business_name', name);
    notifyListeners();
  }

  // Onboarding
  bool get onboardingDone =>
      _settingsBox.get('onboarding_done', defaultValue: false);
  void setOnboardingDone() {
    _settingsBox.put('onboarding_done', true);
    notifyListeners();
  }

  // SMS Settings
  String get smsLanguage =>
      _settingsBox.get('sms_language', defaultValue: 'hinglish');
  void setSmsLanguage(String lang) {
    _settingsBox.put('sms_language', lang);
    notifyListeners();
  }

  String get smsTemplate => _settingsBox.get(
        'sms_template',
        defaultValue:
            'Namaste [Worker Name],\nAapko Rs [Amount] ([Note]) diye gaye hain.\nAapka bacha hua hisaab: Rs [Balance]\n\n- [Business Name]',
      );
  void setSmsTemplate(String template) {
    _settingsBox.put('sms_template', template);
    notifyListeners();
  }

  // Font Size
  String get fontSize => _settingsBox.get('font_size', defaultValue: 'medium');
  void setFontSize(String size) {
    _settingsBox.put('font_size', size);
    notifyListeners();
  }

  double get fontScaleFactor {
    switch (fontSize) {
      case 'small':
        return 0.85;
      case 'large':
        return 1.15;
      default:
        return 1.0;
    }
  }

  bool get isHindi => language == 'hindi';

  String t(String hindi, String english) {
    return isHindi ? hindi : english;
  }
}
