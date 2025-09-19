import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'translator.dart'; // Import your translator
import 'chatbot.dart'; // Import your chatbot

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('en');

  void _changeLanguage(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    // TWO DIFFERENT BACKEND URLS
    final translatorUrl =
        dotenv.env['BACKEND_BASE_URL'] ?? 'http://10.0.2.2:3000';
    final medicalUrl =
        dotenv.env['BACKENDPY_BASE_URL'] ?? 'http://10.0.2.2:8000';

    return MaterialApp(
      title: 'Medical Communication',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('ta'),
        Locale('ml'),
        Locale('te'),
        Locale('kn'),
      ],
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {'/': (_) => HomeMenuPage(onLanguageChange: _changeLanguage)},
      onGenerateRoute: (settings) {
        if (settings.name == '/translator') {
          return MaterialPageRoute(
            builder:
                (_) => MedicalTranslatorScreen(
                  baseUrl: translatorUrl, // ← Translator uses port 3000
                  currentLocale: _locale,
                ),
          );
        }
        if (settings.name == '/chatbot') {
          return MaterialPageRoute(
            builder:
                (_) => EnhancedChatbotPage(
                  baseUrl: medicalUrl, // ← Medical chatbot uses port 8000
                  currentLocale: _locale,
                ),
          );
        }
        return null;
      },
    );
  }
}

class HomeMenuPage extends StatelessWidget {
  final Function(Locale) onLanguageChange;

  const HomeMenuPage({super.key, required this.onLanguageChange});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: () => _showLanguageSelector(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _MenuCard(
              title: 'Translator',
              subtitle: 'Translate patient ↔ clinician',
              icon: Icons.translate,
              onTap:
                  () => Navigator.pushNamed(
                    context,
                    '/translator',
                  ), // ← Goes to translator.dart
            ),
            const SizedBox(height: 16),
            _MenuCard(
              title: l10n.chatTitle,
              subtitle: 'RAG assistant + voice input + hospitals',
              icon: Icons.chat_bubble_outline,
              onTap:
                  () => Navigator.pushNamed(
                    context,
                    '/chatbot',
                  ), // ← Goes to chatbot.dart
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                        () => Navigator.pushNamed(context, '/translator'),
                    icon: const Icon(Icons.translate),
                    label: const Text('Open Translator'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/chatbot'),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: Text(l10n.chatTitle),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(l10n.selectLanguage),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LanguageTile('English', const Locale('en'), Icons.language),
                _LanguageTile('हिंदी', const Locale('hi'), Icons.language),
                _LanguageTile('தமிழ்', const Locale('ta'), Icons.language),
                _LanguageTile('മലയാളം', const Locale('ml'), Icons.language),
                _LanguageTile('తెలుగు', const Locale('te'), Icons.language),
                _LanguageTile('ಕನ್ನಡ', const Locale('kn'), Icons.language),
              ],
            ),
          ),
    );
  }

  Widget _LanguageTile(String name, Locale locale, IconData icon) {
    return Builder(
      builder:
          (context) => ListTile(
            leading: Icon(icon),
            title: Text(name),
            onTap: () {
              onLanguageChange(locale);
              Navigator.pop(context);
            },
          ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _MenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
