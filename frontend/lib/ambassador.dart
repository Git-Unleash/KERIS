import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'ambassadorDash.dart';
import 'ambassadorregister.dart'; // Import the actual registration page
import 'ambassadorLogin.dart'; // Import the login page
import 'healthDetails.dart';
import 'services/localization_service.dart';
import 'main.dart'; // ADDED FOR PROPER NAVIGATION TO HOMEPAGE

class AmbassadorPage extends StatefulWidget {
  final String language;
  const AmbassadorPage({super.key, required this.language});

  @override
  State<AmbassadorPage> createState() => _AmbassadorPageState();
}

class _AmbassadorPageState extends State<AmbassadorPage>
    with TickerProviderStateMixin {
  bool _hasApplied = false;
  bool _isLoading = true; // Start with loading state
  bool _isApproved = false;
  late AnimationController _animationController;

  // Ambassador statistics
  int _activeAmbassadors = 147;
  double _averageEarning = 18500;
  int _completedTasks = 0;
  double _trustScore = 87.5;
  double _totalEarnings = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animationController.forward();
    _checkApplicationStatus();
    _loadAmbassadorStats();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadAmbassadorStats() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _completedTasks = prefs.getInt('ambassador_completed_tasks') ?? 0;
      _totalEarnings = prefs.getDouble('ambassador_earnings') ?? 0.0;
      _trustScore = prefs.getDouble('ambassador_trust_score') ?? 87.5;

      // Dynamic stats based on performance
      if (_completedTasks > 0) {
        _activeAmbassadors = 147 + (_completedTasks * 2);
        _averageEarning = 18500 + (_totalEarnings * 0.1);
      }
    });
  }

  Future<void> _checkApplicationStatus() async {
    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();

      // Check if ambassador data exists (registered)
      final ambassadorDataString = prefs.getString('ambassador_data');
      final hasApplied = prefs.getBool('ambassador_applied') ?? false;
      final isApproved = prefs.getBool('ambassador_approved') ?? false;

      setState(() {
        _hasApplied = hasApplied || (ambassadorDataString != null);
        _isApproved = isApproved || (ambassadorDataString != null);
        _isLoading = false;
      });

      print('✅ Ambassador Status Check:');
      print('  - Has Ambassador Data: ${ambassadorDataString != null}');
      print('  - Has Applied: $hasApplied');
      print('  - Is Approved: $isApproved');
      print('  - Final Status: Applied=$_hasApplied, Approved=$_isApproved');
    } catch (e) {
      print('❌ Error checking ambassador status: $e');
      setState(() {
        _isLoading = false;
        _hasApplied = false;
        _isApproved = false;
      });
    }
  }

  // 🔧 FIXED: Navigate back to homepage (main.dart) properly
  void _navigateBackToHome() {
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => MyApp(
            localizationService:
                Provider.of<LocalizationService>(context, listen: false),
          ),
        ),
        (route) => false, // Remove all previous routes
      );
    }
  }

  void _navigateToDashboard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AmbassadorDashboard(language: widget.language),
      ),
    );
  }

  void _navigateToRegister() {
    print('🚀 Navigating to Ambassador Registration...');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AmbassadorRegisterPage(language: widget.language),
      ),
    ).then((_) {
      // Refresh status when returning from registration
      print('🔄 Refreshing status after returning from registration...');
      _checkApplicationStatus();
    });
  }

  void _navigateToLogin() {
    print('🔐 Navigating to Ambassador Login...');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AmbassadorLoginPage(language: widget.language),
      ),
    ).then((_) {
      // Refresh status when returning from login
      print('🔄 Refreshing status after returning from login...');
      _checkApplicationStatus();
    });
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
              child: Text(
                'Choose Language',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3748)),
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
                      final isSelected =
                          localization.currentLanguage.code == lang.code;

                      final flags = {
                        'en': '🇺🇸',
                        'ml': '🇮🇳',
                        'ta': '🇮🇳',
                        'hi': '🇮🇳',
                        'as': '🇮🇳',
                      };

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
                              color: isSelected
                                  ? const Color(0xFF6B73FF)
                                  : const Color(0xFFBBF0F8),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF6B73FF)
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(flags[lang.code] ?? '🇮🇳',
                                    style: const TextStyle(fontSize: 18)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lang.nativeName,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFF2D3748),
                                        ),
                                      ),
                                      Text(
                                        lang.name,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isSelected
                                              ? Colors.white70
                                              : const Color(0xFF8B93A6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  const Icon(Icons.check_circle,
                                      color: Colors.white, size: 18),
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
        return WillPopScope(
          onWillPop: () async {
            _navigateBackToHome();
            return false; // Prevent default back behavior
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFF8F9FA),
            body: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image:
                      AssetImage('assets/images/Rajagiri_Hospital_Kerala.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withOpacity(0.9),
                      Colors.white.withOpacity(0.95),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      // Mobile-Optimized Header
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap:
                                      _navigateBackToHome, // FIXED NAVIGATION TO HOMEPAGE
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFBBF0F8),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back_ios_rounded,
                                      color: Color(0xFF6B73FF),
                                      size: 18,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Center(
                                    child: Column(
                                      children: [
                                        const Text(
                                          'KERIS Ambassadors',
                                          style: TextStyle(
                                            color: Color(0xFF2D3748),
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Community Healthcare Champions',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _showLanguageSelector(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFBBF0F8),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.language,
                                      color: Color(0xFF6B73FF),
                                      size: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              HealthDetailsPage(
                                                  language: widget.language))),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFBBF0F8),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.account_circle_outlined,
                                      color: Color(0xFF6B73FF),
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            // Ambassador Status
                            if (_isApproved) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFA7F3D0),
                                      Color(0xFFBBF7D0)
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.shield,
                                        color: Color(0xFF059669), size: 16),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Verified Ambassador • Trust: ${_trustScore.toStringAsFixed(0)}/100 • ${_completedTasks} tasks completed',
                                        style: const TextStyle(
                                          color: Color(0xFF047857),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const Icon(Icons.check_circle,
                                        color: Color(0xFF059669), size: 16),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Loading State
                      if (_isLoading)
                        Expanded(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFF6B73FF)),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Checking ambassador status...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        // Main Content
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                // Hero Section - Mobile Optimized
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFBBF0F8)
                                            .withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFBBF0F8),
                                          borderRadius:
                                              BorderRadius.circular(30),
                                        ),
                                        child: const Icon(
                                          Icons.people_outline,
                                          color: Color(0xFF6B73FF),
                                          size: 28,
                                        ),
                                      ),

                                      const SizedBox(height: 16),

                                      const Text(
                                        'What is a KERIS Ambassador?',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2D3748),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),

                                      const SizedBox(height: 12),

                                      const Text(
                                        'Community health champions who help migrant workers access healthcare services, connect them to health camps, and get rewarded for verified social impact.',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF4A5568),
                                          height: 1.4,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),

                                      // Performance metrics (if ambassador)
                                      if (_isApproved &&
                                          _completedTasks > 0) ...[
                                        const SizedBox(height: 16),
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFFBBF0F8),
                                                Color(0xFFE0F7FF)
                                              ],
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  children: [
                                                    Text(
                                                      '₹${_totalEarnings.toStringAsFixed(0)}',
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            Color(0xFF6B73FF),
                                                      ),
                                                    ),
                                                    const Text(
                                                      'Total Earned',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        color:
                                                            Color(0xFF6B73FF),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                  width: 1,
                                                  height: 24,
                                                  color:
                                                      const Color(0xFF6B73FF)),
                                              Expanded(
                                                child: Column(
                                                  children: [
                                                    Text(
                                                      '${_completedTasks}',
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            Color(0xFF6B73FF),
                                                      ),
                                                    ),
                                                    const Text(
                                                      'Tasks Done',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        color:
                                                            Color(0xFF6B73FF),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                  width: 1,
                                                  height: 24,
                                                  color:
                                                      const Color(0xFF6B73FF)),
                                              Expanded(
                                                child: Column(
                                                  children: [
                                                    Text(
                                                      '${_trustScore.toStringAsFixed(0)}%',
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            Color(0xFF6B73FF),
                                                      ),
                                                    ),
                                                    const Text(
                                                      'Trust Score',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                        color:
                                                            Color(0xFF6B73FF),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Action Buttons - FIXED LOGIC
                                _buildActionButtons(localization),

                                const SizedBox(height: 16),

                                // Core Ambassador Tasks - Mobile Optimized
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFBBF0F8)
                                            .withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Expanded(
                                            child: Text(
                                              'Core Ambassador Tasks',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF6B73FF),
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFA7F3D0),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              'Verified Work',
                                              style: TextStyle(
                                                fontSize: 9,
                                                color: Color(0xFF059669),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      _buildTaskItem(
                                          '🏥 Bring migrant workers to health camps',
                                          '₹400 per camp',
                                          true),
                                      _buildTaskItem(
                                          '📋 Help workers register for PM-JAY/AWAZ',
                                          '₹250 per 5 people',
                                          true),
                                      _buildTaskItem(
                                          '📞 Follow-up calls on affected patients',
                                          '₹100 per verified call',
                                          true),
                                      _buildTaskItem(
                                          '🚨 Report health emergencies in community',
                                          '₹200 per verified report',
                                          true),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Statistics - Mobile Layout
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF6B73FF),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF6B73FF)
                                                  .withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              "$_activeAmbassadors",
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Active Ambassadors',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 4),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withOpacity(0.2),
                                                borderRadius:
                                                    BorderRadius.circular(3),
                                              ),
                                              child: const Text(
                                                '+12% this month',
                                                style: TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 8,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFBBF0F8),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFBBF0F8)
                                                  .withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          children: [
                                            Text(
                                              "₹${_averageEarning.toStringAsFixed(0)}",
                                              style: const TextStyle(
                                                color: Color(0xFF6B73FF),
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Average Monthly\nEarning',
                                              style: TextStyle(
                                                color: Color(0xFF6B73FF),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            const SizedBox(height: 4),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 4,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF6B73FF)
                                                    .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(3),
                                              ),
                                              child: const Text(
                                                'Per verified task',
                                                style: TextStyle(
                                                  color: Color(0xFF6B73FF),
                                                  fontSize: 8,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 30),
                              ],
                            ),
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
    );
  }

  // 🎯 FIXED ACTION BUTTONS LOGIC
  Widget _buildActionButtons(LocalizationService localization) {
    if (_isApproved) {
      // User is already registered and approved - show dashboard button
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _navigateToDashboard,
          icon: const Icon(Icons.dashboard, size: 18),
          label: const Text(
            'Open Ambassador Dashboard',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6B73FF),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      );
    } else {
      // User is not registered - show register and login buttons
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _navigateToRegister,
              icon: const Icon(Icons.person_add, size: 18),
              label: const Text(
                'Apply to Become Ambassador',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B73FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  color: Colors.grey[300],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'OR',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8B93A6),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  color: Colors.grey[300],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _navigateToLogin,
              icon: const Icon(Icons.login, size: 16),
              label: const Text(
                'Already an Ambassador? Login',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6B73FF),
                side: const BorderSide(color: Color(0xFF6B73FF), width: 2),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      );
    }
  }

  Widget _buildTaskItem(String text, String amount, bool isVerified) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFBBF0F8),
        borderRadius: BorderRadius.circular(8),
        border: isVerified
            ? Border.all(color: const Color(0xFF059669), width: 1)
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF2D3748),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (isVerified)
            const Icon(Icons.verified, size: 14, color: Color(0xFF059669)),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF6B73FF),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              amount,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
