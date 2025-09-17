import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'healthDetails.dart';

class AmbassadorDashboard extends StatefulWidget {
  final String language;
  const AmbassadorDashboard({super.key, required this.language});
  @override
  State<AmbassadorDashboard> createState() => _AmbassadorDashboardState();
}

class _AmbassadorDashboardState extends State<AmbassadorDashboard> with TickerProviderStateMixin {
  late TabController _tabController;
  
  // ✅ Ambassador Data
  final String ambassadorCode = "AMB-KER-2025-001"; // Unique referral code
  int totalReferrals = 12;
  double totalEarnings = 3450.0;
  int completedTasks = 8;
  int pendingTasks = 3;

  final List<Map<String, dynamic>> availableTasks = [
    {
      'id': 'TASK001',
      'title': 'Community Health Survey - Perumbavoor',
      'description': 'Conduct health survey of 50 migrant families',
      'reward': 500,
      'deadline': 'September 25, 2025',
      'status': 'available',
      'type': 'survey',
    },
    {
      'id': 'TASK002', 
      'title': 'Camp Assistance - Kochi Medical',
      'description': 'Help organize health camp and guide patients',
      'reward': 300,
      'deadline': 'September 22, 2025',
      'status': 'available',
      'type': 'camp',
    },
    {
      'id': 'TASK003',
      'title': 'Emergency Case Report - Ernakulam',
      'description': 'Report and follow up on emergency health case',
      'reward': 200,
      'deadline': 'September 20, 2025', 
      'status': 'assigned',
      'type': 'emergency',
    },
  ];

