import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'healthDetails.dart';
import 'services/localization_service.dart';

class AmbassadorDashboard extends StatefulWidget {
  final String language;
  const AmbassadorDashboard({super.key, required this.language});
  @override
  State<AmbassadorDashboard> createState() => _AmbassadorDashboardState();
}

class _AmbassadorDashboardState extends State<AmbassadorDashboard> with TickerProviderStateMixin {
  late TabController _tabController;
  
  // ✅ Ambassador Data
  final String ambassadorCode = "AMB-KER-2025-001";
  int totalReferrals = 12;
  double totalEarnings = 3450.0;
  int completedTasks = 8;
  int pendingTasks = 3;

  final List<Map<String, dynamic>> availableTasks = [
    {
      'id': 'TASK001',
      'titleKey': 'ambassadorDashboard_task1Title',
      'descriptionKey': 'ambassadorDashboard_task1Description',
      'reward': 500,
      'deadlineKey': 'ambassadorDashboard_task1Deadline',
      'status': 'available',
      'type': 'survey',
    },
    {
      'id': 'TASK002', 
      'titleKey': 'ambassadorDashboard_task2Title',
      'descriptionKey': 'ambassadorDashboard_task2Description',
      'reward': 300,
      'deadlineKey': 'ambassadorDashboard_task2Deadline',
      'status': 'available',
      'type': 'camp',
    },
    {
      'id': 'TASK003',
      'titleKey': 'ambassadorDashboard_task3Title',
      'descriptionKey': 'ambassadorDashboard_task3Description',
      'reward': 200,
      'deadlineKey': 'ambassadorDashboard_task3Deadline',
      'status': 'assigned',
      'type': 'emergency',
    },
  ];

