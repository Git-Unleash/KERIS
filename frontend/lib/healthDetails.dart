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
    _tabController = TabController(length: 4, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Sample patient data - in real app, this would come from database
  final Map<String, dynamic> patientData = {
    'personal': {
      'fullName': 'राज कुमार शर्मा / Raj Kumar Sharma',
      'age': 34,
      'gender': 'Male',
      'occupation': 'Construction Worker',
      'contact': '+91 9876543210',
      'healthId': 'AB-HA-2025-001234',
      'employer': 'Kerala Construction Ltd.',
      'bloodGroup': 'B+',
      'emergencyContact': '+91 9876543211',
    },
    'vitals': {
      'bp': '120/80 mmHg',
      'pulse': '72 bpm',
      'temperature': '98.6°F',
      'oxygen': '98%',
      'bmi': '24.5',
      'lastRecorded': 'September 15, 2025',
    },
    'conditions': {
      'chronic': ['Hypertension', 'Type 2 Diabetes'],
      'allergies': ['Penicillin', 'Dust'],
      'familyHistory': ['Heart Disease', 'Diabetes'],
      'surgeries': ['Appendectomy (2018)'],
    },
    'medications': [
      {'name': 'Metformin', 'dosage': '500mg', 'frequency': 'Twice daily'},
      {'name': 'Amlodipine', 'dosage': '5mg', 'frequency': 'Once daily'},
    ],
    'vaccinations': {
      'covid': 'Completed (Boosted)',
      'tetanus': 'Updated (2023)',
      'hepatitis': 'Completed',
    },
    'lifestyle': {
      'smoking': 'No',
      'alcohol': 'Occasional',
      'workEnvironment': 'Dust, Heavy Labor',
    },
    'insurance': [
      {'scheme': 'PM-JAY', 'id': 'PMJAY123456789', 'status': 'Active'},
      {'scheme': 'AWAZ', 'id': 'AWZ987654321', 'status': 'Active'},
    ],
  };

  Map<String, Map<String, String>> get translations => {
    'health_profile': {
      'hindi': 'स्वास्थ्य प्रोफ़ाइल',
      'tamil': 'சுகாதார சுயவிவரம்',
      'telugu': 'ఆరోగ్య ప్రొఫైల్',
      'bengali': 'স্বাস্থ্য প্রোফাইল',
      'gujarati': 'આરોગ્ય પ્રોફાઇલ',
      'marathi': 'आरोग्य प्रोफाइल',
    },
    'personal_info': {
      'hindi': 'व्यक्तिगत जानकारी',
      'tamil': 'தனிப்பட்ட தகவல்',
      'telugu': 'వ్యక్తిగత సమాచారం',
      'bengali': 'ব্যক্তিগত তথ্য',
      'gujarati': 'વ્યક્તિગત માહિતી',
      'marathi': 'वैयक्तिक माहिती',
    },
    'medical_history': {
      'hindi': 'चिकित्सा इतिहास',
      'tamil': 'மருத்துவ வரலாறு',
      'telugu': 'వైద్య చరిత్ర',
      'bengali': 'চিকিৎসা ইতিহাস',
      'gujarati': 'તબીબી ઇતિહાસ',
      'marathi': 'वैद्यकीय इतिहास',
    },
    'current_status': {
      'hindi': 'वर्तमान स्थिति',
      'tamil': 'தற்போதைய நிலை',
      'telugu': 'ప్రస్తుత స్థితి',
      'bengali': 'বর্তমান অবস্থা',
      'gujarati': 'વર્તમાન સ્થિતિ',
      'marathi': 'सद्यस्थिति',
    },
    'reports_insurance': {
      'hindi': 'रिपोर्ट और बीमा',
      'tamil': 'அறிக்கைகள் மற்றும் காப்பீடு',
      'telugu': 'నివేదికలు మరియు బీమా',
      'bengali': 'রিপোর্ট এবং বীমা',
      'gujarati': 'રિપોર્ટ અને વીમો',
      'marathi': 'अहवाल आणि विमा',
    },
    'blood_group': {
      'hindi': 'रक्त समूह',
      'tamil': 'இரத்த வகை',
      'telugu': 'రక్త గ్రూప్',
      'bengali': 'রক্তের গ্রুপ',
      'gujarati': 'બ્લડ ગ્રુપ',
      'marathi': 'रक्तगट',
    },
    'emergency_contact': {
      'hindi': 'आपातकालीन संपर्क',
      'tamil': 'அவசர தொடர்பு',
      'telugu': 'అత్యవసర సంపర్కం',
      'bengali': 'জরুরি যোগাযোগ',
      'gujarati': 'કટોકટી સંપર્ક',
      'marathi': 'आपत्कालीन संपर्क',
    },
    'chronic_conditions': {
      'hindi': 'जीर्ण रोग',
      'tamil': 'நீண்டகால நோய்கள்',
      'telugu': 'దీర్ఘకాలిక వ్యాధులు',
      'bengali': 'দীর্ঘস্থায়ী রোগ',
      'gujarati': 'લાંબી બીમારી',
      'marathi': 'जुनाट आजार',
    },
    'allergies': {
      'hindi': 'एलर्जी',
      'tamil': 'ஒவ்வாமை',
      'telugu': 'అలెర్జీలు',
      'bengali': 'অ্যালার্জি',
      'gujarati': 'એલર્જી',
      'marathi': 'ऍलर्जी',
    },
    'medications': {
      'hindi': 'दवाइयां',
      'tamil': 'மருந்துகள்',
      'telugu': 'మందులు',
      'bengali': 'ওষুধ',
      'gujarati': 'દવાઓ',
      'marathi': 'औषधे',
    },
    'vaccinations': {
      'hindi': 'टीकाकरण',
      'tamil': 'தடுப்பூசி',
      'telugu': 'వ్యాక్సిన్లు',
      'bengali': 'টিকাদান',
      'gujarati': 'રસીકરણ',
      'marathi': 'लसीकरण',
    },
  };

  String getTranslation(String key) {
    return translations[key]?[widget.language] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFDDCDFF), Color(0xFFF8BBD0)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFDDCDFF).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_rounded,
                        color: Color(0xFF2D3748),
                        size: 20,
                      ),
                    ),
                  ),
                  
                  Expanded(
                    child: Center(
                      child: Text(
                        getTranslation('health_profile'),
                        style: const TextStyle(
                          color: Color(0xFF6B73FF),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF9DF0B3).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      color: Color(0xFF2D3748),
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            // Quick Profile Header
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, Color(0xFFF8F9FA)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6B73FF).withOpacity(0.1),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Profile Photo and Basic Info
                  Row(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)],
                          ),
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 50,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      
                      const SizedBox(width: 20),
                      
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patientData['personal']['fullName'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF6B73FF),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${patientData['personal']['age']} years • ${patientData['personal']['gender']}",
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF8B93A6),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              patientData['personal']['occupation'],
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF8B93A6),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Critical Info Pills
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoPill(
                          icon: Icons.water_drop_rounded,
                          label: getTranslation('blood_group'),
                          value: patientData['personal']['bloodGroup'],
                          colors: [const Color(0xFFF8BBD0), const Color(0xFFDDCDFF)],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildInfoPill(
                          icon: Icons.warning_rounded,
                          label: "Alerts",
                          value: "${patientData['conditions']['chronic'].length} Conditions",
                          colors: [const Color(0xFFFFE4B5), const Color(0xFFFFF8DC)],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tab Controller
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFBBF0F8).withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B73FF), Color(0xFF8B93A6)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                indicatorPadding: const EdgeInsets.all(4),
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF8B93A6),
                labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 10),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 10),
                tabs: [
                  Tab(text: getTranslation('personal_info')),
                  Tab(text: getTranslation('medical_history')),
                  Tab(text: getTranslation('current_status')),
                  Tab(text: getTranslation('reports_insurance')),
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
                  _buildCurrentStatusTab(),
                  _buildReportsInsuranceTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoPill({
    required IconData icon,
    required String label,
    required String value,
    required List<Color> colors,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF2D3748), size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF4A5568),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF2D3748),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard(
            title: "Personal Identification",
            icon: Icons.person_outline_rounded,
            children: [
              _buildInfoRow("Full Name", patientData['personal']['fullName']),
              _buildInfoRow("Age", "${patientData['personal']['age']} years"),
              _buildInfoRow("Gender", patientData['personal']['gender']),
              _buildInfoRow("Occupation", patientData['personal']['occupation']),
              _buildInfoRow("Contact", patientData['personal']['contact']),
              _buildInfoRow("Health ID", patientData['personal']['healthId']),
              _buildInfoRow("Employer", patientData['personal']['employer']),
            ],
          ),
          
          const SizedBox(height: 16),
          
          _buildSectionCard(
            title: "Emergency Information",
            icon: Icons.emergency_rounded,
            children: [
              _buildInfoRow(getTranslation('blood_group'), patientData['personal']['bloodGroup']),
              _buildInfoRow(getTranslation('emergency_contact'), patientData['personal']['emergencyContact']),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedicalHistoryTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard(
            title: getTranslation('chronic_conditions'),
            icon: Icons.medical_services_outlined,
            children: patientData['conditions']['chronic']
                .map<Widget>((condition) => _buildChipItem(condition, [const Color(0xFFFFE4B5), const Color(0xFFFFF8DC)]))
                .toList(),
          ),
          
          const SizedBox(height: 16),
          
          _buildSectionCard(
            title: getTranslation('allergies'),
            icon: Icons.warning_outlined,
            children: patientData['conditions']['allergies']
                .map<Widget>((allergy) => _buildChipItem(allergy, [const Color(0xFFF8BBD0), const Color(0xFFDDCDFF)]))
                .toList(),
          ),
          
          const SizedBox(height: 16),
          
          _buildSectionCard(
            title: "Family History",
            icon: Icons.family_restroom_outlined,
            children: patientData['conditions']['familyHistory']
                .map<Widget>((history) => _buildChipItem(history, [const Color(0xFF9DF0B3), const Color(0xFFBBF0F8)]))
                .toList(),
          ),
          
          const SizedBox(height: 16),
          
          _buildSectionCard(
            title: "Past Surgeries",
            icon: Icons.healing_outlined,
            children: patientData['conditions']['surgeries']
                .map<Widget>((surgery) => _buildChipItem(surgery, [const Color(0xFFBBF0F8), const Color(0xFFDDCDFF)]))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStatusTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard(
            title: "Vital Signs",
            icon: Icons.monitor_heart_outlined,
            children: [
              _buildVitalRow("Blood Pressure", patientData['vitals']['bp'], Icons.favorite_rounded),
              _buildVitalRow("Pulse", patientData['vitals']['pulse'], Icons.timeline_rounded),
              _buildVitalRow("Temperature", patientData['vitals']['temperature'], Icons.thermostat_rounded),
              _buildVitalRow("Oxygen", patientData['vitals']['oxygen'], Icons.air_rounded),
              _buildVitalRow("BMI", patientData['vitals']['bmi'], Icons.scale_rounded),
              const Divider(color: Color(0xFFDDCDFF)),
              Text(
                "Last recorded: ${patientData['vitals']['lastRecorded']}",
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF8B93A6),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          _buildSectionCard(
            title: getTranslation('medications'),
            icon: Icons.medication_outlined,
            children: patientData['medications']
                .map<Widget>((med) => _buildMedicationItem(med))
                .toList(),
          ),
          
          const SizedBox(height: 16),
          
          _buildSectionCard(
            title: getTranslation('vaccinations'),
            icon: Icons.vaccines_outlined,
            children: [
              _buildVaccinationRow("COVID-19", patientData['vaccinations']['covid'], true),
              _buildVaccinationRow("Tetanus", patientData['vaccinations']['tetanus'], true),
              _buildVaccinationRow("Hepatitis B", patientData['vaccinations']['hepatitis'], true),
            ],
          ),
          
          const SizedBox(height: 16),
          
          _buildSectionCard(
            title: "Lifestyle Factors",
            icon: Icons.self_improvement_outlined,
            children: [
              _buildInfoRow("Smoking", patientData['lifestyle']['smoking']),
              _buildInfoRow("Alcohol", patientData['lifestyle']['alcohol']),
              _buildInfoRow("Work Environment", patientData['lifestyle']['workEnvironment']),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportsInsuranceTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard(
            title: "Health Insurance",
            icon: Icons.health_and_safety_outlined,
            children: patientData['insurance']
                .map<Widget>((insurance) => _buildInsuranceItem(insurance))
                .toList(),
          ),
          
          const SizedBox(height: 16),
          
          _buildSectionCard(
            title: "Medical Reports",
            icon: Icons.description_outlined,
            children: [
              _buildReportItem("Blood Test Report", "September 10, 2025", "Normal"),
              _buildReportItem("Chest X-Ray", "August 15, 2025", "Clear"),
              _buildReportItem("ECG Report", "July 20, 2025", "Normal Sinus Rhythm"),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9DF0B3).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.upload_file_rounded, color: Color(0xFF2D3748), size: 32),
                const SizedBox(height: 12),
                const Text(
                  "Upload Medical Reports",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Add lab reports, X-rays, prescriptions",
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF4A5568),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("📁 File upload feature coming soon!"),
                        backgroundColor: Color(0xFF6B73FF),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text("Upload Files"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B73FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBBF0F8).withOpacity(0.2),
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
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6B73FF), Color(0xFF8B93A6)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6B73FF),
                  ),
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF8B93A6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF2D3748),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChipItem(String text, List<Color> colors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8, right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF2D3748),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildVitalRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF2D3748), size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF8B93A6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF2D3748),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationItem(Map<String, dynamic> medication) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF8F9FA), Color(0xFFDDCDFF)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFDDCDFF).withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6B73FF), Color(0xFF8B93A6)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.medication_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medication['name'],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                Text(
                  "${medication['dosage']} - ${medication['frequency']}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8B93A6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccinationRow(String vaccine, String status, bool isCompleted) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isCompleted 
                  ? [const Color(0xFF9DF0B3), const Color(0xFFBBF0F8)]
                  : [const Color(0xFFFFE4B5), const Color(0xFFFFF8DC)],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isCompleted ? Icons.check_circle_rounded : Icons.schedule_rounded,
              color: const Color(0xFF2D3748),
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              vaccine,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF8B93A6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              color: isCompleted ? const Color(0xFF2D3748) : const Color(0xFF8B93A6),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsuranceItem(Map<String, dynamic> insurance) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: insurance['scheme'] == 'PM-JAY'
            ? [const Color(0xFF9DF0B3), const Color(0xFFBBF0F8)]
            : [const Color(0xFFF8BBD0), const Color(0xFFDDCDFF)],
        ),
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
              color: const Color(0xFF2D3748),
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
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                Text(
                  "ID: ${insurance['id']}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF4A5568),
                  ),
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
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportItem(String name, String date, String result) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF8F9FA), Color(0xFFBBF0F8)],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBBF0F8).withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6B73FF), Color(0xFF8B93A6)],
              ),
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
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                ),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8B93A6),
                  ),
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
              result,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
