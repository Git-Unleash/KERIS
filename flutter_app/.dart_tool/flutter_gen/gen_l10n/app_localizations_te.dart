// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appTitle => '[translate:వైద్య సహాయకుడు]';

  @override
  String get chatTitle => '[translate:వైద్య సహాయకుడితో చాట్ చేయండి]';

  @override
  String get findHospitals => '[translate:సమీపంలోని ఆసుపత్రులను కనుగొనండి]';

  @override
  String get searchPlaceholder => '[translate:మీ లక్షణాలను వర్ణించండి...]';

  @override
  String get sendMessage => '[translate:పంపు]';

  @override
  String get loading => '[translate:లోడ్ చేస్తోంది...]';

  @override
  String get error => '[translate:లోపం సంభవించింది]';

  @override
  String get locationPermissionDenied => '[translate:స్థాన అనుమతి తిరస్కరించబడింది]';

  @override
  String get speechStopped => '[translate:వాక్ గుర్తింపు ఆపబడింది]';

  @override
  String hospitalsFound(int count) {
    return '[translate:ఆసుపత్రులు దొరికాయి]: $count';
  }

  @override
  String get selectLanguage => '[translate:భాషను ఎంచుకోండి]';

  @override
  String get speaking => '[translate:మాట్లాడుతోంది...]';

  @override
  String get listening => '[translate:వింటోంది...]';
}
