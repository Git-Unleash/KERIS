import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ambassador.dart';
import 'tasks.dart';
import 'returns.dart';
import 'referrals.dart';
import 'healthDetails.dart';

class AmbassadorDashboard extends StatefulWidget {
  final String language;
  const AmbassadorDashboard({super.key, required this.language});
  
  @override
  State<AmbassadorDashboard> createState() => _AmbassadorDashboardState();
}

class _AmbassadorDashboardState extends State<AmbassadorDashboard> {
  // Ambassador data
  String _ambassadorCode = 'AMB-KL-001';
  String _ambassadorName = 'Demo Ambassador';
  int _completedTasks = 0;
  double _totalEarnings = 0.0;
  List<Map<String, dynamic>> _completedTaskHistory = [];

  @override
  void initState() {
    super.initState();
    _loadAmbassadorData();
  }

  Future<void> _loadAmbassadorData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load ambassador data
      final ambassadorDataString = prefs.getString('ambassador_data');
      if (ambassadorDataString != null) {
        final ambassadorData = jsonDecode(ambassadorDataString);
        setState(() {
          _ambassadorCode = ambassadorData['ambassadorId'] ?? 'AMB-KL-001';
          _ambassadorName = ambassadorData['fullName'] ?? 'Demo Ambassador';
        });
      }
      
      // Load user data for name fallback
      final userDataString = prefs.getString('user_data');
      if (userDataString != null && _ambassadorName == 'Demo Ambassador') {
        final userData = jsonDecode(userDataString);
        setState(() {
          _ambassadorName = userData['fullName'] ?? 'Demo Ambassador';
        });
      }
      
      // Load completed tasks and calculate earnings
      final acceptedTasksString = prefs.getString('accepted_tasks');
      if (acceptedTasksString != null) {
        final acceptedTasks = jsonDecode(acceptedTasksString) as List;
        final completed = acceptedTasks.where((task) => task['status'] == 'completed').toList();
        
        setState(() {
          _completedTasks = completed.length;
          _completedTaskHistory = completed.cast<Map<String, dynamic>>();
          
          // Calculate total earnings based on task types
          _totalEarnings = completed.fold(0.0, (sum, task) {
            final taskData = task['taskData'] as Map<String, dynamic>;
            if (task['taskType'] == 'camp') {
              return sum + (taskData['paymentPerPerson'] ?? 30) * 5.0; // Assume 5 people per camp
            } else if (task['taskType'] == 'disease') {
              return sum + 100.0; // ₹100 per disease follow-up task
            }
            return sum;
          });
        });
      }
      
