import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider with ChangeNotifier {
  Locale _currentLocale = const Locale('ar', 'EG');
  bool _isRTL = true;

  Locale get currentLocale => _currentLocale;
  bool get isRTL => _isRTL;

  LanguageProvider() {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('language') ?? 'ar';
    _currentLocale = Locale(languageCode, languageCode == 'ar' ? 'EG' : 'US');
    _isRTL = languageCode == 'ar';
    notifyListeners();
  }

  Future<void> switchLanguage(String languageCode) async {
    _currentLocale = Locale(languageCode, languageCode == 'ar' ? 'EG' : 'US');
    _isRTL = languageCode == 'ar';
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', languageCode);
    
    notifyListeners();
  }

  bool get isArabic => _currentLocale.languageCode == 'ar';
}