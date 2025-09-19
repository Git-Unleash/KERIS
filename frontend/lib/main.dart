import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:frontend/aadhaar.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'camps.dart';
import 'schemes.dart';
import 'healthDetails.dart';
import 'ambassador.dart';
import 'services/localization_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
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
    _checkSavedLanguage();
  }

  Future<void> _checkSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('selected_language');
    if (savedLang != null) {
      setState(() => selectedLanguage = _mapLanguageCodeToName(savedLang));
    }
  }

  String _mapLanguageCodeToName(String code) {
    final mapping = {
      'hi': 'hindi', 'ta': 'tamil', 'as': 'assamese',
      'ml': 'malayalam', 'en': 'english'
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
        supportedLocales: const [
          Locale('en', 'US'), Locale('hi', 'IN'), Locale('ta', 'IN'),
          Locale('as', 'IN'), Locale('ml', 'IN'),
        ],
        home: selectedLanguage == null
            ? LanguageSelectionPage(
                onLanguageSelected: (lang) async {
                  final langCodes = {
                    'hindi': 'hi', 'tamil': 'ta', 'assamese': 'as',
                    'malayalam': 'ml', 'english': 'en'
                  };
                  
                  final code = langCodes[lang] ?? 'en';
                  await widget.localizationService.changeLanguage(code);
                  
                  setState(() => selectedLanguage = lang);
                }
              )
            : Consumer<LocalizationService>(
                builder: (context, localization, child) {
                  return AuthenticationWrapper(language: selectedLanguage!);
                },
              ),
      ),
    );
  }
}

class AuthenticationWrapper extends StatefulWidget {
  final String language;
  
  const AuthenticationWrapper({super.key, required this.language});

  @override
  State<AuthenticationWrapper> createState() => _AuthenticationWrapperState();
}

