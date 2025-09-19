import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class HealthDetailsPage extends StatefulWidget {
  final String language;
  const HealthDetailsPage({super.key, required this.language});
  
  @override
  State<HealthDetailsPage> createState() => _HealthDetailsPageState();
}

class _HealthDetailsPageState extends State<HealthDetailsPage> with TickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadUserData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString('user_data');
      
      setState(() {
        _userData = userDataString != null ? json.decode(userDataString) : _getDemoData();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _userData = _getDemoData();
        _isLoading = false;
      });
    }
  }

  Map<String, dynamic> _getDemoData() {
    return {
      'fullName': 'Demo User',
      'age': 30,
      'gender': 'Male',
      'phone': '9876543210',
      'address': 'Demo Address, Kerala',
      'occupation': 'Demo Worker',
      'homeState': 'Kerala',
      'language': 'English',
      'bloodGroup': 'A+',
      'height': '170cm',
      'weight': '70kg',
      'allergies': 'None',
      'medications': 'None',
      'emergencyName': 'Demo Contact',
      'emergencyPhone': '9876543210',
      'healthId': 'KL-MIG-2025-DEMO',
      'workEnvironmentType': 'Outdoor',
      'habits': 'Non-smoker',
      'familyHistoryDiabetes': 'No',
      'familyHistoryHeartDisease': 'No',
      'familyHistoryHypertension': 'No',
      'familyHistoryAllergies': 'None',
      'familyHistoryChronicConditions': 'None',
    };
  }

  Map<String, dynamic> get patientData {
    if (_userData == null) return _getDemoData();
    
    return {
      'personal': {
        'fullName': _userData!['fullName'] ?? 'N/A',
        'age': _userData!['age'] ?? 0,
        'gender': _userData!['gender'] ?? 'N/A',
        'healthId': _userData!['healthId'] ?? 'KL-MIG-2025-XXXX',
        'language': _userData!['language'] ?? 'English',
        'languageFlag': _getLanguageFlag(_userData!['language'] ?? 'English'),
        'bloodGroup': _userData!['bloodGroup'] ?? 'N/A',
        'phone': _userData!['phone'] ?? 'N/A',
        'address': _userData!['address'] ?? 'N/A',
        'homeState': _userData!['homeState'] ?? 'N/A',
        'occupation': _userData!['occupation'] ?? 'N/A',
        'emergencyName': _userData!['emergencyName'] ?? 'N/A',
        'emergencyPhone': _userData!['emergencyPhone'] ?? 'N/A',
        'aadhaar': _userData!['aadhaar'] ?? 'N/A',
      },
      'vitals': {
        'weight': _userData!['weight'] ?? 'N/A',
        'height': _userData!['height'] ?? 'N/A',
        'bloodPressure': '120/80 mmHg',
        'pulse': '72 bpm',
        'temperature': '98.6°F',
        'oxygenSaturation': '98%',
        'bmi': '22.5',
        'lastRecorded': 'Today',
      },
      'medical': {
        'allergies': _userData!['allergies'] ?? 'None',
        'medications': _userData!['medications'] ?? 'None',
        'complaint': _userData!['complaint'] ?? 'General checkup',
        'symptoms': _userData!['symptoms'] ?? 'None',
        'status': 'Stable',
        'habits': _userData!['habits'] ?? 'Non-smoker',
        'workEnvironment': _userData!['workEnvironmentType'] ?? 'Outdoor',
      },
      'family': {
        'diabetes': _userData!['familyHistoryDiabetes'] ?? 'No',
        'heartDisease': _userData!['familyHistoryHeartDisease'] ?? 'No',
        'hypertension': _userData!['familyHistoryHypertension'] ?? 'No',
        'allergies': _userData!['familyHistoryAllergies'] ?? 'None',
        'chronic': _userData!['familyHistoryChronicConditions'] ?? 'None',
      },
      'checkups': [
        {
          'id': 'CHK-2025-003',
          'doctor': 'Dr. Rajesh Kumar',
          'date': '2024-12-15',
          'treatment': 'General Health Checkup',
          'complaint': 'Routine checkup',
          'notes': 'All vitals normal, advised regular exercise'
        },
        {
          'id': 'CHK-2025-002',
          'doctor': 'Dr. Priya Nair',
          'date': '2024-11-20',
          'treatment': 'Fever Treatment',
          'complaint': 'Fever, cough for 3 days',
          'notes': 'Prescribed paracetamol and rest'
        },
      ],
      'insurance': [
        {
          'scheme': 'PM-JAY',
          'id': 'PMJAY123456789',
          'status': 'Active',
          'coverage': '₹5,00,000',
          'validity': '31/12/2025'
        },
        {
          'scheme': 'AWAZ Kerala',
          'id': 'AWAZ987654321',
          'status': 'Active',
          'coverage': '₹15,000 + ₹2L accident',
          'validity': '31/03/2026'
        }
      ],
    };
  }

  String _getLanguageFlag(String lang) {
    switch (lang.toLowerCase()) {
      case 'hindi':
      case 'malayalam':
      case 'tamil':
      case 'assamese':
        return '🇮🇳';
      case 'english':
        return '🇺🇸';
      default:
        return '🌐';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF5F5F5),
        body: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6B73FF)),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6B73FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.arrow_back, color: Color(0xFF6B73FF), size: 20),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Health Profile',
                        style: TextStyle(color: Color(0xFF222222), fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6B73FF).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.edit, color: Color(0xFF6B73FF), size: 20),
                  ),
                ],
              ),
            ),

            // Profile Header
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: const Color(0xFF6B73FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Center(
                          child: Text(
                            patientData['personal']['fullName'][0].toUpperCase(),
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF6B73FF)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patientData['personal']['fullName'],
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  "${patientData['personal']['age']} years • ${patientData['personal']['gender']}",
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6)),
                                ),
                                const SizedBox(width: 6),
                                Text(patientData['personal']['languageFlag'], style: const TextStyle(fontSize: 14)),
                              ],
                            ),
                            Text(
                              "${patientData['personal']['occupation']} • ${patientData['personal']['homeState']}",
                              style: const TextStyle(fontSize: 11, color: Color(0xFF8B93A6)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildInfoPill(Icons.water_drop, 'Blood', patientData['personal']['bloodGroup'])),
                      const SizedBox(width: 8),
                      Expanded(child: _buildInfoPill(Icons.badge, 'Health ID', patientData['personal']['healthId'].split('-').last)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildInfoPill(Icons.check_circle, 'Status', patientData['medical']['status'])),
                    ],
                  ),
                ],
              ),
            ),

            // Tab Controller
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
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
                labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 9),
                tabs: const [
                  Tab(text: 'Personal'),
                  Tab(text: 'Medical'),
                  Tab(text: 'Vitals'),
                  Tab(text: 'History'),
                  Tab(text: 'Insurance'),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildPersonalTab(),
                  _buildMedicalTab(),
                  _buildVitalsTab(),
                  _buildHistoryTab(),
                  _buildInsuranceTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoPill(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF6B73FF).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF6B73FF), size: 16),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 9, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontSize: 10, color: Color(0xFF222222), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildPersonalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSectionCard('Personal Information', Icons.person, [
            _buildInfoRow('Full Name', patientData['personal']['fullName']),
            _buildInfoRow('Health ID', patientData['personal']['healthId']),
            _buildInfoRow('Aadhaar Number', patientData['personal']['aadhaar']),
            _buildInfoRow('Age', "${patientData['personal']['age']} years"),
            _buildInfoRow('Gender', patientData['personal']['gender']),
            _buildInfoRow('Blood Group', patientData['personal']['bloodGroup']),
            _buildInfoRow('Phone', patientData['personal']['phone']),
            _buildInfoRow('Address', patientData['personal']['address']),
            _buildInfoRow('Occupation', patientData['personal']['occupation']),
            _buildInfoRow('Home State', patientData['personal']['homeState']),
            _buildInfoRow('Language', patientData['personal']['language']),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard('Emergency Contact', Icons.emergency, [
            _buildInfoRow('Name', patientData['personal']['emergencyName']),
            _buildInfoRow('Phone', patientData['personal']['emergencyPhone']),
          ]),
        ],
      ),
    );
  }

  Widget _buildMedicalTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSectionCard('Current Medical Status', Icons.medical_services, [
            _buildInfoRow('Chief Complaint', patientData['medical']['complaint']),
            _buildInfoRow('Symptoms', patientData['medical']['symptoms']),
            _buildInfoRow('Current Status', patientData['medical']['status']),
            _buildInfoRow('Known Allergies', patientData['medical']['allergies']),
            _buildInfoRow('Current Medications', patientData['medical']['medications']),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard('Lifestyle Information', Icons.line_style, [
            _buildInfoRow('Habits', patientData['medical']['habits']),
            _buildInfoRow('Work Environment', patientData['medical']['workEnvironment']),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard('Family Medical History', Icons.family_restroom, [
            _buildInfoRow('Diabetes', patientData['family']['diabetes']),
            _buildInfoRow('Heart Disease', patientData['family']['heartDisease']),
            _buildInfoRow('Hypertension', patientData['family']['hypertension']),
            _buildInfoRow('Family Allergies', patientData['family']['allergies']),
            _buildInfoRow('Chronic Conditions', patientData['family']['chronic']),
          ]),
        ],
      ),
    );
  }

  Widget _buildVitalsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSectionCard('Current Vital Signs', Icons.monitor_heart, [
            _buildVitalRow('Blood Pressure', patientData['vitals']['bloodPressure'], Icons.favorite),
            _buildVitalRow('Pulse Rate', patientData['vitals']['pulse'], Icons.timeline),
            _buildVitalRow('Temperature', patientData['vitals']['temperature'], Icons.thermostat),
            _buildVitalRow('Oxygen Level', patientData['vitals']['oxygenSaturation'], Icons.air),
            _buildVitalRow('BMI', patientData['vitals']['bmi'], Icons.scale),
            _buildVitalRow('Weight', patientData['vitals']['weight'], Icons.monitor_weight),
            _buildVitalRow('Height', patientData['vitals']['height'], Icons.height),
            const Divider(),
            Text(
              "Last Recorded: ${patientData['vitals']['lastRecorded']}",
              style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6), fontStyle: FontStyle.italic),
            ),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard('Vaccination Status', Icons.vaccines, [
            _buildVaccinationRow('COVID-19', 'Completed (Booster)', true),
            _buildVaccinationRow('Tetanus', 'Updated - 2024', true),
            _buildVaccinationRow('Hepatitis B', 'Completed', true),
            _buildVaccinationRow('Influenza', 'Annual - 12/10/2024', true),
          ]),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSectionCard('Past Medical Checkups', Icons.history, 
            patientData['checkups'].map<Widget>((checkup) => _buildCheckupItem(checkup)).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF6B73FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Icon(Icons.medical_services, color: Color(0xFF6B73FF), size: 24),
                const SizedBox(height: 8),
                const Text(
                  'Complete Medical History',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Your comprehensive checkup history with detailed reports.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF8B93A6)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Detailed history coming soon!'),
                      backgroundColor: Color(0xFF6B73FF),
                    ),
                  ),
                  icon: const Icon(Icons.info, size: 16),
                  label: const Text('View Details'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B73FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    textStyle: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsuranceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSectionCard('Active Health Insurance', Icons.health_and_safety, 
            patientData['insurance'].map<Widget>((insurance) => _buildInsuranceItem(insurance)).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF6B73FF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Icon(Icons.verified_user, color: Color(0xFF6B73FF), size: 24),
                SizedBox(height: 8),
                Text(
                  'Insurance Benefits',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
                ),
                SizedBox(height: 4),
                Text(
                  "• PM-JAY: ₹5 Lakh cashless treatment\n• AWAZ: ₹15K + ₹2L accident coverage\n• Family coverage included\n• No age restrictions",
                  style: TextStyle(fontSize: 12, color: Color(0xFF8B93A6)),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B73FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, color: Color(0xFF222222), fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  Widget _buildVitalRow(String label, String value, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF6B73FF).withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, color: const Color(0xFF6B73FF), size: 12),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, color: Color(0xFF222222), fontWeight: FontWeight.bold),
        ),
      ],
    ),
  );

  Widget _buildVaccinationRow(String vaccine, String status, bool isCompleted) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF6B73FF).withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            isCompleted ? Icons.check_circle : Icons.schedule,
            color: const Color(0xFF6B73FF),
            size: 12,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            vaccine,
            style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500),
          ),
        ),
        Text(
          status,
          style: TextStyle(
            fontSize: 10,
            color: isCompleted ? const Color(0xFF222222) : const Color(0xFF8B93A6),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );

  Widget _buildCheckupItem(Map<String, dynamic> checkup) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF6B73FF).withOpacity(0.05),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF6B73FF),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(Icons.medical_services, color: Colors.white, size: 12),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    checkup['treatment'],
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
                  ),
                  Text(
                    "${checkup['doctor']} • ${checkup['date']}",
                    style: const TextStyle(fontSize: 10, color: Color(0xFF8B93A6)),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                checkup['id'],
                style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          "Complaint: ${checkup['complaint']}",
          style: const TextStyle(fontSize: 11, color: Color(0xFF8B93A6)),
        ),
        const SizedBox(height: 2),
        Text(
          "Notes: ${checkup['notes']}",
          style: const TextStyle(fontSize: 11, color: Color(0xFF8B93A6)),
        ),
      ],
    ),
  );

  Widget _buildInsuranceItem(Map<String, dynamic> insurance) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF6B73FF).withOpacity(0.05),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            insurance['scheme'] == 'PM-JAY' ? Icons.health_and_safety : Icons.work,
            color: const Color(0xFF6B73FF),
            size: 16,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                insurance['scheme'],
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
              ),
              Text(
                "ID: ${insurance['id']}",
                style: const TextStyle(fontSize: 10, color: Color(0xFF8B93A6)),
              ),
              Text(
                "Coverage: ${insurance['coverage']}",
                style: const TextStyle(fontSize: 10, color: Color(0xFF8B93A6)),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.8),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            insurance['status'],
            style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF222222)),
          ),
        ),
      ],
    ),
  );
}