      // Add some demo completed tasks if none exist
      if (_completedTaskHistory.isEmpty) {
        _addDemoCompletedTasks();
      }
      
    } catch (e) {
      print('❌ Error loading ambassador data: $e');
      _addDemoCompletedTasks();
    }
  }

  void _addDemoCompletedTasks() {
    setState(() {
      _completedTaskHistory = [
        {
          'taskName': 'Kollam Health Camp',
          'completedDate': '2025-09-15',
          'earnings': 150.0,
          'taskType': 'camp',
          'peopleHelped': 5,
        },
        {
          'taskName': 'Dengue Follow-up Calls',
          'completedDate': '2025-09-12',
          'earnings': 100.0,
          'taskType': 'disease',
          'callsCompleted': 5,
        },
        {
          'taskName': 'Thiruvananthapuram Medical Camp',
          'completedDate': '2025-09-08',
          'earnings': 180.0,
          'taskType': 'camp',
          'peopleHelped': 6,
        },
      ];
      _completedTasks = _completedTaskHistory.length;
      _totalEarnings = _completedTaskHistory.fold(0.0, (sum, task) => sum + (task['earnings'] ?? 0.0));
    });
  }

  // Navigate back to ambassador page properly
  void _navigateBackToAmbassador() {
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AmbassadorPage(language: widget.language),
        ),
      );
    }
  }

  void _copyReferralCode() {
    Clipboard.setData(ClipboardData(text: _ambassadorCode));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text('Code copied: $_ambassadorCode'),
          ],
        ),
        backgroundColor: const Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _navigateBackToAmbassador();
        return false;
      },
      child: Scaffold(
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
                colors: [
                  Colors.white.withOpacity(0.9),
                  Colors.white.withOpacity(0.95),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Clean Header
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
                        // Back Button
                        GestureDetector(
                          onTap: _navigateBackToAmbassador,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFBBF0F8),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_rounded,
                              color: Color(0xFF6B73FF),
                              size: 20,
                            ),
                          ),
                        ),
                        
                        // Title
                        Expanded(
                          child: Center(
                            child: Column(
                              children: [
                                const Text(
                                  'Ambassador Dashboard',
                                  style: TextStyle(
                                    color: Color(0xFF2D3748),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _ambassadorName,
                                  style: const TextStyle(
                                    color: Color(0xFF8B93A6),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        // Profile Button
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HealthDetailsPage(language: widget.language),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFBBF0F8),
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.account_circle_outlined,
                              color: Color(0xFF6B73FF),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Quick Stats
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        '₹${_totalEarnings.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF6B73FF),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Total Earned',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF8B93A6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: const Color(0xFFE2E8F0),
                                ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      Text(
                                        '$_completedTasks',
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF6B73FF),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      const Text(
                                        'Tasks Done',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF8B93A6),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 24),

                          // Main Action Buttons
                          Row(
                            children: [
                              Expanded(
                                child: _buildActionButton(
                                  'Tasks',
                                  Icons.assignment,
                                  const Color(0xFF6B73FF),
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => TasksPage(language: widget.language),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildActionButton(
                                  'Returns',
                                  Icons.receipt_long,
                                  const Color(0xFF059669),
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ReturnsPage(language: widget.language),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildActionButton(
                                  'Referrals',
                                  Icons.people,
                                  const Color(0xFFED8936),
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => ReferralsPage(language: widget.language),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 24),

                          // Referral Code Section
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.qr_code, color: Color(0xFF6B73FF), size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Your Referral Code',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2D3748),
                                      ),
                                    ),
                                  ],
                                ),
                                
                                const SizedBox(height: 16),
                                
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFE6FFFA), Color(0xFFBBF7D0)],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _ambassadorCode,
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF059669),
                                                letterSpacing: 1.2,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Share this code to refer people',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF047857),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: _copyReferralCode,
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF059669),
                                            borderRadius: BorderRadius.circular(8),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Colors.black12,
                                                blurRadius: 4,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.copy,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 24),

                          // Completed Tasks History
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.history, color: Color(0xFF6B73FF), size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Recent Completed Tasks',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2D3748),
                                      ),
                                    ),
                                  ],
                                ),
                                
                                const SizedBox(height: 16),
                                
                                if (_completedTaskHistory.isEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF7FAFC),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Center(
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.assignment_outlined,
                                            size: 32,
                                            color: Color(0xFF8B93A6),
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            'No completed tasks yet',
                                            style: TextStyle(
                                              color: Color(0xFF8B93A6),
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  ..._completedTaskHistory.map((task) => _buildTaskHistoryCard(task)).toList(),
                              ],
                            ),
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
  }

  Widget _buildActionButton(String title, IconData icon, Color color, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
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
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskHistoryCard(Map<String, dynamic> task) {
    final isHealthCamp = task['taskType'] == 'camp';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF059669).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isHealthCamp ? Icons.local_hospital : Icons.phone,
              color: const Color(0xFF059669),
              size: 18,
            ),
          ),
          
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task['taskName'],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '📅 ${task['completedDate']}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF718096),
                  ),
                ),
                if (isHealthCamp)
                  Text(
                    '👥 ${task['peopleHelped']} people helped',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF718096),
                    ),
                  )
                else
                  Text(
                    '📞 ${task['callsCompleted']} calls completed',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF718096),
                    ),
                  ),
              ],
            ),
          ),
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF059669),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '₹${task['earnings'].toStringAsFixed(0)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 🚨 ONLY THE ReturnsPage PLACEHOLDER CLASS WAS REMOVED
// ✅ Everything else remains EXACTLY THE SAME

class ReferralsPage extends StatelessWidget {
  final String language;
  const ReferralsPage({super.key, required this.language});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFED8936),
        elevation: 0,
        title: const Text(
          'Referrals',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people,
              size: 64,
              color: Color(0xFFED8936),
            ),
            SizedBox(height: 16),
            Text(
              'Referrals Page',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Coming Soon',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF718096),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
