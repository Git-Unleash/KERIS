// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'चिकित्सा सहायक';

  @override
  String get chatTitle => 'चिकित्सा सहायक से चैट करें';

  @override
  String get findHospitals => 'निकटतम अस्पताल खोजें';

  @override
  String get searchPlaceholder => 'अपने लक्षण बताएं...';

  @override
  String get sendMessage => 'भेजें';

  @override
  String get loading => 'लोड हो रहा है...';

  @override
  String get error => 'त्रुटि हुई';

  @override
  String get locationPermissionDenied => 'स्थान अनुमति अस्वीकृत';

  @override
  String get speechStopped => 'भाषण पहचान बंद';

  @override
  String hospitalsFound(int count) {
    return 'अस्पताल मिले: $count';
  }

  @override
  String get selectLanguage => 'भाषा चुनें';

  @override
  String get speaking => 'बोल रहे हैं...';

  @override
  String get listening => 'सुन रहे हैं...';
}
