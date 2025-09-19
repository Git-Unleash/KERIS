// lib/rag/rag_localization.dart
import 'package:flutter/widgets.dart';

class RagLocalizations {
  final Locale locale;
  RagLocalizations(this.locale);

  static const supported = [
    Locale('en'),
    Locale('ml'), // Malayalam
    Locale('hi'), // Hindi
    Locale('bn'), // Bengali
    Locale('or'), // Odia
    Locale('te'), // Telugu
    Locale('ta'), // Tamil
    Locale('kn'), // Kannada
  ];

  static RagLocalizations of(BuildContext context) =>
      Localizations.of<RagLocalizations>(context, RagLocalizations)!;

  static const _values = <String, Map<String, String>>{
    'en': {
      'ask_placeholder': 'Describe the injury or symptoms',
      'send': 'Send',
      'severity': 'Severity',
      'nearby_hospitals': 'Nearby AAWAZ hospitals',
      'speak': 'Speak',
      'stop': 'Stop',
    },
    'ml': {
      'ask_placeholder': 'പരിക്ക്/രോഗലക്ഷണങ്ങൾ വിവരിക്കുക',
      'send': 'അയയ്ക്കുക',
      'severity': 'ഗുരുതരം',
      'nearby_hospitals': 'അടുത്തുള്ള AAWAZ ആശുപത്രികൾ',
      'speak': 'സംസാരിക്കുക',
      'stop': 'നിർത്തുക',
    },
    'hi': {
      'ask_placeholder': 'चोट या लक्षणों का वर्णन करें',
      'send': 'भेजें',
      'severity': 'गंभीरता',
      'nearby_hospitals': 'नज़दीकी AAWAZ अस्पताल',
      'speak': 'बोलें',
      'stop': 'रोकें',
    },
    'bn': {
      'ask_placeholder': 'আঘাত বা উপসর্গ বর্ণনা করুন',
      'send': 'পাঠান',
      'severity': 'তীব্রতা',
      'nearby_hospitals': 'কাছাকাছি AAWAZ হাসপাতাল',
      'speak': 'বলুন',
      'stop': 'থামান',
    },
    'or': {
      'ask_placeholder': 'ଚୋଟ କିମ୍ବା ଲକ୍ଷଣ ବର୍ଣ୍ଣନା କରନ୍ତୁ',
      'send': 'ପଠାନ୍ତୁ',
      'severity': 'ଗୁରୁତ୍ୱ',
      'nearby_hospitals': 'ନିକଟସ୍ଥ AAWAZ ହସ୍ପିଟାଲ୍',
      'speak': 'କହନ୍ତୁ',
      'stop': 'ବନ୍ଦ କରନ୍ତୁ',
    },
    'te': {
      'ask_placeholder': 'గాయం లేదా లక్షణాలను వర్ణించండి',
      'send': 'పంపించు',
      'severity': 'తీవ్రత',
      'nearby_hospitals': 'సమీప AAWAZ ఆసుపత్రులు',
      'speak': 'మాట్లాడు',
      'stop': 'ఆపు',
    },
    'ta': {
      'ask_placeholder': 'காயம் அல்லது அறிகுறிகளை விவரிக்கவும்',
      'send': 'அனுப்பு',
      'severity': 'தீவிரம்',
      'nearby_hospitals': 'அருகிலுள்ள AAWAZ மருத்துவமனைகள்',
      'speak': 'பேசவும்',
      'stop': 'நிறுத்து',
    },
    'kn': {
      'ask_placeholder': 'ಗಾಯ ಅಥವಾ ಲಕ್ಷಣಗಳನ್ನು ವಿವರಿಸಿ',
      'send': 'ಕಳುಹಿಸಿ',
      'severity': 'ತೀವ್ರತೆ',
      'nearby_hospitals': 'ಸಮೀಪದ AAWAZ ಆಸ್ಪತ್ರೆಗಳು',
      'speak': 'ಮಾತನಾಡಿ',
      'stop': 'ನಿಲ್ಲಿಸಿ',
    },
  };

  String t(String key) {
    final lang = locale.languageCode;
    return _values[lang]?[key] ?? _values['en']![key] ?? key;
  }
}

class RagLocalizationsDelegate extends LocalizationsDelegate<RagLocalizations> {
  const RagLocalizationsDelegate();
  @override
  bool isSupported(Locale locale) => RagLocalizations.supported.any(
    (l) => l.languageCode == locale.languageCode,
  );

  @override
  Future<RagLocalizations> load(Locale locale) async =>
      RagLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<RagLocalizations> old) =>
      false;
}