  final List<Map<String, dynamic>> earningsHistory = [
    {'date': 'Sep 15, 2025', 'task': 'Referral Code Usage', 'amount': 250, 'status': 'paid'},
    {'date': 'Sep 12, 2025', 'task': 'Health Camp Support', 'amount': 400, 'status': 'paid'},
    {'date': 'Sep 10, 2025', 'task': 'Community Survey', 'amount': 600, 'status': 'paid'},
    {'date': 'Sep 08, 2025', 'task': 'Emergency Reporting', 'amount': 150, 'status': 'pending'},
    {'date': 'Sep 05, 2025', 'task': 'Referral Code Usage', 'amount': 200, 'status': 'paid'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // ✅ Healthcare background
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
                // App Bar
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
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
                            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                          ),
                          child: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF6B73FF), size: 20), // ✅ Primary Blue
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            "Ambassador Dashboard", // ✅ English only
                            style: const TextStyle(color: Color(0xFF2D3748), fontSize: 18, fontWeight: FontWeight.bold), // ✅ Dark text
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HealthDetailsPage(language: widget.language))),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFBBF0F8), // ✅ Light Blue  
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                          ),
                          child: const Icon(Icons.account_circle_outlined, color: Color(0xFF6B73FF), size: 20), // ✅ Primary Blue
                        ),
                      ),
                    ],
                  ),
                ),

                // Stats Overview
                Container(
                  margin: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      _buildStatCard("₹${totalEarnings.toStringAsFixed(0)}", "Total Earnings", const Color(0xFF6B73FF)), // ✅ English
                      const SizedBox(width: 12),
                      _buildStatCard("$completedTasks", "Completed Tasks", const Color(0xFFBBF0F8)), // ✅ English
                      const SizedBox(width: 12),
                      _buildStatCard("$totalReferrals", "Referrals", const Color(0xFF6B73FF)), // ✅ English
                    ],
                  ),
                ),

                // Tab Controller
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))], // ✅ Light Blue shadow
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: const Color(0xFF6B73FF), // ✅ Primary Blue
                      borderRadius: BorderRadius.circular(8),
                    ),
                    indicatorPadding: const EdgeInsets.all(4),
                    labelColor: Colors.white,
                    unselectedLabelColor: const Color(0xFF8B93A6), // ✅ Medium text
                    labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
                    tabs: [
                      Tab(text: "Overview"), // ✅ English only
                      Tab(text: "Tasks"), // ✅ English only
                      Tab(text: "Earnings"), // ✅ English only
                      Tab(text: "Referrals"), // ✅ English only
                    ],
                  ),
                ),

                // Tab Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(),
                      _buildTasksTab(),
                      _buildEarningsTab(),
                      _buildReferralsTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color == const Color(0xFF6B73FF) ? color : Colors.white, // ✅ Conditional coloring
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color == const Color(0xFF6B73FF) ? Colors.white : const Color(0xFF6B73FF), // ✅ Conditional text color
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color == const Color(0xFF6B73FF) ? Colors.white : const Color(0xFF8B93A6), // ✅ Conditional text color
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Overview Tab
  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Referral Code Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))], // ✅ Light Blue shadow
            ),
            child: Column(
              children: [
                Text(
                  "Your Referral Code", // ✅ English only
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBBF0F8), // ✅ Light Blue
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ambassadorCode,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF6B73FF)), // ✅ Primary Blue
                      ),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: ambassadorCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Code Copied - $ambassadorCode"), // ✅ English only
                              backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6B73FF), // ✅ Primary Blue
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(Icons.copy, color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Share this code with migrants. You earn ₹50 for every 5 people who register!", // ✅ English only
                  style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6)), // ✅ Medium text
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Recent Activities
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Recent Activities", // ✅ English only
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
                ),
                const SizedBox(height: 16),
                _buildActivityItem("📋 Survey completed", "₹500 earned", "Sep 15"),
                _buildActivityItem("👥 5 new referrals", "₹250 earned", "Sep 12"),
                _buildActivityItem("🏥 Camp assistance", "₹300 earned", "Sep 10"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String title, String subtitle, String date) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFBBF0F8), // ✅ Light Blue
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF2D3748))), // ✅ Dark text
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF4A5568))), // ✅ Light text
              ],
            ),
          ),
          Text(date, style: const TextStyle(fontSize: 11, color: Color(0xFF8B93A6))), // ✅ Medium text
        ],
      ),
    );
  }

  // ✅ Tasks Tab
  Widget _buildTasksTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Available Tasks", // ✅ English only
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
          ),
          const SizedBox(height: 16),
          ...availableTasks.map((task) => _buildTaskCard(task)).toList(),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))], // ✅ Light Blue shadow
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: task['status'] == 'available' ? const Color(0xFFBBF0F8) : const Color(0xFF6B73FF), // ✅ Status colors
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  task['status'].toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: task['status'] == 'available' ? const Color(0xFF6B73FF) : Colors.white, // ✅ Conditional text color
                  ),
                ),
              ),
              const Spacer(),
              Text(
                "₹${task['reward']}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF6B73FF)), // ✅ Primary Blue
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            task['title'],
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
          ),
          const SizedBox(height: 8),
          Text(
            task['description'],
            style: const TextStyle(fontSize: 14, color: Color(0xFF4A5568)), // ✅ Light text
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.access_time, color: const Color(0xFF8B93A6), size: 14), // ✅ Medium text color
              const SizedBox(width: 4),
              Text(
                "Deadline: ${task['deadline']}",
                style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6)), // ✅ Medium text
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Task accepted: ${task['title']}"),
                    backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                task['status'] == 'assigned' ? "Submit Report" : "Accept Task", // ✅ English only
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Earnings Tab
  Widget _buildEarningsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Earnings History", // ✅ English only
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
          ),
          const SizedBox(height: 16),
          ...earningsHistory.map((earning) => _buildEarningCard(earning)).toList(),
        ],
      ),
    );
  }

  Widget _buildEarningCard(Map<String, dynamic> earning) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))], // ✅ Light Blue shadow
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: earning['status'] == 'paid' ? const Color(0xFFBBF0F8) : const Color(0xFFF8F9FA), // ✅ Status colors
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              earning['status'] == 'paid' ? Icons.check_circle : Icons.schedule,
              color: earning['status'] == 'paid' ? const Color(0xFF6B73FF) : const Color(0xFF8B93A6), // ✅ Status icon colors
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(earning['task'], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF2D3748))), // ✅ Dark text
                Text(earning['date'], style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6))), // ✅ Medium text
              ],
            ),
          ),
          Text(
            "₹${earning['amount']}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF6B73FF)), // ✅ Primary Blue
          ),
        ],
      ),
    );
  }

  // ✅ Referrals Tab
  Widget _buildReferralsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))], // ✅ Light Blue shadow
            ),
            child: Column(
              children: [
                Text(
                  "Referral Program", // ✅ English only
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
                ),
                const SizedBox(height: 16),
                Text(
                  "Your Code: $ambassadorCode", // ✅ English only
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF6B73FF)), // ✅ Primary Blue
                ),
                const SizedBox(height: 12),
                Text(
                  "Total Referrals: $totalReferrals", // ✅ English only
                  style: const TextStyle(fontSize: 14, color: Color(0xFF4A5568)), // ✅ Light text
                ),
                Text(
                  "Earned from Referrals: ₹${(totalReferrals * 50).toStringAsFixed(0)}", // ✅ English only
                  style: const TextStyle(fontSize: 14, color: Color(0xFF4A5568)), // ✅ Light text
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBBF0F8), // ✅ Light Blue
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    "💡 Share your code when migrants install KERIS app. Earn ₹50 for every 5 successful registrations!", // ✅ English only
                    style: TextStyle(fontSize: 12, color: Color(0xFF2D3748)), // ✅ Dark text
                    textAlign: TextAlign.center,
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
