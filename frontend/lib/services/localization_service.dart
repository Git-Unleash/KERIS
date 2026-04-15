import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/language_model.dart';

class LocalizationService extends ChangeNotifier {
  Language _currentLanguage = Language(code: 'en', name: 'English', nativeName: 'English');
  Map<String, String> _localizedStrings = {};

  Language get currentLanguage => _currentLanguage;

  // ✅ Your exact 5 languages with nativeName
  final List<Language> _supportedLanguages = [
    Language(code: 'en', name: 'English', nativeName: 'English'),
    Language(code: 'ml', name: 'Malayalam', nativeName: 'മലയാളം'),
    Language(code: 'ta', name: 'Tamil', nativeName: 'தமிழ்'),
    Language(code: 'hi', name: 'Hindi', nativeName: 'हिंदी'),
    Language(code: 'as', name: 'Assamese', nativeName: 'অসমীয়া'),
  ];

  List<Language> get supportedLanguages => _supportedLanguages;

  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('language_code') ?? 'en';
    
    // Find the language or default to English
    final language = _supportedLanguages.firstWhere(
      (lang) => lang.code == languageCode,
      orElse: () => _supportedLanguages.first,
    );
    
    await changeLanguage(languageCode);
  }

  Future<void> changeLanguage(String languageCode) async {
    try {
      // Load the JSON file for the selected language
      final String jsonString = await rootBundle.loadString('assets/i18n/$languageCode.json');
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      
      _localizedStrings = jsonMap.map((key, value) => MapEntry(key, value.toString()));
      
      // Update current language
      _currentLanguage = _supportedLanguages.firstWhere(
        (lang) => lang.code == languageCode,
        orElse: () => _supportedLanguages.first,
      );
      
      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language_code', languageCode);
      
      notifyListeners();
    } catch (e) {
      print('Error loading language file: $e');
      // Fallback to English if there's an error
      await _loadFallback();
    }
  }

  Future<void> _loadFallback() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/i18n/en.json');
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      _localizedStrings = jsonMap.map((key, value) => MapEntry(key, value.toString()));
      _currentLanguage = _supportedLanguages.first;
      notifyListeners();
    } catch (e) {
      print('Error loading fallback language: $e');
      _localizedStrings = {};
    }
  }

  String translate(String key) {
    return _localizedStrings[key] ?? key; // Return key if translation not found
  }
}