class _AuthenticationWrapperState extends State<AuthenticationWrapper> {
  bool _isLoading = true;
  bool _isUserLoggedIn = false;
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _checkAuthenticationStatus();
  }

  Future<void> _checkAuthenticationStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final String? userDataString = prefs.getString('user_data');
      final bool? isLoggedIn = prefs.getBool('is_logged_in');
      final String? userToken = prefs.getString('user_token');
      
      await Future.delayed(const Duration(seconds: 2));
      
      if (isLoggedIn == true && userDataString != null && userToken != null) {
        try {
          _userData = json.decode(userDataString);
          _isUserLoggedIn = true;
        } catch (e) {
          await _clearUserData();
          _isUserLoggedIn = false;
        }
      } else {
        _isUserLoggedIn = false;
      }
    } catch (e) {
      _isUserLoggedIn = false;
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    await prefs.remove('is_logged_in');
    await prefs.remove('user_token');
    await prefs.remove('aadhaar_number');
    await prefs.remove('phone_number');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const SplashScreen();

    if (_isUserLoggedIn && _userData != null) {
      return HomePage(language: widget.language, userData: _userData);
    } else {
      return const AadhaarVerificationPage();
    }
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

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
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.medical_services, size: 50, color: Color(0xFF6B73FF)),
                ),
                const SizedBox(height: 30),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  child: const Text(
                    "KERIS",
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Color(0xFF6B73FF), letterSpacing: 2),
                  ),
                ),
                const SizedBox(height: 16),
                
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)),
                  child: const Text(
                    "Kerala Health Initiative System",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF4A5568)),
                  ),
                ),
                const SizedBox(height: 50),
                
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 3,
                ),
                const SizedBox(height: 20),
                
                const Text('Loading...', style: TextStyle(fontSize: 14, color: Colors.white70)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LanguageSelectionPage extends StatelessWidget {
  final Function(String) onLanguageSelected;
  const LanguageSelectionPage({super.key, required this.onLanguageSelected});

  final List<Map<String, String>> languages = const [
    {'code': 'english', 'native': 'English', 'english': 'English'},
    {'code': 'hindi', 'native': 'हिंदी', 'english': 'Hindi'},
    {'code': 'malayalam', 'native': 'മലയാളം', 'english': 'Malayalam'},
    {'code': 'tamil', 'native': 'தமிழ்', 'english': 'Tamil'},
    {'code': 'assamese', 'native': 'অসমীয়া', 'english': 'Assamese'},
  ];

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    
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
                SizedBox(height: screenHeight * 0.15),
                
                // Logo Section
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  child: const Text(
                    "KERIS",
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Color(0xFF6B73FF), letterSpacing: 2),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(20)),
                  child: const Text(
                    "Kerala Health Initiative System",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF4A5568)),
                  ),
                ),
                
                SizedBox(height: screenHeight * 0.08),
                
                // Language Selection
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 20, offset: const Offset(0, 10))],
                    ),
                    child: Column(
                      children: [
                        const Text("Choose Your Language", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF2D3748))),
                        const SizedBox(height: 8),
                        const Text("अपनी भाषा चुनें", style: TextStyle(fontSize: 12, color: Color(0xFF8B93A6))),
                        const SizedBox(height: 20),
                        Expanded(
                          child: GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2, childAspectRatio: 2.2, crossAxisSpacing: 12, mainAxisSpacing: 12,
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
                                      Text(lang['native']!, style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 2),
                                      Text(lang['english']!, style: const TextStyle(color: Color(0xFF8B93A6), fontSize: 10)),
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
  final Map<String, dynamic>? userData;
  
  const HomePage({super.key, required this.language, this.userData});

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

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red[600]),
            const SizedBox(width: 8),
            const Text('Logout'),
          ],
        ),
        content: const Text('Are you sure you want to logout from your KERIS account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('user_data');
              await prefs.remove('is_logged_in');
              await prefs.remove('user_token');
              await prefs.remove('aadhaar_number');
              await prefs.remove('phone_number');
              
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const AadhaarVerificationPage()),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showUserProfile(BuildContext context) {
    if (userData == null) {
      _navigateToHealthDetails(context);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFF6B73FF),
              child: Text(
                userData!['fullName']?[0]?.toUpperCase() ?? 'U',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Profile Information'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileRow('Name', userData!['fullName'] ?? 'N/A'),
              _buildProfileRow('Age', '${userData!['age'] ?? 'N/A'} years'),
              _buildProfileRow('Phone', userData!['phone'] ?? 'N/A'),
              _buildProfileRow('Address', userData!['address'] ?? 'N/A'),
              _buildProfileRow('Occupation', userData!['occupation'] ?? 'N/A'),
              _buildProfileRow('Home State', userData!['homeState'] ?? 'N/A'),
              _buildProfileRow('Blood Group', userData!['bloodGroup'] ?? 'N/A'),
              _buildProfileRow('Language', userData!['language'] ?? 'N/A'),
              if (userData!['healthId'] != null)
                _buildProfileRow('Health ID', userData!['healthId']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToHealthDetails(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6B73FF)),
            child: const Text('View Full Details', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.5,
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
              child: Text('Choose Language', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF2D3748))),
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
                      
                      final flags = {'en': '🇺🇸', 'ml': '🇮🇳', 'ta': '🇮🇳', 'hi': '🇮🇳', 'as': '🇮🇳'};
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () async {
                            await localization.changeLanguage(lang.code);
                            Navigator.pop(context);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(14),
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
                                Text(flags[lang.code] ?? '🇮🇳', style: const TextStyle(fontSize: 20)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lang.nativeName,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected ? Colors.white : const Color(0xFF2D3748),
                                        ),
                                      ),
                                      Text(
                                        lang.name,
                                        style: TextStyle(
                                          fontSize: 11,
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
    final screenHeight = MediaQuery.of(context).size.height;
    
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
                    // Compact App Bar
                    Container(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Builder(
                            builder: (context) => InkWell(
                              onTap: () => Scaffold.of(context).openDrawer(),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFBBF0F8),
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                                ),
                                child: const Icon(Icons.menu, color: Color(0xFF6B73FF), size: 18),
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
                                  style: const TextStyle(color: Color(0xFF6B73FF), fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 1),
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => _showLanguageSelector(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFBBF0F8),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                              ),
                              child: const Icon(Icons.language, color: Color(0xFF6B73FF), size: 18),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => _showUserProfile(context),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: userData != null ? const Color(0xFF6B73FF) : const Color(0xFFBBF0F8),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                              ),
                              child: userData != null 
                                ? Text(
                                    userData!['fullName']?[0]?.toUpperCase() ?? 'U',
                                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  )
                                : const Icon(Icons.account_circle_outlined, color: Color(0xFF6B73FF), size: 18),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Welcome message for logged in users
                    if (userData != null)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [const Color(0xFF6B73FF), const Color(0xFF9C27B0)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: const Color(0xFF6B73FF).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.white,
                              radius: 20,
                              child: Text(
                                userData!['fullName']?[0]?.toUpperCase() ?? 'U',
                                style: const TextStyle(color: Color(0xFF6B73FF), fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back,',
                                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 11),
                                  ),
                                  Text(
                                    userData!['fullName']?.split(' ').first ?? 'User',
                                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                                  ),
                                  if (userData!['healthId'] != null)
                                    Text(
                                      'ID: ${userData!['healthId']?.split('-').last ?? 'N/A'}',
                                      style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 9, fontFamily: 'monospace'),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Main Content
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            // Hero Section - Compact
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    localization.translate('main_keris'),
                                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: Color(0xFF6B73FF), letterSpacing: 2),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    localization.translate('main_kerisFullName'),
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(color: const Color(0xFFBBF0F8), borderRadius: BorderRadius.circular(20)),
                                    child: Text(
                                      localization.translate('main_connectingCommunities'),
                                      style: const TextStyle(fontSize: 11, color: Color(0xFF2D3748), fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            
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
                            const SizedBox(height: 20),
                            
                            // Stats Card - Compact
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6B73FF),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [BoxShadow(color: const Color(0xFF6B73FF).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    localization.translate('main_healthImpact'),
                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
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
                            const SizedBox(height: 20),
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFBBF0F8),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8))],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFF6B73FF), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Color(0xFF2D3748), fontSize: 12, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Color(0xFF8B93A6), fontSize: 10, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String number, String label) {
    return Column(
      children: [
        Text(number, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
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
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(color: Color(0xFF6B73FF)),
                child: SafeArea(
                  child: Row(
                    children: [
                      if (userData != null)
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Text(
                            userData!['fullName']?[0]?.toUpperCase() ?? 'U',
                            style: const TextStyle(color: Color(0xFF6B73FF), fontWeight: FontWeight.bold),
                          ),
                        ),
                      if (userData != null) const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(localization.translate('main_keris'), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 1)),
                            Text(localization.translate('main_keralaHealthInitiative'), style: const TextStyle(color: Colors.white, fontSize: 10)),
                            if (userData != null)
                              Text(
                                userData!['fullName']?.split(' ').first ?? '',
                                style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 9, fontWeight: FontWeight.w500),
                              ),
                          ],
                        ),
                      ),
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
              _buildDrawerItem(context, Icons.account_circle_outlined, localization.translate('main_profile'), () {
                Navigator.pop(context);
                _showUserProfile(context);
              }),

              if (userData != null) ...[
                const Divider(),
                _buildDrawerItem(context, Icons.logout, 'Logout', () {
                  Navigator.pop(context);
                  _showLogoutDialog(context);
                }),
              ],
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
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: title == 'Logout' ? Colors.red : const Color(0xFF6B73FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: Colors.white, size: 16),
              ),
              title: Text(title, style: const TextStyle(color: Color(0xFF2D3748), fontSize: 12, fontWeight: FontWeight.w500)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF6B73FF), size: 10),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            ),
          ),
        ),
      ),
    );
  }
}
