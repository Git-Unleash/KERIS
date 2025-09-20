// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => '[translate:മെഡിക്കൽ അസിസ്റ്റന്റ്]';

  @override
  String get chatTitle => '[translate:മെഡിക്കൽ അസിസ്റ്റന്റുമായി ചാറ്റ് ചെയ്യുക]';

  @override
  String get findHospitals => '[translate:അടുത്തുള്ള ആശുപത്രികൾ കണ്ടെത്തുക]';

  @override
  String get searchPlaceholder => '[translate:നിങ്ങളുടെ ലക്ഷണങ്ങൾ വിവരിക്കുക...]';

  @override
  String get sendMessage => '[translate:അയയ്ക്കുക]';

  @override
  String get loading => '[translate:ലോഡ് ചെയ്യുന്നു...]';

  @override
  String get error => '[translate:പിശക് സംഭവിച്ചു]';

  @override
  String get locationPermissionDenied => '[translate:ലൊക്കേഷൻ അനുമതി നിഷേധിച്ചു]';

  @override
  String get speechStopped => '[translate:സംസാര തിരിച്ചറിയൽ നിർത്തി]';

  @override
  String hospitalsFound(int count) {
    return '[translate:ആശുപത്രികൾ കണ്ടെത്തി]: $count';
  }

  @override
  String get selectLanguage => '[translate:ഭാഷ തിരഞ്ഞെടുക്കുക]';

  @override
  String get speaking => '[translate:സംസാരിക്കുന്നു...]';

  @override
  String get listening => '[translate:കേൾക്കുന്നു...]';
}