  final List<Map<String, dynamic>> earningsHistory = [
    {'dateKey': 'ambassadorDashboard_sep15', 'taskKey': 'ambassadorDashboard_referralCodeUsage', 'amount': 250, 'status': 'paid'},
    {'dateKey': 'ambassadorDashboard_sep12', 'taskKey': 'ambassadorDashboard_healthCampSupport', 'amount': 400, 'status': 'paid'},
    {'dateKey': 'ambassadorDashboard_sep10', 'taskKey': 'ambassadorDashboard_communitySurvey', 'amount': 600, 'status': 'paid'},
    {'dateKey': 'ambassadorDashboard_sep08', 'taskKey': 'ambassadorDashboard_emergencyReporting', 'amount': 150, 'status': 'pending'},
    {'dateKey': 'ambassadorDashboard_sep05', 'taskKey': 'ambassadorDashboard_referralCodeUsage', 'amount': 200, 'status': 'paid'},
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
                                color: const Color(0xFFBBF0F8),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2))],
                              ),
                              child: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF6B73FF), size: 20),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                localization.translate('ambassadorDashboard_title'),
                                style: const TextStyle(color: Color(0xFF2D3748), fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          // ✅ Language selector button
                          GestureDetector(
                            onTap: () => _showLanguageSelector(context),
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
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HealthDetailsPage(language: widget.language))),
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

                    // Stats Overview
                    Container(
                      margin: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          _buildStatCard("₹${totalEarnings.toStringAsFixed(0)}", localization.translate('ambassadorDashboard_totalEarnings'), const Color(0xFF6B73FF)),
                          const SizedBox(width: 12),
                          _buildStatCard("$completedTasks", localization.translate('ambassadorDashboard_completedTasks'), const Color(0xFFBBF0F8)),
                          const SizedBox(width: 12),
                          _buildStatCard("$totalReferrals", localization.translate('ambassadorDashboard_referralsStatCard'), const Color(0xFF6B73FF)),
                        ],
                      ),
                    ),

                    // Tab Controller
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: const Color(0xFF6B73FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        indicatorPadding: const EdgeInsets.all(4),
                        labelColor: Colors.white,
                        unselectedLabelColor: const Color(0xFF8B93A6),
                        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
                        tabs: [
                          Tab(text: localization.translate('ambassadorDashboard_overview')),
                          Tab(text: localization.translate('ambassadorDashboard_tasks')),
                          Tab(text: localization.translate('ambassadorDashboard_earnings')),
                          Tab(text: localization.translate('ambassadorDashboard_referrals')),
                        ],
                      ),
                    ),

                    // Tab Content
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildOverviewTab(localization),
                          _buildTasksTab(localization),
                          _buildEarningsTab(localization),
                          _buildReferralsTab(localization),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color == const Color(0xFF6B73FF) ? color : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color == const Color(0xFF6B73FF) ? Colors.white : const Color(0xFF6B73FF),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color == const Color(0xFF6B73FF) ? Colors.white : const Color(0xFF8B93A6),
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
  Widget _buildOverviewTab(LocalizationService localization) {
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
              boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                Text(
                  localization.translate('ambassadorDashboard_yourReferralCode'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBBF0F8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ambassadorCode,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF6B73FF)),
                      ),
                      GestureDetector(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: ambassadorCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("${localization.translate('ambassadorDashboard_copyCodeMessage')} $ambassadorCode"),
                              backgroundColor: const Color(0xFF6B73FF),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6B73FF),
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
                  localization.translate('ambassadorDashboard_shareCodeMessage'),
                  style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6)),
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
                  localization.translate('ambassadorDashboard_recentActivities'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)),
                ),
                const SizedBox(height: 16),
                _buildActivityItem(localization.translate('ambassadorDashboard_surveyCompleted'), localization.translate('ambassadorDashboard_surveyEarned'), localization.translate('ambassadorDashboard_sep15')),
                _buildActivityItem(localization.translate('ambassadorDashboard_newReferrals'), localization.translate('ambassadorDashboard_referralEarned'), localization.translate('ambassadorDashboard_sep12')),
                _buildActivityItem(localization.translate('ambassadorDashboard_campAssistance'), localization.translate('ambassadorDashboard_campEarned'), localization.translate('ambassadorDashboard_sep10')),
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
        color: const Color(0xFFBBF0F8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF2D3748))),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF4A5568))),
              ],
            ),
          ),
          Text(date, style: const TextStyle(fontSize: 11, color: Color(0xFF8B93A6))),
        ],
      ),
    );
  }

  // ✅ Tasks Tab
  Widget _buildTasksTab(LocalizationService localization) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localization.translate('ambassadorDashboard_availableTasks'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)),
          ),
          const SizedBox(height: 16),
          ...availableTasks.map((task) => _buildTaskCard(task, localization)).toList(),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task, LocalizationService localization) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: task['status'] == 'available' ? const Color(0xFFBBF0F8) : const Color(0xFF6B73FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  task['status'].toString().toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: task['status'] == 'available' ? const Color(0xFF6B73FF) : Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                "₹${task['reward']}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF6B73FF)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            localization.translate(task['titleKey']),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)),
          ),
          const SizedBox(height: 8),
          Text(
            localization.translate(task['descriptionKey']),
            style: const TextStyle(fontSize: 14, color: Color(0xFF4A5568)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.access_time, color: const Color(0xFF8B93A6), size: 14),
              const SizedBox(width: 4),
              Text(
                "${localization.translate('ambassadorDashboard_deadlineLabel')} ${localization.translate(task['deadlineKey'])}",
                style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6)),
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
                    content: Text("${localization.translate('ambassadorDashboard_taskAcceptedMessage')} ${localization.translate(task['titleKey'])}"),
                    backgroundColor: const Color(0xFF6B73FF),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B73FF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                task['status'] == 'assigned'
                    ? localization.translate('ambassadorDashboard_submitReport')
                    : localization.translate('ambassadorDashboard_acceptTask'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Earnings Tab
  Widget _buildEarningsTab(LocalizationService localization) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localization.translate('ambassadorDashboard_earningsHistory'),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)),
          ),
          const SizedBox(height: 16),
          ...earningsHistory.map((earning) => _buildEarningCard(earning, localization)).toList(),
        ],
      ),
    );
  }

  Widget _buildEarningCard(Map<String, dynamic> earning, LocalizationService localization) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: earning['status'] == 'paid' ? const Color(0xFFBBF0F8) : const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              earning['status'] == 'paid' ? Icons.check_circle : Icons.schedule,
              color: earning['status'] == 'paid' ? const Color(0xFF6B73FF) : const Color(0xFF8B93A6),
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(localization.translate(earning['taskKey']), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF2D3748))),
                Text(localization.translate(earning['dateKey']), style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6))),
              ],
            ),
          ),
          Text(
            "₹${earning['amount']}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF6B73FF)),
          ),
        ],
      ),
    );
  }

  // ✅ Referrals Tab
  Widget _buildReferralsTab(LocalizationService localization) {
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
              boxShadow: [BoxShadow(color: const Color(0xFFBBF0F8).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                Text(
                  localization.translate('ambassadorDashboard_referralProgram'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)),
                ),
                const SizedBox(height: 16),
                Text(
                  "${localization.translate('ambassadorDashboard_yourCode')} $ambassadorCode",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF6B73FF)),
                ),
                const SizedBox(height: 12),
                Text(
                  "${localization.translate('ambassadorDashboard_totalReferralsLabel')} $totalReferrals",
                  style: const TextStyle(fontSize: 14, color: Color(0xFF4A5568)),
                ),
                Text(
                  "${localization.translate('ambassadorDashboard_earnedFromReferrals')} ₹${(totalReferrals * 50).toStringAsFixed(0)}",
                  style: const TextStyle(fontSize: 14, color: Color(0xFF4A5568)),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBBF0F8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    localization.translate('ambassadorDashboard_referralTip'),
                    style: const TextStyle(fontSize: 12, color: Color(0xFF2D3748)),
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
