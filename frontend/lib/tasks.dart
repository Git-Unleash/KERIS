import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TasksPage extends StatefulWidget {
  final String language;
  
  const TasksPage({super.key, required this.language});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> with TickerProviderStateMixin {
  late TabController _tabController;
  
  // Ambassador data (auto-filled from signup)
  String _ambassadorName = '';
  String _ambassadorPhone = '';
  String _ambassadorId = '';
  
  // Selected task for acceptance
  Map<String, dynamic>? _selectedTask;
  String? _selectedTaskType;
  
  // Form data for task acceptance
  final _formKey = GlobalKey<FormState>();
  String? _selectedDistrict;
  
  // Available districts from the admin data
  final List<String> _availableDistricts = [
    'Kollam',
    'Thiruvananthapuram', 
    'Ernakulam'
  ];

  // Mock data - Available Tasks (from admin AvailableTask.jsx)
  final List<Map<String, dynamic>> _availableCamps = [
    {
      'id': 'CAMP-001',
      'name': 'Kollam Health Camp',
      'location': 'Government Higher Secondary School, Chinnakada, Kollam',
      'startDate': '2025-09-20',
      'endDate': '2025-09-22',
      'startTime': '09:00 AM',
      'endTime': '05:00 PM',
      'services': ['General Checkup', 'Blood Test', 'Vaccination'],
      'targetParticipants': 200,
      'paymentPerPerson': 30,
      'district': 'Kollam',
      'coordinator': 'Dr. Priya Nair',
      'coordinatorPhone': '+91-9876543210',
      'requirements': ['Bring valid ID proof', 'Fasting required for blood test', 'Wear mask and maintain distance'],
      'specialInstructions': 'Help promote this camp in construction sites and residential areas. For each person you successfully bring to the camp, you will receive ₹30.',
      'type': 'camp'
    },
    {
      'id': 'CAMP-002',
      'name': 'Thiruvananthapuram Medical Camp',
      'location': 'Community Hall, Pattom, Thiruvananthapuram',
      'startDate': '2025-09-25',
      'endDate': '2025-09-27',
      'startTime': '08:30 AM',
      'endTime': '04:30 PM',
      'services': ['Health Screening', 'Diabetes Check', 'Eye Test'],
      'targetParticipants': 150,
      'paymentPerPerson': 30,
      'district': 'Thiruvananthapuram',
      'coordinator': 'Dr. Rajesh Kumar',
      'coordinatorPhone': '+91-9876543211',
      'requirements': ['Carry previous medical reports if any', 'Bring reading glasses for eye test'],
      'specialInstructions': 'Focus on migrant workers in nearby industrial areas. Payment of ₹30 per person will be made after camp completion.',
      'type': 'camp'
    },
    {
      'id': 'CAMP-003',
      'name': 'Ernakulam Wellness Camp',
      'location': 'Ernakulam Public Library Hall, MG Road',
      'startDate': '2025-09-28',
      'endDate': '2025-09-30',
      'startTime': '09:30 AM',
      'endTime': '05:30 PM',
      'services': ['General Checkup', 'Mental Health', 'Nutrition Counseling'],
      'targetParticipants': 300,
      'paymentPerPerson': 30,
      'district': 'Ernakulam',
      'coordinator': 'Dr. Sunitha Menon',
      'coordinatorPhone': '+91-9876543212',
      'requirements': ['Fill registration form completely', 'Carry water bottle'],
      'specialInstructions': 'Target migrant workers from construction sites and factories. Ensure they understand all services are free.',
      'type': 'camp'
    }
  ];

  final List<Map<String, dynamic>> _availableDiseaseTasks = [
    {
      'id': 'TASK-001',
      'diseaseName': 'Dengue Fever',
      'description': 'Follow-up with patients who were treated for Dengue fever in the last month to check their recovery status',
      'priority': 'High',
      'paymentInfo': '₹20 for completing 5 calls',
      'district': 'Kollam',
      'callScript': 'Hello, this is from KERIS Health System. We are following up on your dengue treatment. How are you feeling now? Any fever, headache, or other symptoms?',
      'reportingInstructions': 'Report the number of people who have fully recovered, partially recovered, or still have symptoms.',
      'affectedPeople': [
        {'name': 'Rajesh Kumar', 'phone': '+91-9876543210', 'location': 'Kollam', 'reportedDate': '2025-08-15', 'age': 32, 'address': 'TC 25/1456, Chinnakada, Kollam'},
        {'name': 'Priya Nair', 'phone': '+91-9876543211', 'location': 'Kollam', 'reportedDate': '2025-08-18', 'age': 28, 'address': 'House No. 42, Asramam, Kollam'},
        {'name': 'Suresh Pillai', 'phone': '+91-9876543212', 'location': 'Kollam', 'reportedDate': '2025-08-20', 'age': 45, 'address': 'Flat 3B, Sakthikulangara, Kollam'},
        {'name': 'Meera Devi', 'phone': '+91-9876543213', 'location': 'Kollam', 'reportedDate': '2025-08-22', 'age': 35, 'address': 'Vila 12, Mundakkal, Kollam'},
        {'name': 'Arun Jose', 'phone': '+91-9876543222', 'location': 'Kollam', 'reportedDate': '2025-08-25', 'age': 29, 'address': 'TC 15/245, Karunagappally, Kollam'}
      ],
      'type': 'disease'
    },
    {
      'id': 'TASK-002',
      'diseaseName': 'Malaria',
      'description': 'Contact patients who received malaria treatment to verify complete recovery and check for any complications',
      'priority': 'Medium',
      'paymentInfo': '₹20 for completing 5 calls',
      'district': 'Thiruvananthapuram',
      'callScript': 'Hello, this is KERIS Health follow-up. We want to check your recovery from malaria treatment. Are you completely free from fever and chills?',
      'reportingInstructions': 'Document recovery status and any ongoing symptoms. Report if medical attention is still needed.',
      'affectedPeople': [
        {'name': 'Anil Jose', 'phone': '+91-9876543214', 'location': 'Thiruvananthapuram', 'reportedDate': '2025-08-10', 'age': 38, 'address': 'TC 45/2341, Pattom, Thiruvananthapuram'},
        {'name': 'Latha Kumari', 'phone': '+91-9876543215', 'location': 'Thiruvananthapuram', 'reportedDate': '2025-08-14', 'age': 42, 'address': 'House 67, Ulloor, Thiruvananthapuram'},
        {'name': 'Vinod Kumar', 'phone': '+91-9876543216', 'location': 'Thiruvananthapuram', 'reportedDate': '2025-08-16', 'age': 31, 'address': 'Flat 2A, Kesavadasapuram, Thiruvananthapuram'}
      ],
      'type': 'disease'
    },
    {
      'id': 'TASK-003',
      'diseaseName': 'Typhoid',
      'description': 'Follow-up calls to verify complete recovery from typhoid infection and ensure proper medication compliance',
      'priority': 'Medium',
      'paymentInfo': '₹20 for completing 5 calls',
      'district': 'Ernakulam',
      'callScript': 'Hello, this is from KERIS Health. We are following up on your typhoid treatment. Have you completed the full course of antibiotics? Any stomach pain or weakness?',
      'reportingInstructions': 'Check if patients completed medication course. Report recovery status and any complications.',
      'affectedPeople': [
        {'name': 'Ravi Menon', 'phone': '+91-9876543217', 'location': 'Ernakulam', 'reportedDate': '2025-08-12', 'age': 27, 'address': 'TC 12/456, MG Road, Ernakulam'},
        {'name': 'Sunita Rao', 'phone': '+91-9876543218', 'location': 'Ernakulam', 'reportedDate': '2025-08-19', 'age': 33, 'address': 'Apartment 4C, Kadavanthra, Ernakulam'},
        {'name': 'Mohanan Nair', 'phone': '+91-9876543219', 'location': 'Ernakulam', 'reportedDate': '2025-08-21', 'age': 48, 'address': 'House 89, Kaloor, Ernakulam'},
        {'name': 'Kavitha Pillai', 'phone': '+91-9876543220', 'location': 'Ernakulam', 'reportedDate': '2025-08-23', 'age': 26, 'address': 'TC 67/890, Palarivattom, Ernakulam'},
        {'name': 'Deepak Kumar', 'phone': '+91-9876543221', 'location': 'Ernakulam', 'reportedDate': '2025-08-25', 'age': 36, 'address': 'Villa 23, Edappally, Ernakulam'}
      ],
      'type': 'disease'
    }
  ];

  // Accepted tasks (stored locally)
  List<Map<String, dynamic>> _acceptedTasks = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadAmbassadorData();
    _loadAcceptedTasks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAmbassadorData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('user_data');
      final ambassadorData = prefs.getString('ambassador_data');
      
      if (userData != null) {
        final data = jsonDecode(userData);
        setState(() {
          _ambassadorName = data['fullName'] ?? 'Demo Ambassador';
          _ambassadorPhone = data['phone'] ?? '+91 9876543210';
        });
      }
      
      if (ambassadorData != null) {
        final data = jsonDecode(ambassadorData);
        setState(() {
          _ambassadorId = data['ambassadorId'] ?? 'AMB-DEMO-001';
        });
      }
    } catch (e) {
      print('Error loading ambassador data: $e');
      setState(() {
        _ambassadorName = 'Demo Ambassador';
        _ambassadorPhone = '+91 9876543210';
        _ambassadorId = 'AMB-DEMO-001';
      });
    }
  }

  Future<void> _loadAcceptedTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString('accepted_tasks');
      if (tasksJson != null) {
        final tasks = jsonDecode(tasksJson) as List;
        setState(() {
          _acceptedTasks = tasks.cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      print('Error loading accepted tasks: $e');
    }
  }

  Future<void> _saveAcceptedTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('accepted_tasks', jsonEncode(_acceptedTasks));
    } catch (e) {
      print('Error saving accepted tasks: $e');
    }
  }

  void _showTaskDetails(Map<String, dynamic> task, String taskType) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF6B73FF),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Icon(
                      taskType == 'camp' ? Icons.local_hospital : Icons.phone,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        taskType == 'camp' ? task['name'] : task['diseaseName'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
              
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: taskType == 'camp' 
                    ? _buildCampDetails(task)
                    : _buildDiseaseTaskDetails(task),
                ),
              ),
              
              // Action Button
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showAcceptTaskDialog(task, taskType);
                    },
                    icon: const Icon(Icons.add_task, size: 20),
                    label: const Text(
                      'Accept This Task',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B73FF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCampDetails(Map<String, dynamic> camp) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDetailSection('📍 Location', camp['location']),
        _buildDetailSection('📅 Duration', '${camp['startDate']} to ${camp['endDate']}'),
        _buildDetailSection('⏰ Timing', '${camp['startTime']} - ${camp['endTime']}'),
        _buildDetailSection('🏥 Services', (camp['services'] as List).join(', ')),
        _buildDetailSection('👥 Target', '${camp['targetParticipants']} participants'),
        _buildDetailSection('💰 Payment', '₹${camp['paymentPerPerson']} per person'),
        _buildDetailSection('👨‍⚕️ Coordinator', '${camp['coordinator']} (${camp['coordinatorPhone']})'),
        _buildDetailSection('📋 Requirements', (camp['requirements'] as List).join('\n• ')),
        _buildDetailSection('📝 Instructions', camp['specialInstructions']),
      ],
    );
  }

  Widget _buildDiseaseTaskDetails(Map<String, dynamic> task) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDetailSection('📝 Description', task['description']),
        _buildDetailSection('⚠️ Priority', task['priority']),
        _buildDetailSection('💰 Payment', task['paymentInfo']),
        _buildDetailSection('📍 District', task['district']),
        _buildDetailSection('📞 Call Script', task['callScript']),
        _buildDetailSection('📊 Reporting', task['reportingInstructions']),
        
        const SizedBox(height: 16),
        const Text(
          '👥 Affected People',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)),
        ),
        const SizedBox(height: 12),
        
        ...((task['affectedPeople'] as List).take(3).map((person) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF7FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                person['name'],
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text('📞 ${person['phone']} • Age: ${person['age']}', style: const TextStyle(fontSize: 12, color: Color(0xFF718096))),
              Text('📍 ${person['address']}', style: const TextStyle(fontSize: 12, color: Color(0xFF718096))),
            ],
          ),
        )).toList()),
        
        if ((task['affectedPeople'] as List).length > 3)
          Text(
            '+${(task['affectedPeople'] as List).length - 3} more people...',
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B73FF), fontStyle: FontStyle.italic),
          ),
      ],
    );
  }

  Widget _buildDetailSection(String title, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              content,
              style: const TextStyle(fontSize: 13, color: Color(0xFF4A5568), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  void _showAcceptTaskDialog(Map<String, dynamic> task, String taskType) {
    setState(() {
      _selectedTask = task;
      _selectedTaskType = taskType;
      _selectedDistrict = null;
    });

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.assignment_add, color: Color(0xFF6B73FF)),
            const SizedBox(width: 8),
            const Text('Accept Task'),
          ],
        ),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Auto-filled info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6FFFA),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info, color: Color(0xFF059669), size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Auto-filled from your profile',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF059669)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Name: $_ambassadorName', style: const TextStyle(fontSize: 13, color: Color(0xFF047857))),
                    Text('Phone: $_ambassadorPhone', style: const TextStyle(fontSize: 13, color: Color(0xFF047857))),
                    Text('ID: $_ambassadorId', style: const TextStyle(fontSize: 13, color: Color(0xFF047857))),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // District dropdown
              const Text(
                'Select your preferred district:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF2D3748)),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  prefixIcon: Icon(Icons.location_on, color: Color(0xFF6B73FF)),
                ),
                hint: const Text('Choose district'),
                value: _selectedDistrict,
                items: _availableDistricts.map((district) => DropdownMenuItem(
                  value: district,
                  child: Text(district),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDistrict = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a district';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _acceptTask,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B73FF),
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirm Accept'),
          ),
        ],
      ),
    );
  }

  void _acceptTask() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedTask == null || _selectedTaskType == null || _selectedDistrict == null) {
      return;
    }

    // Create accepted task record (matching EnrolledAmbas.jsx format)
    final acceptedTask = {
      'id': _ambassadorId,
      'name': _ambassadorName,
      'phone': _ambassadorPhone,
      'profileImage': null,
      'district': _selectedDistrict,
      'taskType': _selectedTaskType,
      'taskId': _selectedTask!['id'],
      'taskName': _selectedTaskType == 'camp' 
        ? _selectedTask!['name'] 
        : '${_selectedTask!['diseaseName']} Follow-up',
      'taskDescription': _selectedTaskType == 'camp' 
        ? _selectedTask!['specialInstructions'] 
        : _selectedTask!['description'],
      'enrolledDate': DateTime.now().toIso8601String().split('T')[0],
      'dueDate': _selectedTaskType == 'camp' 
        ? _selectedTask!['endDate'] 
        : _calculateDueDate(),
      'priority': _selectedTaskType == 'camp' ? 'high' : _selectedTask!['priority'].toLowerCase(),
      'status': 'accepted',
      'taskData': _selectedTask, // Store full task data
    };

    setState(() {
      _acceptedTasks.add(acceptedTask);
    });

    _saveAcceptedTasks();
    Navigator.pop(context);

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('Task accepted successfully!'),
          ],
        ),
        backgroundColor: const Color(0xFF059669),
        behavior: SnackBarBehavior.floating,
      ),
    );

    // Switch to accepted tasks tab
    _tabController.animateTo(1);
  }

  String _calculateDueDate() {
    final now = DateTime.now();
    final dueDate = now.add(const Duration(days: 7)); // 7 days to complete
    return dueDate.toIso8601String().split('T')[0];
  }

  void _markTaskCompleted(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.task_alt, color: Color(0xFF059669)),
            SizedBox(width: 8),
            Text('Complete Task'),
          ],
        ),
        content: const Text('Are you sure you want to mark this task as completed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _acceptedTasks[index]['status'] = 'completed';
              });
              _saveAcceptedTasks();
              Navigator.pop(context);
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Row(
                    children: [
                      Icon(Icons.celebration, color: Colors.white),
                      SizedBox(width: 8),
                      Text('🎉 Task completed successfully!'),
                    ],
                  ),
                  backgroundColor: Color(0xFF059669),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
              foregroundColor: Colors.white,
            ),
            child: const Text('Mark Complete'),
          ),
        ],
      ),
    );
  }

  void _showAcceptedTaskDetails(Map<String, dynamic> acceptedTask) {
    final taskData = acceptedTask['taskData'] as Map<String, dynamic>;
    final taskType = acceptedTask['taskType'] as String;
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: acceptedTask['status'] == 'completed' 
                    ? const Color(0xFF059669) 
                    : const Color(0xFF6B73FF),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Icon(
                      acceptedTask['status'] == 'completed' 
                        ? Icons.task_alt 
                        : (taskType == 'camp' ? Icons.local_hospital : Icons.phone),
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            acceptedTask['taskName'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            acceptedTask['status'] == 'completed' ? 'COMPLETED' : 'IN PROGRESS',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
              
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Assignment info
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '📋 Assignment Details',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)),
                            ),
                            const SizedBox(height: 8),
                            Text('District: ${acceptedTask['district']}', style: const TextStyle(fontSize: 13)),
                            Text('Accepted: ${acceptedTask['enrolledDate']}', style: const TextStyle(fontSize: 13)),
                            Text('Due: ${acceptedTask['dueDate']}', style: const TextStyle(fontSize: 13)),
                            Text('Priority: ${acceptedTask['priority'].toString().toUpperCase()}', style: const TextStyle(fontSize: 13)),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Original task details
                      taskType == 'camp' 
                        ? _buildCampDetails(taskData)
                        : _buildDiseaseTaskDetails(taskData),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allAvailableTasks = [..._availableCamps, ..._availableDiseaseTasks];
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6B73FF),
        elevation: 0,
        title: const Text(
          'Available Tasks',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.assignment, size: 16),
                  const SizedBox(width: 6),
                  Text('Available (${allAvailableTasks.length})'),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.task_alt, size: 16),
                  const SizedBox(width: 6),
                  Text('My Tasks (${_acceptedTasks.length})'),
                ],
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Available Tasks Tab
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Card
                Container(
                  padding: const EdgeInsets.all(16),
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
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6B73FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.assignment,
                          color: Color(0xFF6B73FF),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Available Tasks',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2D3748),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_availableCamps.length} Health Camps • ${_availableDiseaseTasks.length} Follow-up Tasks',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF718096),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Health Camps Section
                const Text(
                  '🏥 Health Camps',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 12),
                
                ..._availableCamps.map((camp) => _buildTaskCard(camp, 'camp')).toList(),
                
                const SizedBox(height: 24),
                
                // Disease Follow-up Tasks Section
                const Text(
                  '📞 Disease Follow-up Tasks',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 12),
                
                ..._availableDiseaseTasks.map((task) => _buildTaskCard(task, 'disease')).toList(),
              ],
            ),
          ),
          
          // My Tasks Tab
          _acceptedTasks.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6B73FF).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.assignment_outlined,
                        size: 48,
                        color: Color(0xFF6B73FF),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No Tasks Accepted Yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Accept tasks from the Available tab to start earning',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF718096),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: _acceptedTasks.asMap().entries.map((entry) {
                    final index = entry.key;
                    final task = entry.value;
                    return _buildAcceptedTaskCard(task, index);
                  }).toList(),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Map<String, dynamic> task, String taskType) {
    final isAlreadyAccepted = _acceptedTasks.any((accepted) => accepted['taskId'] == task['id']);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isAlreadyAccepted 
          ? Border.all(color: const Color(0xFF059669), width: 2)
          : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: taskType == 'camp' 
                    ? const Color(0xFF6B73FF).withOpacity(0.1)
                    : const Color(0xFFED8936).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  taskType == 'camp' ? Icons.local_hospital : Icons.phone,
                  color: taskType == 'camp' ? const Color(0xFF6B73FF) : const Color(0xFFED8936),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      taskType == 'camp' ? task['name'] : task['diseaseName'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      taskType == 'camp' 
                        ? '📍 ${task['district']} • ₹${task['paymentPerPerson']} per person'
                        : '📍 ${task['district']} • ${task['paymentInfo']}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
              ),
              if (isAlreadyAccepted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'ACCEPTED',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Text(
            taskType == 'camp' 
              ? task['specialInstructions']
              : task['description'],
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF4A5568),
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showTaskDetails(task, taskType),
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('View Details'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF6B73FF),
                    side: const BorderSide(color: Color(0xFF6B73FF)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isAlreadyAccepted 
                    ? null 
                    : () => _showAcceptTaskDialog(task, taskType),
                  icon: Icon(
                    isAlreadyAccepted ? Icons.check : Icons.add,
                    size: 16,
                  ),
                  label: Text(isAlreadyAccepted ? 'Accepted' : 'Accept Task'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isAlreadyAccepted 
                      ? const Color(0xFF059669)
                      : const Color(0xFF6B73FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAcceptedTaskCard(Map<String, dynamic> task, int index) {
    final isCompleted = task['status'] == 'completed';
    final dueDate = DateTime.parse(task['dueDate']);
    final now = DateTime.now();
    final daysLeft = dueDate.difference(now).inDays;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isCompleted
          ? Border.all(color: const Color(0xFF059669), width: 2)
          : Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isCompleted
                    ? const Color(0xFF059669).withOpacity(0.1)
                    : (task['taskType'] == 'camp' 
                        ? const Color(0xFF6B73FF).withOpacity(0.1)
                        : const Color(0xFFED8936).withOpacity(0.1)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isCompleted
                    ? Icons.task_alt
                    : (task['taskType'] == 'camp' ? Icons.local_hospital : Icons.phone),
                  color: isCompleted
                    ? const Color(0xFF059669)
                    : (task['taskType'] == 'camp' ? const Color(0xFF6B73FF) : const Color(0xFFED8936)),
                  size: 20,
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '📍 ${task['district']} • ID: ${task['taskId']}',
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
                  color: isCompleted ? const Color(0xFF059669) : const Color(0xFF6B73FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isCompleted ? 'COMPLETED' : 'IN PROGRESS',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Text(
            task['taskDescription'],
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF4A5568),
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          
          const SizedBox(height: 12),
          
          // Due date info
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isCompleted
                ? const Color(0xFF059669).withOpacity(0.1)
                : (daysLeft < 0 
                    ? const Color(0xFFE53E3E).withOpacity(0.1)
                    : (daysLeft <= 2 
                        ? const Color(0xFFED8936).withOpacity(0.1)
                        : const Color(0xFF38A169).withOpacity(0.1))),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(
                  isCompleted 
                    ? Icons.check_circle
                    : Icons.schedule,
                  size: 16,
                  color: isCompleted
                    ? const Color(0xFF059669)
                    : (daysLeft < 0 
                        ? const Color(0xFFE53E3E)
                        : (daysLeft <= 2 
                            ? const Color(0xFFED8936)
                            : const Color(0xFF38A169))),
                ),
                const SizedBox(width: 6),
                Text(
                  isCompleted
                    ? 'Task completed successfully'
                    : (daysLeft < 0 
                        ? 'Due ${-daysLeft} days ago'
                        : (daysLeft == 0 
                            ? 'Due today'
                            : 'Due in $daysLeft days')),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isCompleted
                      ? const Color(0xFF059669)
                      : (daysLeft < 0 
                          ? const Color(0xFFE53E3E)
                          : (daysLeft <= 2 
                              ? const Color(0xFFED8936)
                              : const Color(0xFF38A169))),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showAcceptedTaskDetails(task),
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('View Details'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF6B73FF),
                    side: const BorderSide(color: Color(0xFF6B73FF)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isCompleted 
                    ? null 
                    : () => _markTaskCompleted(index),
                  icon: Icon(
                    isCompleted ? Icons.check_circle : Icons.task_alt,
                    size: 16,
                  ),
                  label: Text(isCompleted ? 'Completed' : 'Mark Complete'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCompleted 
                      ? Colors.grey 
                      : const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
