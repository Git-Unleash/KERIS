// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'மருத்துவ உதவியாளர்';

  @override
  String get chatTitle => 'மருத்துவ உதவியாளருடன் அரட்டை';

  @override
  String get findHospitals => 'அருகிலுள்ள மருத்துவமனைகளைக் கண்டறியவும்';

  @override
  String get searchPlaceholder => 'உங்கள் அறிகுறிகளை விவரிக்கவும்...';

  @override
  String get sendMessage => 'அனுப்பு';

  @override
  String get loading => 'ஏற்றுகிறது...';

  @override
  String get error => 'பிழை ஏற்பட்டது';

  @override
  String get locationPermissionDenied => 'இடம் அனுமதி மறுக்கப்பட்டது';

  @override
  String get speechStopped => 'பேச்சு அறிதல் நிறுத்தப்பட்டது';

  @override
  String hospitalsFound(int count) {
    return 'மருத்துவமனைகள் கிடைத்தன: $count';
  }

  @override
  String get selectLanguage => 'மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get speaking => 'பேசுகிறது...';

  @override
  String get listening => 'கேட்கிறது...';
}
