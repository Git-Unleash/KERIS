import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'camps.dart';
import 'schemes.dart';
import 'healthDetails.dart';
import 'ambassador.dart';
import 'services/localization_service.dart';
import 'models/language_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ✅ Initialize localization
  final localizationService = LocalizationService();
  await localizationService.loadSavedLanguage();
  
  runApp(MyApp(localizationService: localizationService));
}

class MyApp extends StatefulWidget {
  final LocalizationService localizationService;
  
  const MyApp({super.key, required this.localizationService});
  
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? selectedLanguage;

  @override
  void initState() {
    super.initState();
    // Check if language was already selected
    _checkSavedLanguage();
  }

  Future<void> _checkSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('selected_language');
    if (savedLang != null) {
      setState(() {
        selectedLanguage = _mapLanguageCodeToName(savedLang);
      });
    }
  }

  // ✅ FIXED: Updated to only your 5 languages (removed telugu and bengali)
  String _mapLanguageCodeToName(String code) {
    final mapping = {
      'hi': 'hindi',
      'ta': 'tamil', 
      'as': 'assamese',
      'ml': 'malayalam',
      'en': 'english'
    };
    return mapping[code] ?? 'english';
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.localizationService,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // ✅ FIXED: Updated to only your 5 languages
        supportedLocales: const [
          Locale('en', 'US'), 
          Locale('hi', 'IN'), 
          Locale('ta', 'IN'),
          Locale('as', 'IN'), 
          Locale('ml', 'IN'),
        ],
        home: selectedLanguage == null
            ? LanguageSelectionPage(
                onLanguageSelected: (lang) async {
                  // ✅ FIXED: Map only your 5 languages
                  final langCodes = {
                    'hindi': 'hi',
                    'tamil': 'ta',
                    'assamese': 'as',
                    'malayalam': 'ml',
                    'english': 'en'
                  };
                  
                  final code = langCodes[lang] ?? 'en';
                  await widget.localizationService.changeLanguage(code);
                  
                  setState(() => selectedLanguage = lang);
                }
              )
            : Consumer<LocalizationService>(
                builder: (context, localization, child) {
                  return HomePage(language: selectedLanguage!);
                },
              ),
      ),
    );
  }
}

class LanguageSelectionPage extends StatelessWidget {
  final Function(String) onLanguageSelected;
  const LanguageSelectionPage({super.key, required this.onLanguageSelected});

