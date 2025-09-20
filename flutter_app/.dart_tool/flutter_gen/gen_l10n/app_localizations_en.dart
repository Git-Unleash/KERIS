// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Medical Assistant';

  @override
  String get chatTitle => 'Chat with Medical Assistant';

  @override
  String get findHospitals => 'Find Nearest Hospitals';

  @override
  String get searchPlaceholder => 'Describe your symptoms...';

  @override
  String get sendMessage => 'Send';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error occurred';

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get speechStopped => 'Speech recognition stopped';

  @override
  String hospitalsFound(int count) {
    return 'Hospitals found: $count';
  }

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get speaking => 'Speaking...';

  @override
  String get listening => 'Listening...';
}
