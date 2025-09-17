import 'package:flutter/material.dart';

class HealthDetailsPage extends StatefulWidget {
  final String language;
  const HealthDetailsPage({super.key, required this.language});
  @override
  State<HealthDetailsPage> createState() => _HealthDetailsPageState();
}

class _HealthDetailsPageState extends State<HealthDetailsPage> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this); // ✅ Changed to 5 tabs
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ✅ UPDATED: Patient data structure matching PatientDetails.jsx
  final Map<String, dynamic> patientData = {
    // Basic Information (User entered during signup)
    'personal': {
      'fullName': 'राज कुमार शर्मा / Raj Kumar Sharma',
      'age': 34,
      'gender': 'Male',
      'id': 'KL-MIG-2025-001234',
      'language': 'Hindi',
      'languageFlag': '🇮🇳',
      'bloodGroup': 'B+',
      'phone': '+91 9876543210',
      'address': 'Kochi, Ernakulam',
      'homeState': 'Bihar',
      'occupation': 'Construction Worker',
      'currentEmployer': 'Kerala Construction Ltd.',
      'preferredLanguage': 'Hindi',
      'emergencyName': 'Ravi Kumar',
      'emergencyPhone': '+91 9876543211',
    },
    
    // Medical History & Lifestyle (Doctor/Professional entered)
    'medicalHistory': {
      'lastVisit': '15/01/2025',
      'complaint': 'Routine checkup',
      'allergies': 'Penicillin, Dust',
      'currentMedications': 'Metformin 500mg twice daily',
      'status': 'Stable',
      'smokingHabits': 'Non-smoker',
      'workEnvironment': 'Outdoor construction site',
      'familyHistory': {
        'diabetes': 'Father - Type 2 Diabetes',
        'heartDisease': 'No family history',
        'hypertension': 'Mother - High BP',
        'allergies': 'No known family allergies',
        'chronicConditions': 'None reported'
      }
    },

    // Current Vitals & Health Status (Medical Professional input)
    'vitals': {
      'bloodPressure': '120/80 mmHg',
      'pulse': '72 bpm',
      'temperature': '98.6°F',
      'oxygenSaturation': '98%',
      'bmi': '24.5',
      'weight': '70 kg',
      'height': '170 cm',
      'lastRecorded': 'September 15, 2025'
    },

    // Medical Reports & Tests (Doctor uploaded)
    'reports': [
      {
        'reportId': 'RPT-2025-001',
        'visitType': 'Routine Checkup',
        'doctorName': 'Dr. Priya Nair',
        'dateOfVisit': '15/01/2025',
        'chiefComplaint': 'Routine health checkup',
        'diagnosis': 'Overall health is stable',
        'treatment': 'Continue current medications',
        'medications': 'Metformin 500mg BD',
        'uploadedFiles': ['blood_test.pdf', 'chest_xray.jpg']
      },
      {
        'reportId': 'RPT-2025-002',
        'visitType': 'Follow-up',
        'doctorName': 'Dr. Suresh Kumar',
        'dateOfVisit': '10/01/2025',
        'chiefComplaint': 'Blood pressure monitoring',
        'diagnosis': 'Controlled hypertension',
        'treatment': 'Lifestyle modifications',
        'medications': 'Amlodipine 5mg OD',
        'uploadedFiles': ['ecg_report.pdf']
      }
    ],

    // Government Health Schemes (Official verification)
    'insurance': [
      {
        'scheme': 'PM-JAY',
        'id': 'PMJAY123456789',
        'status': 'Active',
        'coverageAmount': '₹5,00,000',
        'validUntil': '31/12/2025'
      },
      {
        'scheme': 'AWAZ',
        'id': 'AWZ987654321',
        'status': 'Active',
        'coverageAmount': '₹15,000 + ₹2L accident',
        'validUntil': '31/03/2026'
      }
    ],

    // Vaccination Records (Medical professional input)
    'vaccinations': {
      'covid19': 'Completed (Boosted) - 15/08/2024',
      'tetanus': 'Updated (2023)',
      'hepatitisB': 'Completed - 20/05/2023',
      'influenza': 'Annual - 12/10/2024'
    }
  };

  Map<String, Map<String, String>> get translations => {
    'health_profile': {
      'hindi': 'स्वास्थ्य प्रोफ़ाइल',
      'tamil': 'சுகாதार சுயवிवरम்',
      'telugu': 'ఆరోగ్య ప్రొఫైల్',
      'bengali': 'স্বাস্থ্য প্রোফাইল',
      'gujarati': 'આરોગ્ય પ્રોફાઇલ',
      'marathi': 'आरोग्य प्रोफाइल'
    },
    'personal_info': {
      'hindi': 'व्यक्तिगत जानकारी',
      'tamil': 'தனிப்பட்ட தகवल्',
      'telugu': 'వ్యక్తిగత సమాచారం',
      'bengali': 'ব্যক্তিগত তথ্য',
      'gujarati': 'વ્યક્તિગત માહિતી',
      'marathi': 'वैयक्तिक माहिती'
    },
    'medical_history': {
      'hindi': 'चिकित्सा इतिहास',
      'tamil': 'மருத්துव வরલাঢु',
      'telugu': 'వైద్య చరిత్ర',
      'bengali': 'চিকিৎসা ইতিহাস',
      'gujarati': 'તબીબી ઇતિહાસ',
      'marathi': 'वैद्यकीय इतिहास'
    },
    'current_vitals': {
      'hindi': 'वर्तमान स्वास्थ्य',
      'tamil': 'தற்போতैय आरோग्य',
      'telugu': 'ప్రస్తుత ఆరోగ్యం',
      'bengali': 'বর্তমান স্বাস্থ্য',
      'gujarati': 'વર્તમાન આરોગ્ય',
      'marathi': 'सद्यस्थिती'
    },
    'medical_reports': {
      'hindi': 'चिकित्सा रिपोर्ट',
      'tamil': 'மருত্துব अहवाল',
      'telugu': 'వైద్య నివేదికలు',
      'bengali': 'চিকিৎসা রিপোর্ট',
      'gujarati': 'તબીબી રિપોર્ટ',
      'marathi': 'वैद्यकीय अहवाल'
    },
    'insurance_schemes': {
      'hindi': 'बीमा योजनाएं',
      'tamil': 'காப్पীডு திট्टम्',
      'telugu': 'బీమా పథకాలు',
      'bengali': 'বীমা পরিকল্পনা',
      'gujarati': 'વીમા યોજનાઓ',
      'marathi': 'विमा योजना'
    }
  };

  String getTranslation(String key) => translations[key]?[widget.language] ?? key;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // ✅ Healthcare background
      body: SafeArea(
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
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFBBF0F8).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF6B73FF), size: 20), // ✅ Primary Blue
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        getTranslation('health_profile'),
                        style: const TextStyle(color: Color(0xFF2D3748), fontSize: 18, fontWeight: FontWeight.bold), // ✅ Dark text
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFBBF0F8), // ✅ Light Blue
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFBBF0F8).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.edit_rounded, color: Color(0xFF6B73FF), size: 20), // ✅ Primary Blue
                  ),
                ],
              ),
            ),

            // ✅ UPDATED: Profile Header - Matching PatientDetails.jsx structure
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFBBF0F8).withOpacity(0.3), // ✅ Light Blue shadow
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFBBF0F8), // ✅ Light Blue
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: const Icon(Icons.person_rounded, size: 50, color: Color(0xFF6B73FF)), // ✅ Primary Blue
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patientData['personal']['fullName'],
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2D3748)), // ✅ Dark text
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  "${patientData['personal']['age']} years • ${patientData['personal']['gender']}",
                                  style: const TextStyle(fontSize: 14, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500), // ✅ Medium text
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  patientData['personal']['languageFlag'],
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${patientData['personal']['occupation']} • ${patientData['personal']['homeState']}",
                              style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500), // ✅ Medium text
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoPill(
                          Icons.water_drop_rounded,
                          'Blood Group',
                          patientData['personal']['bloodGroup'],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildInfoPill(
                          Icons.badge_rounded,
                          'Patient ID',
                          patientData['personal']['id'].split('-').last,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildInfoPill(
                          Icons.emergency_rounded,
                          'Status',
                          patientData['medicalHistory']['status'],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ✅ UPDATED: Tab Controller - 5 tabs matching data structure
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFBBF0F8).withOpacity(0.2), // ✅ Light Blue shadow
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: const Color(0xFF6B73FF), // ✅ Primary Blue
                  borderRadius: BorderRadius.circular(12),
                ),
                indicatorPadding: const EdgeInsets.all(4),
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF8B93A6), // ✅ Medium text
                labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 9),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 9),
                tabs: [
                  Tab(text: getTranslation('personal_info')),
                  Tab(text: getTranslation('medical_history')),
                  Tab(text: getTranslation('current_vitals')),
                  Tab(text: getTranslation('medical_reports')),
                  Tab(text: getTranslation('insurance_schemes')),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildPersonalInfoTab(),
                  _buildMedicalHistoryTab(),
                  _buildCurrentVitalsTab(),
                  _buildMedicalReportsTab(),
                  _buildInsuranceSchemesTab(),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFBBF0F8), // ✅ Light Blue
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF6B73FF), size: 20), // ✅ Primary Blue
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF4A5568), fontWeight: FontWeight.w500)), // ✅ Light text
          Text(value, style: const TextStyle(fontSize: 12, color: Color(0xFF2D3748), fontWeight: FontWeight.bold)), // ✅ Dark text
        ],
      ),
    );
  }

  // ✅ TAB 1: Personal Information (User provided during signup)
  Widget _buildPersonalInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard("Basic Information", Icons.person_outline_rounded, [
            _buildInfoRow("Full Name", patientData['personal']['fullName']),
            _buildInfoRow("Patient ID", patientData['personal']['id']),
            _buildInfoRow("Age", "${patientData['personal']['age']} years"),
            _buildInfoRow("Gender", patientData['personal']['gender']),
            _buildInfoRow("Blood Group", patientData['personal']['bloodGroup']),
            _buildInfoRow("Phone", patientData['personal']['phone']),
            _buildInfoRow("Current Address", patientData['personal']['address']),
            _buildInfoRow("Home State", patientData['personal']['homeState']),
            _buildInfoRow("Preferred Language", patientData['personal']['preferredLanguage']),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard("Employment Details", Icons.work_outline_rounded, [
            _buildInfoRow("Occupation", patientData['personal']['occupation']),
            _buildInfoRow("Current Employer", patientData['personal']['currentEmployer']),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard("Emergency Contact", Icons.emergency_rounded, [
            _buildInfoRow("Contact Name", patientData['personal']['emergencyName']),
            _buildInfoRow("Contact Phone", patientData['personal']['emergencyPhone']),
          ]),
        ],
      ),
    );
  }

  // ✅ TAB 2: Medical History (Doctor/Professional input)
  Widget _buildMedicalHistoryTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard("Recent Medical Information", Icons.medical_services_outlined, [
            _buildInfoRow("Last Visit", patientData['medicalHistory']['lastVisit']),
            _buildInfoRow("Chief Complaint", patientData['medicalHistory']['complaint']),
            _buildInfoRow("Current Status", patientData['medicalHistory']['status']),
            _buildInfoRow("Known Allergies", patientData['medicalHistory']['allergies']),
            _buildInfoRow("Current Medications", patientData['medicalHistory']['currentMedications']),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard("Lifestyle Information", Icons.self_improvement_outlined, [
            _buildInfoRow("Smoking Habits", patientData['medicalHistory']['smokingHabits']),
            _buildInfoRow("Work Environment", patientData['medicalHistory']['workEnvironment']),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard("Family Medical History", Icons.family_restroom_outlined, [
            _buildInfoRow("Diabetes", patientData['medicalHistory']['familyHistory']['diabetes']),
            _buildInfoRow("Heart Disease", patientData['medicalHistory']['familyHistory']['heartDisease']),
            _buildInfoRow("Hypertension", patientData['medicalHistory']['familyHistory']['hypertension']),
            _buildInfoRow("Family Allergies", patientData['medicalHistory']['familyHistory']['allergies']),
            _buildInfoRow("Chronic Conditions", patientData['medicalHistory']['familyHistory']['chronicConditions']),
          ]),
        ],
      ),
    );
  }

  // ✅ TAB 3: Current Vitals & Health Status (Medical measurements)
  Widget _buildCurrentVitalsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard("Vital Signs", Icons.monitor_heart_outlined, [
            _buildVitalRow("Blood Pressure", patientData['vitals']['bloodPressure'], Icons.favorite_rounded),
            _buildVitalRow("Pulse Rate", patientData['vitals']['pulse'], Icons.timeline_rounded),
            _buildVitalRow("Temperature", patientData['vitals']['temperature'], Icons.thermostat_rounded),
            _buildVitalRow("Oxygen Saturation", patientData['vitals']['oxygenSaturation'], Icons.air_rounded),
            _buildVitalRow("BMI", patientData['vitals']['bmi'], Icons.scale_rounded),
            _buildVitalRow("Weight", patientData['vitals']['weight'], Icons.monitor_weight_rounded),
            _buildVitalRow("Height", patientData['vitals']['height'], Icons.height_rounded),
            const Divider(color: Color(0xFFBBF0F8)), // ✅ Light Blue divider
            Text(
              "Last recorded: ${patientData['vitals']['lastRecorded']}",
              style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6), fontStyle: FontStyle.italic), // ✅ Medium text
            ),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard("Vaccination Status", Icons.vaccines_outlined, [
            _buildVaccinationRow("COVID-19", patientData['vaccinations']['covid19'], true),
            _buildVaccinationRow("Tetanus", patientData['vaccinations']['tetanus'], true),
            _buildVaccinationRow("Hepatitis B", patientData['vaccinations']['hepatitisB'], true),
            _buildVaccinationRow("Influenza", patientData['vaccinations']['influenza'], true),
          ]),
        ],
      ),
    );
  }

  // ✅ TAB 4: Medical Reports (Doctor uploaded documents)
  Widget _buildMedicalReportsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard("Medical Visit Reports", Icons.description_outlined, 
            patientData['reports'].map<Widget>((report) => _buildReportItem(report)).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFBBF0F8), // ✅ Light Blue
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFBBF0F8).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.cloud_upload_rounded, color: Color(0xFF6B73FF), size: 32), // ✅ Primary Blue
                const SizedBox(height: 12),
                const Text(
                  "Medical Reports",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
                ),
                const SizedBox(height: 8),
                const Text(
                  "All medical reports are uploaded by healthcare professionals",
                  style: TextStyle(fontSize: 14, color: Color(0xFF4A5568)), // ✅ Light text
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("📄 Contact your doctor to add new reports"),
                      backgroundColor: Color(0xFF6B73FF), // ✅ Primary Blue
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
                  icon: const Icon(Icons.info_outline_rounded),
                  label: const Text("Request Report Upload"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ TAB 5: Insurance & Government Schemes (Official verification)
  Widget _buildInsuranceSchemesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard("Health Insurance Schemes", Icons.health_and_safety_outlined, 
            patientData['insurance'].map<Widget>((insurance) => _buildInsuranceItem(insurance)).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFBBF0F8), // ✅ Light Blue
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFBBF0F8).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.verified_user_rounded, color: Color(0xFF6B73FF), size: 32), // ✅ Primary Blue
                const SizedBox(height: 12),
                const Text(
                  "Scheme Benefits",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
                ),
                const SizedBox(height: 8),
                const Text(
                  "• PM-JAY: ₹5 Lakh cashless treatment\n• AWAZ: ₹15K + ₹2L accident coverage\n• Coverage for entire family\n• No age limit restrictions",
                  style: TextStyle(fontSize: 14, color: Color(0xFF4A5568)), // ✅ Light text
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
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBBF0F8).withOpacity(0.2), // ✅ Light Blue shadow
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B73FF), // ✅ Primary Blue
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500), // ✅ Medium text
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(fontSize: 14, color: Color(0xFF2D3748), fontWeight: FontWeight.w600), // ✅ Dark text
          ),
        ),
      ],
    ),
  );

  Widget _buildVitalRow(String label, String value, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFBBF0F8), // ✅ Light Blue
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF6B73FF), size: 16), // ✅ Primary Blue
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500), // ✅ Medium text
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14, color: Color(0xFF2D3748), fontWeight: FontWeight.bold), // ✅ Dark text
        ),
      ],
    ),
  );

  Widget _buildVaccinationRow(String vaccine, String status, bool isCompleted) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFBBF0F8), // ✅ Light Blue
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isCompleted ? Icons.check_circle_rounded : Icons.schedule_rounded,
            color: const Color(0xFF6B73FF), // ✅ Primary Blue
            size: 16,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            vaccine,
            style: const TextStyle(fontSize: 14, color: Color(0xFF8B93A6), fontWeight: FontWeight.w500), // ✅ Medium text
          ),
        ),
        Text(
          status,
          style: TextStyle(
            fontSize: 12,
            color: isCompleted ? const Color(0xFF2D3748) : const Color(0xFF8B93A6), // ✅ Conditional colors
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );

  Widget _buildReportItem(Map<String, dynamic> report) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFBBF0F8), // ✅ Light Blue
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFBBF0F8).withOpacity(0.3),
          blurRadius: 4,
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
                color: const Color(0xFF6B73FF), // ✅ Primary Blue
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.description_rounded, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report['visitType'],
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
                  ),
                  Text(
                    "Dr. ${report['doctorName']} • ${report['dateOfVisit']}",
                    style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6)), // ✅ Medium text
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                report['reportId'],
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          "Chief Complaint: ${report['chiefComplaint']}",
          style: const TextStyle(fontSize: 12, color: Color(0xFF4A5568)), // ✅ Light text
        ),
        const SizedBox(height: 4),
        Text(
          "Diagnosis: ${report['diagnosis']}",
          style: const TextStyle(fontSize: 12, color: Color(0xFF4A5568)), // ✅ Light text
        ),
        const SizedBox(height: 8),
        Text(
          "Attachments: ${report['uploadedFiles'].length} file(s)",
          style: const TextStyle(fontSize: 11, color: Color(0xFF8B93A6), fontStyle: FontStyle.italic), // ✅ Medium text
        ),
      ],
    ),
  );

  Widget _buildInsuranceItem(Map<String, dynamic> insurance) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFBBF0F8), // ✅ Light Blue
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            insurance['scheme'] == 'PM-JAY' ? Icons.health_and_safety_rounded : Icons.work_rounded,
            color: const Color(0xFF6B73FF), // ✅ Primary Blue
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                insurance['scheme'],
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
              ),
              Text(
                "ID: ${insurance['id']}",
                style: const TextStyle(fontSize: 12, color: Color(0xFF4A5568)), // ✅ Light text
              ),
              Text(
                "Coverage: ${insurance['coverageAmount']}",
                style: const TextStyle(fontSize: 12, color: Color(0xFF4A5568)), // ✅ Light text
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            insurance['status'],
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
          ),
        ),
      ],
    ),
  );
}
