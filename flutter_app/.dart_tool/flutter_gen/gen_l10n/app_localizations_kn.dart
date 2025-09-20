// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get appTitle => '[translate:ವೈದ್ಯಕೀಯ ಸಹಾಯಕ]';

  @override
  String get chatTitle => '[translate:ವೈದ್ಯಕೀಯ ಸಹಾಯಕರೊಂದಿಗೆ ಚಾಟ್ ಮಾಡಿ]';

  @override
  String get findHospitals => '[translate:ಹತ್ತಿರದ ಆಸ್ಪತ್ರೆಗಳನ್ನು ಹುಡುಕಿ]';

  @override
  String get searchPlaceholder => '[translate:ನಿಮ್ಮ ಲಕ್ಷಣಗಳನ್ನು ವಿವರಿಸಿ...]';

  @override
  String get sendMessage => '[translate:ಕಳುಹಿಸು]';

  @override
  String get loading => '[translate:ಲೋಡ್ ಮಾಡಲಾಗುತ್ತಿದೆ...]';

  @override
  String get error => '[translate:ದೋಷ ಸಂಭವಿಸಿದೆ]';

  @override
  String get locationPermissionDenied => '[translate:ಸ್ಥಾನ ಅನುಮತಿ ನಿರಾಕರಿಸಲಾಗಿದೆ]';

  @override
  String get speechStopped => '[translate:ಮಾತು ಗುರುತಿಸುವಿಕೆ ನಿಲ್ಲಿಸಲಾಗಿದೆ]';

  @override
  String hospitalsFound(int count) {
    return '[translate:ಆಸ್ಪತ್ರೆಗಳು ಸಿಕ್ಕಿವೆ]: $count';
  }

  @override
  String get selectLanguage => '[translate:ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ]';

  @override
  String get speaking => '[translate:ಮಾತನಾಡುತ್ತಿದೆ...]';

  @override
  String get listening => '[translate:ಕೇಳುತ್ತಿದೆ...]';
}
