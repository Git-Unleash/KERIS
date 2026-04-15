import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/localization_service.dart';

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
      'fullNameKey': 'healthDetails_rajKumarSharma',
      'age': 34,
      'genderKey': 'healthDetails_male',
      'idKey': 'healthDetails_healthIdNumber',
      'language': 'Hindi',
      'languageFlag': '🇮🇳',
      'bloodGroupKey': 'healthDetails_bPositive',
      'phoneKey': 'healthDetails_phoneNumber',
      'addressKey': 'healthDetails_keralaConstructionLtd',
      'homeState': 'Bihar',
      'occupationKey': 'healthDetails_constructionWorker',
      'currentEmployerKey': 'healthDetails_keralaConstructionLtd',
      'preferredLanguage': 'Hindi',
      'emergencyName': 'Ravi Kumar',
      'emergencyPhoneKey': 'healthDetails_emergencyPhone',
    },
    
    // Medical History & Lifestyle (Doctor/Professional entered)
    'medicalHistory': {
      'lastVisitKey': 'healthDetails_lastRecordedDate',
      'complaintKey': 'healthDetails_normal',
      'allergiesKey': 'healthDetails_penicillin',
      'currentMedicationsKey': 'healthDetails_metformin',
      'statusKey': 'healthDetails_active',
      'smokingHabitsKey': 'healthDetails_no',
      'workEnvironmentKey': 'healthDetails_dustHeavyLabor',
      'familyHistory': {
        'diabetesKey': 'healthDetails_diabetes',
        'heartDiseaseKey': 'healthDetails_heartDisease',
        'hypertensionKey': 'healthDetails_hypertension',
        'allergiesKey': 'healthDetails_no',
        'chronicConditionsKey': 'healthDetails_no'
      }
    },

    // Current Vitals & Health Status (Medical Professional input)
    'vitals': {
      'bloodPressureKey': 'healthDetails_bpValue',
      'pulseKey': 'healthDetails_pulseValue',
      'temperatureKey': 'healthDetails_tempValue',
      'oxygenSaturationKey': 'healthDetails_oxygenValue',
      'bmiKey': 'healthDetails_bmiValue',
      'weight': '70 kg',
      'height': '170 cm',
      'lastRecordedKey': 'healthDetails_lastRecordedDate'
    },

    // Medical Reports & Tests (Doctor uploaded)
    'reports': [
      {
        'reportId': 'RPT-2025-001',
        'visitTypeKey': 'healthDetails_bloodTestReport',
        'doctorName': 'Dr. Priya Nair',
        'dateOfVisitKey': 'healthDetails_september10',
        'chiefComplaintKey': 'healthDetails_normal',
        'diagnosisKey': 'healthDetails_normal',
        'treatmentKey': 'healthDetails_normal',
        'medicationsKey': 'healthDetails_metformin',
        'uploadedFiles': ['blood_test.pdf', 'chest_xray.jpg']
      },
      {
        'reportId': 'RPT-2025-002',
        'visitTypeKey': 'healthDetails_chestXRay',
        'doctorName': 'Dr. Suresh Kumar',
        'dateOfVisitKey': 'healthDetails_august15',
        'chiefComplaintKey': 'healthDetails_clear',
        'diagnosisKey': 'healthDetails_clear',
        'treatmentKey': 'healthDetails_clear',
        'medicationsKey': 'healthDetails_amlodipine',
        'uploadedFiles': ['ecg_report.pdf']
      }
    ],

    // Government Health Schemes (Official verification)
    'insurance': [
      {
        'schemeKey': 'healthDetails_pmJay',
        'idKey': 'healthDetails_pmjayId',
        'statusKey': 'healthDetails_active',
        'coverageAmount': '₹5,00,000',
        'validUntil': '31/12/2025'
      },
      {
        'schemeKey': 'healthDetails_awaz',
        'idKey': 'healthDetails_awazId',
        'statusKey': 'healthDetails_active',
        'coverageAmount': '₹15,000 + ₹2L accident',
        'validUntil': '31/03/2026'
      }
    ],

    // Vaccination Records (Medical professional input)
    'vaccinations': {
      'covid19Key': 'healthDetails_covidCompleted',
      'tetanusKey': 'healthDetails_tetanusUpdated',
      'hepatitsBKey': 'healthDetails_hepatitisCompleted',
      'influenza': 'Annual - 12/10/2024'
    }
  };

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
                      
                      // Flag mapping for your 5 languages only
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
                            localization.translate('healthDetails_healthProfile'),
                            style: const TextStyle(color: Color(0xFF2D3748), fontSize: 18, fontWeight: FontWeight.bold), // ✅ Dark text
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
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFBBF0F8).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.language, color: Color(0xFF6B73FF), size: 20), // ✅ Primary Blue
                        ),
                      ),
                      const SizedBox(width: 8),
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
                                  localization.translate(patientData['personal']['fullNameKey']),
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2D3748)), // ✅ Dark text
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      "${patientData['personal']['age']} ${localization.translate('healthDetails_years')} • ${localization.translate(patientData['personal']['genderKey'])}",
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
                                  "${localization.translate(patientData['personal']['occupationKey'])} • ${patientData['personal']['homeState']}",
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
                              localization.translate('healthDetails_bloodGroup'),
                              localization.translate(patientData['personal']['bloodGroupKey']),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoPill(
                              Icons.badge_rounded,
                              localization.translate('healthDetails_id'),
                              localization.translate(patientData['personal']['idKey']).split('-').last,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildInfoPill(
                              Icons.emergency_rounded,
                              'Status',
                              localization.translate(patientData['medicalHistory']['statusKey']),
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
                      Tab(text: localization.translate('healthDetails_personalInfo')),
                      Tab(text: localization.translate('healthDetails_medicalHistory')),
                      Tab(text: localization.translate('healthDetails_currentStatus')),
                      Tab(text: localization.translate('healthDetails_medicalReports')),
                      Tab(text: localization.translate('healthDetails_healthInsurance')),
                    ],
                  ),
                ),

                // Tab Content
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPersonalInfoTab(localization),
                      _buildMedicalHistoryTab(localization),
                      _buildCurrentVitalsTab(localization),
                      _buildMedicalReportsTab(localization),
                      _buildInsuranceSchemesTab(localization),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
  Widget _buildPersonalInfoTab(LocalizationService localization) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard(localization.translate('healthDetails_personalIdentification'), Icons.person_outline_rounded, [
            _buildInfoRow(localization.translate('healthDetails_fullName'), localization.translate(patientData['personal']['fullNameKey'])),
            _buildInfoRow(localization.translate('healthDetails_healthId'), localization.translate(patientData['personal']['idKey'])),
            _buildInfoRow(localization.translate('healthDetails_age'), "${patientData['personal']['age']} ${localization.translate('healthDetails_years')}"),
            _buildInfoRow(localization.translate('healthDetails_gender'), localization.translate(patientData['personal']['genderKey'])),
            _buildInfoRow(localization.translate('healthDetails_bloodGroup'), localization.translate(patientData['personal']['bloodGroupKey'])),
            _buildInfoRow(localization.translate('healthDetails_contact'), localization.translate(patientData['personal']['phoneKey'])),
            _buildInfoRow(localization.translate('healthDetails_employer'), localization.translate(patientData['personal']['currentEmployerKey'])),
            _buildInfoRow('Home State', patientData['personal']['homeState']),
            _buildInfoRow('Preferred Language', patientData['personal']['preferredLanguage']),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard(localization.translate('healthDetails_emergencyInformation'), Icons.emergency_rounded, [
            _buildInfoRow('Contact Name', patientData['personal']['emergencyName']),
            _buildInfoRow(localization.translate('healthDetails_emergencyContact'), localization.translate(patientData['personal']['emergencyPhoneKey'])),
          ]),
        ],
      ),
    );
  }

  // ✅ TAB 2: Medical History (Doctor/Professional input)
  Widget _buildMedicalHistoryTab(LocalizationService localization) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard(localization.translate('healthDetails_medicalHistory'), Icons.medical_services_outlined, [
            _buildInfoRow('Last Visit', localization.translate(patientData['medicalHistory']['lastVisitKey'])),
            _buildInfoRow('Chief Complaint', localization.translate(patientData['medicalHistory']['complaintKey'])),
            _buildInfoRow('Current Status', localization.translate(patientData['medicalHistory']['statusKey'])),
            _buildInfoRow(localization.translate('healthDetails_allergies'), localization.translate(patientData['medicalHistory']['allergiesKey'])),
            _buildInfoRow(localization.translate('healthDetails_medications'), localization.translate(patientData['medicalHistory']['currentMedicationsKey'])),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard(localization.translate('healthDetails_lifestyleFactors'), Icons.self_improvement_outlined, [
            _buildInfoRow(localization.translate('healthDetails_smoking'), localization.translate(patientData['medicalHistory']['smokingHabitsKey'])),
            _buildInfoRow(localization.translate('healthDetails_workEnvironment'), localization.translate(patientData['medicalHistory']['workEnvironmentKey'])),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard(localization.translate('healthDetails_familyHistory'), Icons.family_restroom_outlined, [
            _buildInfoRow(localization.translate('healthDetails_diabetes'), localization.translate(patientData['medicalHistory']['familyHistory']['diabetesKey'])),
            _buildInfoRow(localization.translate('healthDetails_heartDisease'), localization.translate(patientData['medicalHistory']['familyHistory']['heartDiseaseKey'])),
            _buildInfoRow(localization.translate('healthDetails_hypertension'), localization.translate(patientData['medicalHistory']['familyHistory']['hypertensionKey'])),
            _buildInfoRow('Family Allergies', localization.translate(patientData['medicalHistory']['familyHistory']['allergiesKey'])),
            _buildInfoRow(localization.translate('healthDetails_conditions'), localization.translate(patientData['medicalHistory']['familyHistory']['chronicConditionsKey'])),
          ]),
        ],
      ),
    );
  }

  // ✅ TAB 3: Current Vitals & Health Status (Medical measurements)
  Widget _buildCurrentVitalsTab(LocalizationService localization) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard(localization.translate('healthDetails_vitalSigns'), Icons.monitor_heart_outlined, [
            _buildVitalRow(localization.translate('healthDetails_bloodPressure'), localization.translate(patientData['vitals']['bloodPressureKey']), Icons.favorite_rounded),
            _buildVitalRow(localization.translate('healthDetails_pulse'), localization.translate(patientData['vitals']['pulseKey']), Icons.timeline_rounded),
            _buildVitalRow(localization.translate('healthDetails_temperature'), localization.translate(patientData['vitals']['temperatureKey']), Icons.thermostat_rounded),
            _buildVitalRow(localization.translate('healthDetails_oxygen'), localization.translate(patientData['vitals']['oxygenSaturationKey']), Icons.air_rounded),
            _buildVitalRow(localization.translate('healthDetails_bmi'), localization.translate(patientData['vitals']['bmiKey']), Icons.scale_rounded),
            _buildVitalRow('Weight', patientData['vitals']['weight'], Icons.monitor_weight_rounded),
            _buildVitalRow('Height', patientData['vitals']['height'], Icons.height_rounded),
            const Divider(color: Color(0xFFBBF0F8)), // ✅ Light Blue divider
            Text(
              "${localization.translate('healthDetails_lastRecorded')} ${localization.translate(patientData['vitals']['lastRecordedKey'])}",
              style: const TextStyle(fontSize: 12, color: Color(0xFF8B93A6), fontStyle: FontStyle.italic), // ✅ Medium text
            ),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard(localization.translate('healthDetails_vaccinations'), Icons.vaccines_outlined, [
            _buildVaccinationRow(localization.translate('healthDetails_covid19'), localization.translate(patientData['vaccinations']['covid19Key']), true),
            _buildVaccinationRow(localization.translate('healthDetails_tetanus'), localization.translate(patientData['vaccinations']['tetanusKey']), true),
            _buildVaccinationRow(localization.translate('healthDetails_hepatitisB'), localization.translate(patientData['vaccinations']['hepatitsBKey']), true),
            _buildVaccinationRow('Influenza', patientData['vaccinations']['influenza'], true),
          ]),
        ],
      ),
    );
  }

  // ✅ TAB 4: Medical Reports (Doctor uploaded documents)
  Widget _buildMedicalReportsTab(LocalizationService localization) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard(localization.translate('healthDetails_medicalReports'), Icons.description_outlined, 
            patientData['reports'].map<Widget>((report) => _buildReportItem(report, localization)).toList(),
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
                Text(
                  localization.translate('healthDetails_medicalReports'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
                ),
                const SizedBox(height: 8),
                Text(
                  localization.translate('healthDetails_addLabReports'),
                  style: const TextStyle(fontSize: 14, color: Color(0xFF4A5568)), // ✅ Light text
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(localization.translate('healthDetails_fileUploadComingSoon')),
                      backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
                  icon: const Icon(Icons.info_outline_rounded),
                  label: Text(localization.translate('healthDetails_uploadFiles')),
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
  Widget _buildInsuranceSchemesTab(LocalizationService localization) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildSectionCard(localization.translate('healthDetails_healthInsurance'), Icons.health_and_safety_outlined, 
            patientData['insurance'].map<Widget>((insurance) => _buildInsuranceItem(insurance, localization)).toList(),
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
                  'Scheme Benefits',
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

  Widget _buildReportItem(Map<String, dynamic> report, LocalizationService localization) => Container(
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
                    localization.translate(report['visitTypeKey']),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
                  ),
                  Text(
                    "Dr. ${report['doctorName']} • ${localization.translate(report['dateOfVisitKey'])}",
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
          "Chief Complaint: ${localization.translate(report['chiefComplaintKey'])}",
          style: const TextStyle(fontSize: 12, color: Color(0xFF4A5568)), // ✅ Light text
        ),
        const SizedBox(height: 4),
        Text(
          "Diagnosis: ${localization.translate(report['diagnosisKey'])}",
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

  Widget _buildInsuranceItem(Map<String, dynamic> insurance, LocalizationService localization) => Container(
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
            localization.translate(insurance['schemeKey']) == localization.translate('healthDetails_pmJay') ? Icons.health_and_safety_rounded : Icons.work_rounded,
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
                localization.translate(insurance['schemeKey']),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
              ),
              Text(
                "ID: ${localization.translate(insurance['idKey'])}",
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
            localization.translate(insurance['statusKey']),
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF2D3748)), // ✅ Dark text
          ),
        ),
      ],
    ),
  );
}
