import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReturnsPage extends StatefulWidget {
  final String language;
  
  const ReturnsPage({super.key, required this.language});

  @override
  State<ReturnsPage> createState() => _ReturnsPageState();
}

class _ReturnsPageState extends State<ReturnsPage> with TickerProviderStateMixin {
  late TabController _tabController;
  
  // Ambassador data
  String _ambassadorName = 'Demo Ambassador';
  String _ambassadorId = 'AMB-KL-001';
  double _totalEarnings = 0.0;
  int _totalTasks = 0;
  int _thisMonthTasks = 0;
  double _thisMonthEarnings = 0.0;
  double _averageTaskEarning = 0.0;
  int _rankPosition = 0;
  
  // Performance data
  List<Map<String, dynamic>> _monthlyPerformance = [];
  List<Map<String, dynamic>> _taskBreakdown = [];
  List<Map<String, dynamic>> _earningsHistory = [];
  List<Map<String, dynamic>> _paymentHistory = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadPerformanceData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPerformanceData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load ambassador basic data
      final ambassadorData = prefs.getString('ambassador_data');
      final userData = prefs.getString('user_data');
      
      if (ambassadorData != null) {
        final data = jsonDecode(ambassadorData);
        setState(() {
          _ambassadorId = data['ambassadorId'] ?? 'AMB-KL-001';
          _ambassadorName = data['fullName'] ?? 'Demo Ambassador';
        });
      }
      
      if (userData != null && _ambassadorName == 'Demo Ambassador') {
        final data = jsonDecode(userData);
        setState(() {
          _ambassadorName = data['fullName'] ?? 'Demo Ambassador';
        });
      }
      
