import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ambassadorDash.dart'; // ✅ Import dashboard
import 'healthDetails.dart';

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('🎉 Congratulations! You are now approved as a Health Ambassador!'),
        backgroundColor: const Color(0xFF6B73FF),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'View Dashboard',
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

  @override
  Widget build(BuildContext context) {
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
                            'Health Ambassador', // ✅ English only
                            style: const TextStyle(
                              color: Color(0xFF2D3748), // ✅ Dark text
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      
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
                                'What is a Health Ambassador?', // ✅ English only
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D3748), // ✅ Dark text
                                ),
                                textAlign: TextAlign.center,
                              ),
                              
                              const SizedBox(height: 12),
                              
                              Text(
                                'Health Ambassadors are community leaders who help improve healthcare services for migrant workers. Earn rewards for your valuable community service.', // ✅ English only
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
                          child: _buildActionButton(),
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
                                'Earning Opportunities', // ✅ English only
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6B73FF), // ✅ Primary Blue
                                ),
                              ),
                              
                              const SizedBox(height: 16),
                              
                              _buildEarningItem('💰 Referral Code - ₹50 per person'), // ✅ English only
                              _buildEarningItem('🏥 Health Camp Support - ₹200-500'), // ✅ English only
                              _buildEarningItem('📋 Community Survey - ₹300-800'), // ✅ English only
                              _buildEarningItem('🚨 Emergency Reporting - ₹100-300'), // ✅ English only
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
                                    const Text(
                                      "Active Ambassadors", // ✅ English only
                                      style: TextStyle(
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
                                    const Text(
                                      "Average Monthly Earning", // ✅ English only
                                      style: TextStyle(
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

  // ✅ Build dynamic action button (now at top)
  Widget _buildActionButton() {
    if (_isApproved) {
      // Approved Ambassador - Show Dashboard Button
      return ElevatedButton.icon(
        onPressed: _navigateToDashboard,
        icon: const Icon(Icons.dashboard, size: 20),
        label: const Text(
          'View Dashboard', // ✅ English only
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
            const Text(
              'Approval Pending...', // ✅ English only
              style: TextStyle(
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
        onPressed: _showEligibilityDialog,
        icon: const Icon(Icons.person_add, size: 20),
        label: const Text(
          'Apply to Become Ambassador', // ✅ English only
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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

  // ✅ Show eligibility dialog (English only)
  void _showEligibilityDialog() {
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
                      const Expanded(
                        child: Text(
                          'Eligibility Criteria', // ✅ English only
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
                        _buildCriteriaItem("• Migrant worker (3+ years experience)"), // ✅ English only
                        _buildCriteriaItem("• Resident in Kerala for 2+ years"), // ✅ English only
                        _buildCriteriaItem("• Basic health knowledge"), // ✅ English only
                        _buildCriteriaItem("• Community respected image"), // ✅ English only
                        _buildCriteriaItem("• Local language communication"), // ✅ English only
                        _buildCriteriaItem("• Age: 18-55 years"), // ✅ English only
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
                        child: const Text('Cancel', style: TextStyle(color: Color(0xFF8B93A6))), // ✅ English only
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitApplication,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B73FF),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white), strokeWidth: 2))
                            : const Text('Apply Now', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)), // ✅ English only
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

  Future<void> _submitApplication() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate API call
    await _setApplicationStatus(true);
    setState(() => _isLoading = false);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your application has been submitted successfully! Check for approval in 24-48 hours.'), // ✅ English only
        backgroundColor: Color(0xFF6B73FF), // ✅ Primary Blue
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 4),
      ),
    );
  }
}
