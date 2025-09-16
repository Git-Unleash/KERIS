import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'camps.dart';
import 'schemes.dart';
import 'healthDetails.dart';

void main() {
  runApp(const MyApp());
}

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
        Locale('en', 'US'),
        Locale('hi', 'IN'),
        Locale('ta', 'IN'),
        Locale('te', 'IN'),
        Locale('bn', 'IN'),
        Locale('gu', 'IN'),
        Locale('mr', 'IN'),
      ],
      home: selectedLanguage == null
          ? LanguageSelectionPage(onLanguageSelected: (lang) {
              setState(() {
                selectedLanguage = lang;
              });
            })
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
      body: Stack(
        children: [
          // Hospital Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/Rajagiri_Hospital_Kerala.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Gradient Overlay for better visibility
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFF8F9FA).withOpacity(0.85),
                  const Color(0xFFE2E8F0).withOpacity(0.9),
                ],
              ),
            ),
          ),
          
          // Content
          SafeArea(
            child: Column(
              children: [
                // Top section with logo
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Clean KERIS Logo
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFBBF0F8).withOpacity(0.4),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                              BoxShadow(
                                color: Colors.white.withOpacity(0.8),
                                blurRadius: 16,
                                offset: const Offset(0, -4),
                              ),
                            ],
                          ),
                          child: const Text(
                            "KERIS",
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF6B73FF),
                              letterSpacing: 4,
                              shadows: [
                                Shadow(
                                  offset: Offset(2, 2),
                                  blurRadius: 4,
                                  color: Colors.black12,
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Text(
                            "Kerala Health Initiative System",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4A5568),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Language selection section
                Expanded(
                  flex: 3,
                  child: Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                        BoxShadow(
                          color: Colors.white.withOpacity(0.7),
                          blurRadius: 16,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Choose Your Language",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B73FF),
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        const Text(
                          "अपनी भाषा चुनें",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF8B93A6),
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        Expanded(
                          child: GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 2.8,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: languages.length,
                            itemBuilder: (context, index) {
                              final lang = languages[index];
                              return GestureDetector(
                                onTap: () => onLanguageSelected(lang['code']!),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFBBF0F8), Color(0xFF9DF0B3)],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFBBF0F8).withOpacity(0.4),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () => onLanguageSelected(lang['code']!),
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              lang['native']!,
                                              style: const TextStyle(
                                                color: Color(0xFF2D3748),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              lang['english']!,
                                              style: const TextStyle(
                                                color: Color(0xFF4A5568),
                                                fontSize: 12,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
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
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final String language;
  
  const HomePage({super.key, required this.language});

  // ✅ CORRECTED TRANSLATIONS - All languages properly translated
  Map<String, Map<String, String>> get translations => {
    'keris': {
      'hindi': 'केरिस',
      'tamil': 'கேரிஸ்',
      'telugu': 'కెరిస్',
      'bengali': 'কেরিস',
      'gujarati': 'કેરિસ',
      'marathi': 'केरिस',
    },
    'schemes': {
      'hindi': 'योजनाएं',
      'tamil': 'திட்டங்கள்',
      'telugu': 'పథకాలు',
      'bengali': 'প্রকল্প',
      'gujarati': 'યોજનાઓ',
      'marathi': 'योजना',
    },
    'camps': {
      'hindi': 'शिविर',
      'tamil': 'முகாம்கள்',
      'telugu': 'శిబిరాలు',
      'bengali': 'ক্যাম্প',
      'gujarati': 'કેમ્પ',
      'marathi': 'शिबिर',
    },
    'chatbot': {
      'hindi': 'चैटबॉट',
      'tamil': 'சாட்பாட்',
      'telugu': 'చాట్‌బాట్',
      'bengali': 'চ্যাটবট',
      'gujarati': 'ચેટબોટ',
      'marathi': 'चॅटबॉट',
    },
    'profile': {
      'hindi': 'प्रोफ़ाइल',
      'tamil': 'சுயவிவரம்',
      'telugu': 'ప్రొఫైల్',
      'bengali': 'প্রোফাইল',
      'gujarati': 'પ્રોફાઇલ',
      'marathi': 'प्रोफाइल',
    },
    'health_camps': {
      'hindi': 'स्वास्थ्य शिविर',
      'tamil': 'சுகாதார முകாம்கள்',
      'telugu': 'ఆరోగ్య శిబిరాలు',
      'bengali': 'স্বাস্থ্য শিবির',
      'gujarati': 'આરોગ્ય શિબિરો',
      'marathi': 'आरोग्य शिबिर',
    },
    'ai_assistant': {
      'hindi': 'एआई सहायक',
      'tamil': 'AI உதவியாளர்',
      'telugu': 'AI సహాయకుడు',
      'bengali': 'AI সহায়ক',
      'gujarati': 'AI સહાયક',
      'marathi': 'AI सहाय्यक',
    },
  };

  String getTranslation(String key) {
    return translations[key]?[language] ?? key;
  }

  void _navigateToHealthDetails(BuildContext context) {
    try {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HealthDetailsPage(language: language),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Health Profile - Opening Soon!"),
          backgroundColor: Color(0xFF6B73FF),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Hospital Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/Rajagiri_Hospital_Kerala.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Gradient Overlay for better visibility
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFF8F9FA).withOpacity(0.88),
                  const Color(0xFFE2E8F0).withOpacity(0.92),
                ],
              ),
            ),
          ),
          
          // Content
          SafeArea(
            child: Column(
              children: [
                // Clean App Bar
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Builder(
                        builder: (context) => Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => Scaffold.of(context).openDrawer(),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFDDCDFF), Color(0xFFF8BBD0)],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFDDCDFF).withOpacity(0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.menu,
                                color: Color(0xFF2D3748),
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      Expanded(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.95),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              getTranslation('keris'),
                              style: const TextStyle(
                                color: Color(0xFF6B73FF),
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _navigateToHealthDetails(context),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF9DF0B3).withOpacity(0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.account_circle_outlined,
                              color: Color(0xFF2D3748),
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Main Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        // Hero Section
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6B73FF).withOpacity(0.15),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                              BoxShadow(
                                color: Colors.white.withOpacity(0.8),
                                blurRadius: 16,
                                offset: const Offset(0, -4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                getTranslation('keris'),
                                style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF6B73FF),
                                  letterSpacing: 3,
                                  shadows: [
                                    Shadow(
                                      offset: Offset(2, 2),
                                      blurRadius: 4,
                                      color: Colors.black12,
                                    ),
                                  ],
                                ),
                              ),
                              
                              const SizedBox(height: 16),
                              
                              const Text(
                                "Kerala Health Initiative System",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF8B93A6),
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              
                              const SizedBox(height: 24),
                              
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFBBF0F8), Color(0xFFDDCDFF)],
                                  ),
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFBBF0F8).withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  "🏥 Connecting Communities with Healthcare",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF2D3748),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Action Cards
                        Row(
                          children: [
                            Expanded(
                              child: _buildActionCard(
                                context,
                                icon: Icons.local_hospital_outlined,
                                title: getTranslation('health_camps'),
                                subtitle: "Find Nearby Camps",
                                colors: [const Color(0xFF9DF0B3), const Color(0xFFBBF0F8)],
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CampsPage(language: language),
                                  ),
                                ),
                              ),
                            ),
                            
                            const SizedBox(width: 16),
                            
                            Expanded(
                              child: _buildActionCard(
                                context,
                                icon: Icons.smart_toy_outlined,
                                title: getTranslation('ai_assistant'),
                                subtitle: "Chat with AI",
                                colors: [const Color(0xFFF8BBD0), const Color(0xFFDDCDFF)],
                                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("${getTranslation('ai_assistant')} - Coming Soon!"),
                                    backgroundColor: const Color(0xFF6B73FF),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Stats Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6B73FF).withOpacity(0.95),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6B73FF).withOpacity(0.4),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const Text(
                                "Health Impact",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              
                              const SizedBox(height: 24),
                              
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
                        
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors.map((color) => color.withOpacity(0.95)).toList(),
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: colors[0].withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF2D3748),
                  size: 28,
                ),
              ),
              
              const SizedBox(height: 16),
              
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF2D3748),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 4),
              
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF4A5568),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String number, String label) {
    return Column(
      children: [
        Text(
          number,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        
        const SizedBox(height: 4),
        
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 12,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Stack(
        children: [
          // Hospital Background in Drawer
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/Rajagiri_Hospital_Kerala.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFF8F9FA).withOpacity(0.95),
                  Colors.white.withOpacity(0.98),
                ],
              ),
            ),
          ),
          
          // Content
          ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                height: 120,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF6B73FF).withOpacity(0.95),
                      const Color(0xFF8B93A6).withOpacity(0.9),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        getTranslation('keris'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                      
                      const SizedBox(height: 4),
                      
                      const Text(
                        "Kerala Health Initiative",
                        style: TextStyle(
                          color: Color(0xFFE2E8F0),
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              _buildDrawerItem(
                context,
                Icons.account_balance_outlined,
                getTranslation('schemes'),
                [const Color(0xFFDDCDFF), const Color(0xFFF8BBD0)],
                () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SchemesPage(language: language),
                    ),
                  );
                },
              ),
              
              _buildDrawerItem(
                context,
                Icons.local_hospital_outlined,
                getTranslation('camps'),
                [const Color(0xFF9DF0B3), const Color(0xFFBBF0F8)],
                () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CampsPage(language: language),
                    ),
                  );
                },
              ),
              
              _buildDrawerItem(
                context,
                Icons.smart_toy_outlined,
                getTranslation('chatbot'),
                [const Color(0xFFBBF0F8), const Color(0xFFDDCDFF)],
                () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${getTranslation('chatbot')} - Coming Soon!"),
                      backgroundColor: const Color(0xFF6B73FF),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
              
              _buildDrawerItem(
                context,
                Icons.account_circle_outlined,
                getTranslation('profile'),
                [const Color(0xFFF8BBD0), const Color(0xFF9DF0B3)],
                () {
                  Navigator.pop(context);
                  _navigateToHealthDetails(context);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(BuildContext context, IconData icon, String title, List<Color> colors, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: const Color(0xFF2D3748), size: 20),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF2D3748),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
          ),
        ),
      ),
    );
  }
}