      // Load completed tasks for performance calculation
      final acceptedTasks = prefs.getString('accepted_tasks');
      if (acceptedTasks != null) {
        final tasks = jsonDecode(acceptedTasks) as List;
        final completedTasks = tasks.where((task) => task['status'] == 'completed').toList();
        
        _calculatePerformanceMetrics(completedTasks);
      } else {
        _generateDemoPerformanceData();
      }
      
    } catch (e) {
      print('Error loading performance data: $e');
      _generateDemoPerformanceData();
    }
  }

  void _calculatePerformanceMetrics(List<dynamic> completedTasks) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    
    double totalEarnings = 0.0;
    int thisMonthCount = 0;
    double thisMonthEarnings = 0.0;
    
    List<Map<String, dynamic>> earnings = [];
    
    for (var task in completedTasks) {
      final taskData = task['taskData'] as Map<String, dynamic>;
      final completedDate = DateTime.tryParse(task['enrolledDate'] ?? '');
      
      double taskEarning = 0.0;
      if (task['taskType'] == 'camp') {
        taskEarning = (taskData['paymentPerPerson'] ?? 30) * 5.0; // Assume 5 people per camp
      } else if (task['taskType'] == 'disease') {
        taskEarning = 100.0; // ₹100 per disease follow-up
      }
      
      totalEarnings += taskEarning;
      
      if (completedDate != null && completedDate.isAfter(currentMonth)) {
        thisMonthCount++;
        thisMonthEarnings += taskEarning;
      }
      
      earnings.add({
        'taskName': task['taskName'],
        'amount': taskEarning,
        'date': task['enrolledDate'],
        'type': task['taskType'],
        'status': 'paid',
      });
    }
    
    setState(() {
      _totalEarnings = totalEarnings;
      _totalTasks = completedTasks.length;
      _thisMonthTasks = thisMonthCount;
      _thisMonthEarnings = thisMonthEarnings;
      _averageTaskEarning = _totalTasks > 0 ? _totalEarnings / _totalTasks : 0.0;
      _rankPosition = _calculateRank();
      _earningsHistory = earnings;
    });
    
    _generatePerformanceCharts();
  }

  int _calculateRank() {
    // Simulate ranking based on performance
    if (_totalEarnings > 2000) return 1;
    if (_totalEarnings > 1500) return 2;
    if (_totalEarnings > 1000) return 3;
    if (_totalEarnings > 500) return 5;
    return 10;
  }

  void _generateDemoPerformanceData() {
    setState(() {
      _totalEarnings = 2750.0;
      _totalTasks = 15;
      _thisMonthTasks = 5;
      _thisMonthEarnings = 850.0;
      _averageTaskEarning = 183.33;
      _rankPosition = 2;
      
      _earningsHistory = [
        {
          'taskName': 'Kollam Health Camp',
          'amount': 150.0,
          'date': '2025-09-18',
          'type': 'camp',
          'status': 'paid',
        },
        {
          'taskName': 'Dengue Follow-up Calls',
          'amount': 100.0,
          'date': '2025-09-15',
          'type': 'disease',
          'status': 'paid',
        },
        {
          'taskName': 'Ernakulam Wellness Camp',
          'amount': 180.0,
          'date': '2025-09-12',
          'type': 'camp',
          'status': 'paid',
        },
        {
          'taskName': 'Malaria Follow-up',
          'amount': 100.0,
          'date': '2025-09-10',
          'type': 'disease',
          'status': 'paid',
        },
        {
          'taskName': 'Thiruvananthapuram Camp',
          'amount': 120.0,
          'date': '2025-09-08',
          'type': 'camp',
          'status': 'paid',
        },
      ];
      
      _paymentHistory = [
        {
          'date': '2025-09-18',
          'amount': 430.0,
          'tasks': 3,
          'method': 'UPI',
          'transactionId': 'TXN789123456',
          'status': 'completed',
        },
        {
          'date': '2025-09-10',
          'amount': 320.0,
          'tasks': 2,
          'method': 'Bank Transfer',
          'transactionId': 'TXN789123455',
          'status': 'completed',
        },
        {
          'date': '2025-09-02',
          'amount': 280.0,
          'tasks': 2,
          'method': 'UPI',
          'transactionId': 'TXN789123454',
          'status': 'completed',
        },
      ];
    });
    
    _generatePerformanceCharts();
  }

  void _generatePerformanceCharts() {
    setState(() {
      _monthlyPerformance = [
        {'month': 'May', 'earnings': 450.0, 'tasks': 3},
        {'month': 'Jun', 'earnings': 680.0, 'tasks': 4},
        {'month': 'Jul', 'earnings': 520.0, 'tasks': 3},
        {'month': 'Aug', 'earnings': 750.0, 'tasks': 5},
        {'month': 'Sep', 'earnings': _thisMonthEarnings, 'tasks': _thisMonthTasks},
      ];
      
      _taskBreakdown = [
        {'type': 'Health Camps', 'count': (_totalTasks * 0.6).round(), 'earnings': _totalEarnings * 0.7, 'color': Color(0xFF6B73FF)},
        {'type': 'Disease Follow-ups', 'count': (_totalTasks * 0.4).round(), 'earnings': _totalEarnings * 0.3, 'color': Color(0xFF059669)},
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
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
                // Header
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
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // Back Button
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF059669).withOpacity(0.1),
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
                                color: Color(0xFF059669),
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
                                    'Performance & Returns',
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
                          
                          // Rank Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _rankPosition <= 3 
                                  ? [Color(0xFFFFD700), Color(0xFFFFA500)]
                                  : [Color(0xFF6B73FF), Color(0xFF4A5BFF)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _rankPosition <= 3 ? Icons.emoji_events : Icons.star,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Rank #$_rankPosition',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      // Performance Summary
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF059669), Color(0xFF047857)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    '₹${_totalEarnings.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Total Earned',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(width: 1, height: 30, color: Colors.white30),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    '$_totalTasks',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Tasks Done',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(width: 1, height: 30, color: Colors.white30),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    '₹${_averageTaskEarning.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Avg/Task',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Tab Bar
                Container(
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: const Color(0xFF059669),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    indicatorPadding: const EdgeInsets.all(4),
                    labelColor: Colors.white,
                    unselectedLabelColor: const Color(0xFF8B93A6),
                    labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                    tabs: const [
                      Tab(text: 'Overview'),
                      Tab(text: 'Earnings'),
                      Tab(text: 'Payments'),
                    ],
                  ),
                ),

                // Tab Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOverviewTab(),
                      _buildEarningsTab(),
                      _buildPaymentsTab(),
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

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // This Month Performance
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
                    Icon(Icons.calendar_today, color: Color(0xFF059669), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'This Month Performance',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF059669).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '₹${_thisMonthEarnings.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF059669),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Earned',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF047857),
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
                          color: const Color(0xFF6B73FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$_thisMonthTasks',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6B73FF),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Tasks',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B73FF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Monthly Trend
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
                    Icon(Icons.trending_up, color: Color(0xFF6B73FF), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Monthly Earnings Trend',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                SizedBox(
                  height: 180,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _monthlyPerformance.length,
                    itemBuilder: (context, index) {
                      final month = _monthlyPerformance[index];
                      final maxEarnings = _monthlyPerformance.map((m) => m['earnings'] as double).reduce((a, b) => a > b ? a : b);
                      final barHeight = (month['earnings'] / maxEarnings) * 120;
                      
                      return Container(
                        width: 60,
                        margin: const EdgeInsets.only(right: 16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '₹${(month['earnings'] as double).toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF4A5568),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              width: 24,
                              height: barHeight,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: index == _monthlyPerformance.length - 1
                                    ? [Color(0xFF059669), Color(0xFF10B981)]
                                    : [Color(0xFF6B73FF), Color(0xFF8B8FFF)],
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              month['month'],
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF718096),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Task Breakdown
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
                    Icon(Icons.pie_chart, color: Color(0xFFED8936), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Task Type Breakdown',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                ..._taskBreakdown.map((taskType) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (taskType['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: taskType['color'],
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              taskType['type'],
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2D3748),
                              ),
                            ),
                            Text(
                              '${taskType['count']} tasks completed',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF718096),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${(taskType['earnings'] as double).toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: taskType['color'],
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Earnings Summary
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6B73FF), Color(0xFF4A5BFF)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text(
                  'Total Earnings Breakdown',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'This Month',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          Text(
                            '₹${_thisMonthEarnings.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 30, color: Colors.white30),
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'All Time',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          Text(
                            '₹${_totalEarnings.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 30, color: Colors.white30),
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'Per Task',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          Text(
                            '₹${_averageTaskEarning.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Recent Earnings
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
                    Icon(Icons.history, color: Color(0xFF059669), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Recent Earnings',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                ..._earningsHistory.map((earning) => Container(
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
                          color: earning['type'] == 'camp' 
                            ? const Color(0xFF6B73FF).withOpacity(0.1)
                            : const Color(0xFF059669).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          earning['type'] == 'camp' ? Icons.local_hospital : Icons.phone,
                          color: earning['type'] == 'camp' ? const Color(0xFF6B73FF) : const Color(0xFF059669),
                          size: 16,
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              earning['taskName'],
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2D3748),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              earning['date'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF718096),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${earning['amount'].toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF059669),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'PAID',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Payment Summary
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow( // ✅ FIXED: Changed from BoxShador to BoxShadow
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
                    Icon(Icons.account_balance_wallet, color: Color(0xFF6B73FF), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Payment Summary',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF10B981), Color(0xFF059669)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.white, size: 24),
                            const SizedBox(height: 8),
                            Text(
                              '₹${_totalEarnings.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Total Paid',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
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
                          color: const Color(0xFFF7FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.schedule, color: Color(0xFF718096), size: 24),
                            SizedBox(height: 8),
                            Text(
                              '₹0',
                              style: TextStyle(
                                color: Color(0xFF718096),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Pending',
                              style: TextStyle(
                                color: Color(0xFF718096),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Payment History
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
                    Icon(Icons.receipt_long, color: Color(0xFF059669), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Payment History',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                ..._paymentHistory.map((payment) => Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet,
                              color: Color(0xFF10B981),
                              size: 16,
                            ),
                          ),
                          
                          const SizedBox(width: 12),
                          
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '₹${payment['amount'].toStringAsFixed(0)} for ${payment['tasks']} tasks',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF2D3748),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${payment['date']} • ${payment['method']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF718096),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'COMPLETED',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6FFFA),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.receipt, size: 12, color: Color(0xFF047857)),
                            const SizedBox(width: 6),
                            Text(
                              'Transaction ID: ${payment['transactionId']}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF047857),
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
