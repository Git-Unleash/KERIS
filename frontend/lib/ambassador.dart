import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'ambassadorDash.dart'; // ✅ Import dashboard
import 'healthDetails.dart';
import 'services/localization_service.dart';

class AmbassadorPage extends StatefulWidget {
  final String language;
  const AmbassadorPage({super.key, required this.language});
  @override
  State<AmbassadorPage> createState() => _AmbassadorPageState();
}

class _AmbassadorPageState extends State<AmbassadorPage> with TickerProviderStateMixin {
  bool _hasApplied = false;
  bool _isLoading = false;
  bool _isApproved = false; // ✅ Ambassador approval status
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animationController.forward();
    _checkApplicationStatus();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkApplicationStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _hasApplied = prefs.getBool('ambassador_applied') ?? false;
      _isApproved = prefs.getBool('ambassador_approved') ?? false; // ✅ Check approval status
    });
  }

  Future<void> _setApplicationStatus(bool applied) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ambassador_applied', applied);
    // ✅ Simulate approval after 5 seconds (for demo)
    if (applied) {
      Future.delayed(const Duration(seconds: 5), () async {
        await prefs.setBool('ambassador_approved', true);
        if (mounted) {
          setState(() => _isApproved = true);
          _showApprovalNotification();
        }
      });
    }
    setState(() => _hasApplied = applied);
  }

  // ✅ Show approval notification
  void _showApprovalNotification() {
    final localization = Provider.of<LocalizationService>(context, listen: false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localization.translate('ambassador_congratulationsMessage')),
        backgroundColor: const Color(0xFF6B73FF),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: localization.translate('ambassador_viewDashboardAction'),
          textColor: Colors.white,
          onPressed: () => _navigateToDashboard(),
        ),
      ),
    );
  }

  // ✅ Navigate to Ambassador Dashboard
  void _navigateToDashboard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AmbassadorDashboard(language: widget.language),
      ),
    );
  }

  // ✅ Show language selector - FIXED to use only your 5 languages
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
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Choose Language',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF2D3748)),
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
                      
                      // Flag mapping for your 5 languages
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
          backgroundColor: const Color(0xFFF8F9FA), // ✅ Healthcare background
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
              
              // Gradient Overlay
              Container(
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
              ),
              
              // Content
              SafeArea(
                child: Column(
                  children: [
                    // App Bar
                    Container(
                      padding: const EdgeInsets.all(20),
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
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFBBF0F8), // ✅ Light Blue
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_rounded,
                                color: Color(0xFF6B73FF), // ✅ Primary Blue
                                size: 20,
                              ),
                            ),
                          ),
                          
                          Expanded(
                            child: Center(
                              child: Text(
                                localization.translate('ambassador_title'), // ✅ Dynamic translation
                                style: const TextStyle(
                                  color: Color(0xFF2D3748), // ✅ Dark text
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          
                          // ✅ Language selector button
                          GestureDetector(
                            onTap: () => _showLanguageSelector(context),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFBBF0F8), // ✅ Light Blue
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.language,
                                color: Color(0xFF6B73FF), // ✅ Primary Blue
                                size: 20,
                              ),
                            ),
                          ),
                          
                          const SizedBox(width: 8),
                          
                          // ✅ Profile Icon
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HealthDetailsPage(language: widget.language))),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFBBF0F8), // ✅ Light Blue
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.account_circle_outlined,
                                color: Color(0xFF6B73FF), // ✅ Primary Blue
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Main Content
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            // Hero Section
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFBBF0F8).withOpacity(0.3), // ✅ Light Blue shadow
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFBBF0F8), // ✅ Light Blue
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: const Icon(
                                      Icons.people_outline,
                                      color: Color(0xFF6B73FF), // ✅ Primary Blue
                                      size: 32,
                                    ),
                                  ),
                                  
                                  const SizedBox(height: 16),
                                  
                                  Text(
                                    localization.translate('ambassador_whatIs'), // ✅ Dynamic translation
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D3748), // ✅ Dark text
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  
                                  const SizedBox(height: 12),
                                  
                                  Text(
                                    localization.translate('ambassador_description'), // ✅ Dynamic translation
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF4A5568), // ✅ Light text
                                      height: 1.5,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 20),

                            // ✅ MOVED TO TOP: Dynamic Apply Button
                            SizedBox(
                              width: double.infinity,
                              child: _buildActionButton(localization),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // ✅ Earning Opportunities Section
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFBBF0F8).withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    localization.translate('ambassador_earningOpportunities'), // ✅ Dynamic translation
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF6B73FF), // ✅ Primary Blue
                                    ),
                                  ),
                                  
                                  const SizedBox(height: 16),
                                  
                                  _buildEarningItem(localization.translate('ambassador_earning1')), // ✅ Dynamic
                                  _buildEarningItem(localization.translate('ambassador_earning2')), // ✅ Dynamic
                                  _buildEarningItem(localization.translate('ambassador_earning3')), // ✅ Dynamic
                                  _buildEarningItem(localization.translate('ambassador_earning4')), // ✅ Dynamic
                                ],
                              ),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // Stats Section
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6B73FF), // ✅ Primary Blue
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF6B73FF).withOpacity(0.3),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        const Text(
                                          "23",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          localization.translate('ambassador_activeAmbassadors'), // ✅ Dynamic translation
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                
                                const SizedBox(width: 16),
                                
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFBBF0F8), // ✅ Light Blue
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFBBF0F8).withOpacity(0.3),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      children: [
                                        const Text(
                                          "₹15,240",
                                          style: TextStyle(
                                            color: Color(0xFF6B73FF), // ✅ Primary Blue
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          localization.translate('ambassador_averageMonthlyEarning'), // ✅ Dynamic translation
                                          style: const TextStyle(
                                            color: Color(0xFF6B73FF),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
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
        );
      },
    );
  }

  // ✅ Build earning item
  Widget _buildEarningItem(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFBBF0F8), // ✅ Light Blue
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF2D3748), // ✅ Dark text
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // ✅ Build dynamic action button (now at top) with localization
  Widget _buildActionButton(LocalizationService localization) {
    if (_isApproved) {
      // Approved Ambassador - Show Dashboard Button
      return ElevatedButton.icon(
        onPressed: _navigateToDashboard,
        icon: const Icon(Icons.dashboard, size: 20),
        label: Text(
          localization.translate('ambassador_viewDashboard'), // ✅ Dynamic translation
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } else if (_hasApplied) {
      // Applied but not approved - Show pending status
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFBBF0F8), // ✅ Light Blue
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6B73FF)),
                strokeWidth: 2,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              localization.translate('ambassador_pendingApproval'), // ✅ Dynamic translation
              style: const TextStyle(
                color: Color(0xFF6B73FF), // ✅ Primary Blue
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    } else {
      // Not applied - Show apply button
      return ElevatedButton.icon(
        onPressed: () => _showEligibilityDialog(localization),
        icon: const Icon(Icons.person_add, size: 20),
        label: Text(
          localization.translate('ambassador_applyButton'), // ✅ Dynamic translation
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  // ✅ Show eligibility dialog with localization
  void _showEligibilityDialog(LocalizationService localization) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B73FF), // ✅ Primary Blue
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_user, color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          localization.translate('ambassador_eligibilityTitle'), // ✅ Dynamic translation
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Criteria List
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildCriteriaItem(localization.translate('ambassador_criteriaItem1')), // ✅ Dynamic
                        _buildCriteriaItem(localization.translate('ambassador_criteriaItem2')), // ✅ Dynamic
                        _buildCriteriaItem(localization.translate('ambassador_criteriaItem3')), // ✅ Dynamic
                        _buildCriteriaItem(localization.translate('ambassador_criteriaItem4')), // ✅ Dynamic
                        _buildCriteriaItem(localization.translate('ambassador_criteriaItem5')), // ✅ Dynamic
                        _buildCriteriaItem(localization.translate('ambassador_criteriaItem6')), // ✅ Dynamic
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          localization.translate('ambassador_cancel'), // ✅ Dynamic translation
                          style: const TextStyle(color: Color(0xFF8B93A6)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : () => _submitApplication(localization),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B73FF),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white), strokeWidth: 2))
                            : Text(
                                localization.translate('ambassador_applyNow'), // ✅ Dynamic translation
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCriteriaItem(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFBBF0F8), // ✅ Light Blue
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14, fontWeight: FontWeight.w500), // ✅ Dark text
      ),
    );
  }

  Future<void> _submitApplication(LocalizationService localization) async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate API call
    await _setApplicationStatus(true);
    setState(() => _isLoading = false);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(localization.translate('ambassador_successMessage')), // ✅ Dynamic translation
        backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