  // ✅ FIXED: Updated to only your 5 languages (removed telugu and bengali)
  final List<Map<String, String>> languages = const [
    {'code': 'english', 'native': 'English', 'english': 'English'},
    {'code': 'hindi', 'native': 'हिंदी', 'english': 'Hindi'},
    {'code': 'malayalam', 'native': 'മലയാളം', 'english': 'Malayalam'},
    {'code': 'tamil', 'native': 'தமிழ்', 'english': 'Tamil'},
    {'code': 'assamese', 'native': 'অসমীয়া', 'english': 'Assamese'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Rajagiri_Hospital_Kerala.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black.withOpacity(0.7), Colors.black.withOpacity(0.8)],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15, offset: const Offset(0, 5))],
                          ),
                          child: const Text(
                            "KERIS",
                            style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Color(0xFF6B73FF), letterSpacing: 3),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)),
                          child: const Text(
                            "Kerala Health Initiative System",
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF4A5568)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: const Offset(0, 10))],
                    ),
                    child: Column(
                      children: [
                        const Text("Choose Your Language", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF2D3748))),
                        const SizedBox(height: 8),
                        const Text("अपनी भाषा चुनें", style: TextStyle(fontSize: 14, color: Color(0xFF8B93A6))),
                        const SizedBox(height: 24),
                        Expanded(
                          child: GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2, childAspectRatio: 2.5, crossAxisSpacing: 12, mainAxisSpacing: 12,
                            ),
                            itemCount: languages.length,
                            itemBuilder: (context, index) {
                              final lang = languages[index];
                              return InkWell(
                                onTap: () => onLanguageSelected(lang['code']!),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFBBF0F8),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFF6B73FF).withOpacity(0.3)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(lang['native']!, style: const TextStyle(color: Color(0xFF2D3748), fontSize: 15, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 2),
                                      Text(lang['english']!, style: const TextStyle(color: Color(0xFF8B93A6), fontSize: 11)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final String language;
  const HomePage({super.key, required this.language});

  void _navigateToHealthDetails(BuildContext context) {
    try {
      Navigator.push(context, MaterialPageRoute(builder: (context) => HealthDetailsPage(language: language)));
    } catch (e) {
      final localization = Provider.of<LocalizationService>(context, listen: false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localization.translate('main_healthProfileOpeningSoon')),
          backgroundColor: const Color(0xFF6B73FF),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ✅ FIXED: Updated language selector to use only your 5 languages
  void _showLanguageSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Choose Language',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF2D3748)),
              ),
            ),
            Expanded(
              child: Consumer<LocalizationService>(
                builder: (context, localization, child) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: localization.supportedLanguages.length,
                    itemBuilder: (context, index) {
                      final lang = localization.supportedLanguages[index];
                      final isSelected = localization.currentLanguage.code == lang.code;
                      
                      // ✅ FIXED: Flag mapping for only your 5 languages
                      final flags = {
                        'en': '🇺🇸',
                        'ml': '🇮🇳',
                        'ta': '🇮🇳',
                        'hi': '🇮🇳',
                        'as': '🇮🇳',
                      };
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () async {
                            await localization.changeLanguage(lang.code);
                            Navigator.pop(context);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFF6B73FF) : const Color(0xFFBBF0F8),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? const Color(0xFF6B73FF) : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  flags[lang.code] ?? '🇮🇳',
                                  style: const TextStyle(fontSize: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lang.nativeName,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected ? Colors.white : const Color(0xFF2D3748),
                                        ),
                                      ),
                                      Text(
                                        lang.name,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isSelected ? Colors.white70 : const Color(0xFF8B93A6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(Icons.check_circle, color: Colors.white),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localization, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          body: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/Rajagiri_Hospital_Kerala.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white.withOpacity(0.85), Colors.white.withOpacity(0.9)],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    // App Bar
                    Container(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Builder(
                            builder: (context) => InkWell(
                              onTap: () => Scaffold.of(context).openDrawer(),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFBBF0F8),
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                                ),
                                child: const Icon(Icons.menu, color: Color(0xFF6B73FF), size: 20),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                                ),
                                child: Text(
                                  localization.translate('main_keris'),
                                  style: const TextStyle(color: Color(0xFF6B73FF), fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 1),
                                ),
                              ),
                            ),
                          ),
                          // Language selector button
                          InkWell(
                            onTap: () => _showLanguageSelector(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFBBF0F8),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                              ),
                              child: const Icon(Icons.language, color: Color(0xFF6B73FF), size: 20),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => _navigateToHealthDetails(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFBBF0F8),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                              ),
                              child: const Icon(Icons.account_circle_outlined, color: Color(0xFF6B73FF), size: 20),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Main Content
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            // Hero Section
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    localization.translate('main_keris'),
                                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: Color(0xFF6B73FF), letterSpacing: 2),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    localization.translate('main_kerisFullName'),
                                    style: const TextStyle(fontSize: 14, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(color: const Color(0xFFBBF0F8), borderRadius: BorderRadius.circular(20)),
                                    child: Text(
                                      localization.translate('main_connectingCommunities'),
                                      style: const TextStyle(fontSize: 12, color: Color(0xFF2D3748), fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Action Cards
                            Row(
                              children: [
                                Expanded(child: _buildActionCard(
                                  context,
                                  Icons.local_hospital_outlined,
                                  localization.translate('main_camps'),
                                  localization.translate('main_findNearbyCamps'),
                                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => CampsPage(language: language)))
                                )),
                                const SizedBox(width: 12),
                                Expanded(child: _buildActionCard(
                                  context,
                                  Icons.smart_toy_outlined,
                                  localization.translate('main_aiAssistent'),
                                  localization.translate('main_chatWithAi'),
                                  () => ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(localization.translate('main_aiAssistantComingSoon')),
                                      backgroundColor: const Color(0xFF6B73FF),
                                      behavior: SnackBarBehavior.floating,
                                    )
                                  )
                                )),
                              ],
                            ),
                            const SizedBox(height: 24),
                            // Stats Card
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6B73FF),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [BoxShadow(color: const Color(0xFF6B73FF).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    localization.translate('main_healthImpact'),
                                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                    children: [
                                      _buildStatItem(localization.translate('main_activeCamps'), localization.translate('main_activeCampsLabel')),
                                      _buildStatItem(localization.translate('main_tenKPlusPeople'), localization.translate('main_peopleServed')),
                                      _buildStatItem(localization.translate('main_twentyFourSeven'), localization.translate('main_support')),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          drawer: _buildDrawer(context, localization),
        );
      },
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFBBF0F8),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6B73FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Color(0xFF8B93A6), fontSize: 11, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String number, String label) {
    return Column(
      children: [
        Text(number, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context, LocalizationService localization) {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(image: AssetImage('assets/images/Rajagiri_Hospital_Kerala.jpg'), fit: BoxFit.cover),
        ),
        child: Container(
          decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white.withOpacity(0.95), Colors.white.withOpacity(0.98)])),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                height: 100,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(color: Color(0xFF6B73FF)),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(localization.translate('main_keris'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      Text(localization.translate('main_keralaHealthInitiative'), style: const TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildDrawerItem(context, Icons.account_balance_outlined, localization.translate('main_schemes'), () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => SchemesPage(language: language)));
              }),
              _buildDrawerItem(context, Icons.local_hospital_outlined, localization.translate('main_camps'), () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => CampsPage(language: language)));
              }),
              _buildDrawerItem(context, Icons.people_outline, localization.translate('main_ambassadors'), () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => AmbassadorPage(language: language)));
              }),
              _buildDrawerItem(context, Icons.smart_toy_outlined, localization.translate('main_chatbot'), () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(localization.translate('main_chatbotComingSoon')),
                    backgroundColor: const Color(0xFF6B73FF),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }),
              _buildDrawerItem(context, Icons.account_circle_outlined, localization.translate('main_profile'), () {
                Navigator.pop(context);
                _navigateToHealthDetails(context);
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 2))],
              border: Border.all(color: const Color(0xFFBBF0F8).withOpacity(0.5)),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6B73FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              title: Text(title, style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14, fontWeight: FontWeight.w500)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF6B73FF), size: 12),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            ),
          ),
        ),
      ),
    );
  }
}
