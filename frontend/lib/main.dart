import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'camps.dart';
import 'schemes.dart';
import 'healthDetails.dart';
import 'ambassador.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? selectedLanguage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'), Locale('hi', 'IN'), Locale('ta', 'IN'),
        Locale('te', 'IN'), Locale('bn', 'IN'), Locale('gu', 'IN'), Locale('mr', 'IN'),
      ],
      home: selectedLanguage == null
          ? LanguageSelectionPage(onLanguageSelected: (lang) => setState(() => selectedLanguage = lang))
          : HomePage(language: selectedLanguage!),
    );
  }
}

class LanguageSelectionPage extends StatelessWidget {
  final Function(String) onLanguageSelected;
  const LanguageSelectionPage({super.key, required this.onLanguageSelected});

  final List<Map<String, String>> languages = const [
    {'code': 'hindi', 'native': 'हिंदी', 'english': 'Hindi'},
    {'code': 'tamil', 'native': 'தமிழ்', 'english': 'Tamil'},
    {'code': 'telugu', 'native': 'తెలుగు', 'english': 'Telugu'},
    {'code': 'bengali', 'native': 'বাংলা', 'english': 'Bengali'},
    {'code': 'gujarati', 'native': 'ગુજરાતી', 'english': 'Gujarati'},
    {'code': 'marathi', 'native': 'मराठी', 'english': 'Marathi'},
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
                            style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Color(0xFF6B73FF), letterSpacing: 3), // ✅ Primary Blue
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)),
                          child: const Text(
                            "Kerala Health Initiative System",
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF4A5568)), // ✅ Light text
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
                        const Text("Choose Your Language", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF2D3748))), // ✅ Dark text
                        const SizedBox(height: 8),
                        const Text("अपनी भाषा चुनें", style: TextStyle(fontSize: 14, color: Color(0xFF8B93A6))), // ✅ Medium text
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
                                    color: const Color(0xFFBBF0F8), // ✅ Light Blue
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFF6B73FF).withOpacity(0.3)), // ✅ Primary Blue border
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(lang['native']!, style: const TextStyle(color: Color(0xFF2D3748), fontSize: 15, fontWeight: FontWeight.w600)), // ✅ Dark text
                                      const SizedBox(height: 2),
                                      Text(lang['english']!, style: const TextStyle(color: Color(0xFF8B93A6), fontSize: 11)), // ✅ Medium text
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

  Map<String, Map<String, String>> get translations => {
    'keris': {'hindi': 'केरिस', 'tamil': 'கேরিஸ்', 'telugu': 'కెరిస్', 'bengali': 'কেরিস', 'gujarati': 'કેરિસ', 'marathi': 'केरिस'},
    'schemes': {'hindi': 'योजनाएं', 'tamil': 'திட்டங்கள்', 'telugu': 'పథకాలు', 'bengali': 'প্রকল্প', 'gujarati': 'યોજનાઓ', 'marathi': 'योजना'},
    'camps': {'hindi': 'शिविर', 'tamil': 'முகாম்கள்', 'telugu': 'శిबিరాలు', 'bengali': 'ক্যাম্প', 'gujarati': 'કેમ્પ', 'marathi': 'शिबिर'},
    'chatbot': {'hindi': 'चैटबॉट', 'tamil': 'சாட்பाट்', 'telugu': 'చాట్‌బाట్', 'bengali': 'চ্যাটবট', 'gujarati': 'ચેટબોટ', 'marathi': 'चॅटबॉट'},
    'profile': {'hindi': 'प्रोफ़ाइल', 'tamil': 'சுयविवरम्', 'telugu': 'ప్రొఫైల్', 'bengali': 'প্রোফাইল', 'gujarati': 'પ્રોફાઇલ', 'marathi': 'प्रोफाइल'},
    'health_camps': {'hindi': 'स्वास्थ्य शिविर', 'tamil': 'சুகாதார முகাম়কাল', 'telugu': 'ఆరోగ్య శిবిరాలు', 'bengali': 'স্বাস্থ্য শিবির', 'gujarati': 'આરોগ્ય શિબিરો', 'marathi': 'आरोग्य शिबिर'},
    'ai_assistant': {'hindi': 'एआई सहायক', 'tamil': 'AI உதविয়াळর्', 'telugu': 'AI సहాయকుडు', 'bengali': 'AI সহায়ক', 'gujarati': 'AI સહાయક', 'marathi': 'AI सहाय्यक'},
    'ambassadors': {'hindi': 'राजदूत', 'tamil': 'தூতর্कळ্', 'telugu': 'రాయబারులు', 'bengali': 'দূত', 'gujarati': 'રાজદૂત', 'marathi': 'राजदूत'},
  };

  String getTranslation(String key) => translations[key]?[language] ?? key;

  void _navigateToHealthDetails(BuildContext context) {
    try {
      Navigator.push(context, MaterialPageRoute(builder: (context) => HealthDetailsPage(language: language)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Health Profile - Opening Soon!"), backgroundColor: Color(0xFF6B73FF), behavior: SnackBarBehavior.floating), // ✅ Primary Blue
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // ✅ Background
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
                              color: const Color(0xFFBBF0F8), // ✅ Light Blue
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                            ),
                            child: const Icon(Icons.menu, color: Color(0xFF6B73FF), size: 20), // ✅ Primary Blue icon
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
                              getTranslation('keris'),
                              style: const TextStyle(color: Color(0xFF6B73FF), fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 1), // ✅ Primary Blue
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _navigateToHealthDetails(context),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFBBF0F8), // ✅ Light Blue
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                          ),
                          child: const Icon(Icons.account_circle_outlined, color: Color(0xFF6B73FF), size: 20), // ✅ Primary Blue icon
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
                            boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))], // ✅ Light Blue shadow
                          ),
                          child: Column(
                            children: [
                              Text(
                                getTranslation('keris'),
                                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: Color(0xFF6B73FF), letterSpacing: 2), // ✅ Primary Blue
                              ),
                              const SizedBox(height: 12),
                              const Text("Kerala Health Initiative System", style: TextStyle(fontSize: 14, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500)), // ✅ Medium text
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(color: const Color(0xFFBBF0F8), borderRadius: BorderRadius.circular(20)), // ✅ Light Blue background
                                child: const Text("🏥 Connecting Communities with Healthcare", style: TextStyle(fontSize: 12, color: Color(0xFF2D3748), fontWeight: FontWeight.w500)), // ✅ Dark text
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Action Cards
                        Row(
                          children: [
                            Expanded(child: _buildActionCard(context, Icons.local_hospital_outlined, getTranslation('health_camps'), "Find Nearby Camps", () => Navigator.push(context, MaterialPageRoute(builder: (context) => CampsPage(language: language))))),
                            const SizedBox(width: 12),
                            Expanded(child: _buildActionCard(context, Icons.smart_toy_outlined, getTranslation('ai_assistant'), "Chat with AI", () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${getTranslation('ai_assistant')} - Coming Soon!"), backgroundColor: const Color(0xFF6B73FF), behavior: SnackBarBehavior.floating)))), // ✅ Primary Blue
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Stats Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6B73FF), // ✅ Primary Blue
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: const Color(0xFF6B73FF).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))], // ✅ Primary Blue shadow
                          ),
                          child: Column(
                            children: [
                              const Text("Health Impact", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildStatItem("50+", "Active Camps"),
                                  _buildStatItem("10K+", "People Served"),
                                  _buildStatItem("24/7", "Support"),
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
      drawer: _buildDrawer(context),
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFBBF0F8), // ✅ Light Blue background
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))], // ✅ Light Blue shadow
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6B73FF), // ✅ Primary Blue
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14, fontWeight: FontWeight.w600), textAlign: TextAlign.center), // ✅ Dark text
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Color(0xFF8B93A6), fontSize: 11, fontWeight: FontWeight.w500), textAlign: TextAlign.center), // ✅ Medium text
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
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)), // ✅ White text
      ],
    );
  }

  Widget _buildDrawer(BuildContext context) {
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
                decoration: const BoxDecoration(color: Color(0xFF6B73FF)), // ✅ Primary Blue
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(getTranslation('keris'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      const Text("Kerala Health Initiative", style: TextStyle(color: Colors.white, fontSize: 12)), // ✅ White text
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildDrawerItem(context, Icons.account_balance_outlined, getTranslation('schemes'), () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => SchemesPage(language: language)));
              }),
              _buildDrawerItem(context, Icons.local_hospital_outlined, getTranslation('camps'), () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => CampsPage(language: language)));
              }),
              _buildDrawerItem(context, Icons.people_outline, getTranslation('ambassadors'), () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => AmbassadorPage(language: language)));
              }),
              _buildDrawerItem(context, Icons.smart_toy_outlined, getTranslation('chatbot'), () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${getTranslation('chatbot')} - Coming Soon!"), backgroundColor: const Color(0xFF6B73FF), behavior: SnackBarBehavior.floating)); // ✅ Primary Blue
              }),
              _buildDrawerItem(context, Icons.account_circle_outlined, getTranslation('profile'), () {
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
              boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 2))], // ✅ Light Blue shadow
              border: Border.all(color: const Color(0xFFBBF0F8).withOpacity(0.5)), // ✅ Light Blue border
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6B73FF), // ✅ Primary Blue
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              title: Text(title, style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14, fontWeight: FontWeight.w500)), // ✅ Dark text
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF6B73FF), size: 12), // ✅ Primary Blue arrow
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            ),
          ),
        ),
      ),
    );
  }
}
