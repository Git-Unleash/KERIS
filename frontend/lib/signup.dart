import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'main.dart';

class SignupPage extends StatefulWidget {
  final String aadhaarNumber;
  final String phoneNumber;

  const SignupPage({
    super.key,
    required this.aadhaarNumber,
    required this.phoneNumber,
  });

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  
  // Controllers matching backend schema exactly
  final _fullNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _dobController = TextEditingController();
  final _addressController = TextEditingController();
  final _languageController = TextEditingController();
  final _bloodGroupController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _complaintController = TextEditingController();
  final _symptomsController = TextEditingController();
  final _emergencyNameController = TextEditingController();
  final _emergencyPhoneController = TextEditingController();
  final _occupationController = TextEditingController();
  final _homeStateController = TextEditingController();
  final _habitsController = TextEditingController();
  final _workEnvironmentTypeController = TextEditingController();
  final _familyHistoryDiabetesController = TextEditingController();
  final _familyHistoryHeartDiseaseController = TextEditingController();
  final _familyHistoryHypertensionController = TextEditingController();
  final _familyHistoryAllergiesController = TextEditingController();
  final _familyHistoryChronicConditionsController = TextEditingController();

  // Dropdown values
  String? _selectedGender;
  String? _selectedLanguage;
  String? _selectedBloodGroup;
  String? _selectedHomeState;

  // State variables
  int _currentStep = 0;
  bool _isLoading = false;
  String _message = '';
  bool _consent1 = true;
  bool _consent2 = true;

  // Options for dropdowns
  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _languages = ['Hindi', 'Tamil', 'Malayalam', 'Assamese', 'English'];
  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
  final List<String> _indianStates = [
    'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar', 'Chhattisgarh', 
    'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh', 'Jharkhand', 'Karnataka', 
    'Kerala', 'Madhya Pradesh', 'Maharashtra', 'Manipur', 'Meghalaya', 'Mizoram', 
    'Nagaland', 'Odisha', 'Punjab', 'Rajasthan', 'Sikkim', 'Tamil Nadu', 
    'Telangana', 'Tripura', 'Uttar Pradesh', 'Uttarakhand', 'West Bengal'
  ];

  final List<Map<String, String>> _steps = [
    {'title': 'Basic Info', 'subtitle': 'Personal details'},
    {'title': 'Health Info', 'subtitle': 'Medical history'},
    {'title': 'Family History', 'subtitle': 'Medical background'},
    {'title': 'Emergency', 'subtitle': 'Contact details'},
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _dobController.dispose();
    _addressController.dispose();
    _languageController.dispose();
    _bloodGroupController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _allergiesController.dispose();
    _medicationsController.dispose();
    _complaintController.dispose();
    _symptomsController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _occupationController.dispose();
    _homeStateController.dispose();
    _habitsController.dispose();
    _workEnvironmentTypeController.dispose();
    _familyHistoryDiabetesController.dispose();
    _familyHistoryHeartDiseaseController.dispose();
    _familyHistoryHypertensionController.dispose();
    _familyHistoryAllergiesController.dispose();
    _familyHistoryChronicConditionsController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  int _getAge(String dob) {
    if (dob.isEmpty) return 0;
    try {
      final birth = DateTime.parse(dob);
      final today = DateTime.now();
      int age = today.year - birth.year;
      if (today.month < birth.month || (today.month == birth.month && today.day < birth.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return 0;
    }
  }

  Future<void> _saveUserData(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', json.encode(userData));
      await prefs.setBool('is_logged_in', true);
      await prefs.setString('user_token', userData['healthId'] ?? 'token_placeholder');
      await prefs.setString('aadhaar_number', widget.aadhaarNumber);
      await prefs.setString('phone_number', widget.phoneNumber);
      await prefs.setString('registration_date', DateTime.now().toIso8601String());
      print('✅ User data saved successfully');
    } catch (e) {
      print('❌ Error saving user data: $e');
      throw Exception('Failed to save user data: $e');
    }
  }

  String _getCurrentLanguage() {
    final languageMap = {
      'Hindi': 'hindi', 'Tamil': 'tamil', 'Malayalam': 'malayalam',
      'Assamese': 'assamese', 'English': 'english',
    };
    return languageMap[_selectedLanguage] ?? 'english';
  }

  // ✅ FIXED: Complete validation function
  bool _validateAllFields() {
    // Step 1: Basic Info
    if (_fullNameController.text.trim().isEmpty) {
      setState(() => _message = 'Please enter your full name');
      _currentStep = 0;
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }
    
    if (_selectedGender == null) {
      setState(() => _message = 'Please select your gender');
      _currentStep = 0;
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }
    
    if (_dobController.text.isEmpty) {
      setState(() => _message = 'Please select your date of birth');
      _currentStep = 0;
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }
    
    if (_addressController.text.trim().isEmpty) {
      setState(() => _message = 'Please enter your address');
      _currentStep = 0;
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }
    
    if (_occupationController.text.trim().isEmpty) {
      setState(() => _message = 'Please enter your occupation');
      _currentStep = 0;
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }
    
    if (_selectedHomeState == null) {
      setState(() => _message = 'Please select your home state');
      _currentStep = 0;
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }
    
    if (_selectedLanguage == null) {
      setState(() => _message = 'Please select your language');
      _currentStep = 0;
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }
    
    if (_habitsController.text.trim().isEmpty) {
      setState(() => _message = 'Please enter your habits');
      _currentStep = 0;
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }
    
    if (_workEnvironmentTypeController.text.trim().isEmpty) {
      setState(() => _message = 'Please enter your work environment');
      _currentStep = 0;
      _pageController.animateToPage(0, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }

    // Step 4: Emergency Contact
    if (_emergencyNameController.text.trim().isEmpty) {
      setState(() => _message = 'Please enter emergency contact name');
      _currentStep = 3;
      _pageController.animateToPage(3, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }
    
    if (_emergencyPhoneController.text.trim().isEmpty || _emergencyPhoneController.text.trim().length != 10) {
      setState(() => _message = 'Please enter valid 10-digit emergency contact phone');
      _currentStep = 3;
      _pageController.animateToPage(3, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      return false;
    }
    
    return true;
  }

  // 🚀 COMPLETELY FIXED: _submitForm function
  Future<void> _submitForm() async {
    setState(() => _message = '');

    // Validate all required fields
    if (!_validateAllFields()) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      setState(() => _message = 'Please check all form fields');
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      print('🔄 Starting registration process...');

      // ✅ FIXED: Create patient data with CORRECT data types
      final patientData = <String, dynamic>{
        // ✅ String fields - required and optional
        'fullName': _fullNameController.text.trim(),
        'gender': _selectedGender ?? '',
        'phone': widget.phoneNumber,
        'address': _addressController.text.trim(),
        'language': _selectedLanguage ?? '',
        'bloodGroup': _selectedBloodGroup ?? '',
        'height': _heightController.text.trim().isNotEmpty ? _heightController.text.trim() : '',
        'weight': _weightController.text.trim().isNotEmpty ? _weightController.text.trim() : '',
        'allergies': _allergiesController.text.trim().isNotEmpty ? _allergiesController.text.trim() : '',
        'medications': _medicationsController.text.trim().isNotEmpty ? _medicationsController.text.trim() : '',
        'complaint': _complaintController.text.trim().isNotEmpty ? _complaintController.text.trim() : '',
        'symptoms': _symptomsController.text.trim().isNotEmpty ? _symptomsController.text.trim() : '',
        'emergencyName': _emergencyNameController.text.trim(),
        'emergencyPhone': _emergencyPhoneController.text.trim(),
        'occupation': _occupationController.text.trim(),
        'homeState': _selectedHomeState ?? '',
        'habits': _habitsController.text.trim(),
        'workEnvironmentType': _workEnvironmentTypeController.text.trim(),
        'familyHistoryDiabetes': _familyHistoryDiabetesController.text.trim().isNotEmpty ? _familyHistoryDiabetesController.text.trim() : '',
        'familyHistoryHeartDisease': _familyHistoryHeartDiseaseController.text.trim().isNotEmpty ? _familyHistoryHeartDiseaseController.text.trim() : '',
        'familyHistoryHypertension': _familyHistoryHypertensionController.text.trim().isNotEmpty ? _familyHistoryHypertensionController.text.trim() : '',
        'familyHistoryAllergies': _familyHistoryAllergiesController.text.trim().isNotEmpty ? _familyHistoryAllergiesController.text.trim() : '',
        'familyHistoryChronicConditions': _familyHistoryChronicConditionsController.text.trim().isNotEmpty ? _familyHistoryChronicConditionsController.text.trim() : '',
        'aadhaar': widget.aadhaarNumber,
        'status': 'Stable',
        'healthId': 'KL-MIG-2025-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
        
        // ✅ FIXED: Number field - convert to int properly
        'age': () {
          try {
            if (_ageController.text.trim().isNotEmpty) {
              return int.parse(_ageController.text.trim());
            } else if (_dobController.text.isNotEmpty) {
              return _getAge(_dobController.text);
            }
            return 25; // Default age
          } catch (e) {
            return 25;
          }
        }(),
        
        // ✅ FIXED: Date field - handle properly as ISO string or null
        'dob': () {
          try {
            if (_dobController.text.isNotEmpty) {
              return DateTime.parse(_dobController.text).toIso8601String();
            }
            return null;
          } catch (e) {
            return null;
          }
        }(),
        
        // ✅ FIXED: Date field - set to null
        'lastVisit': null,
        
        // ✅ FIXED: Boolean fields - ensure boolean values
        'consent1': _consent1 == true,
        'consent2': _consent2 == true,
        
        // ✅ FIXED: Array field - ensure proper empty array
        'fileUrls': <String>[],
      };

      // ✅ Debug logging
      print('🔍 REGISTRATION DATA CHECK:');
      print('  fullName: ${patientData['fullName']} (${patientData['fullName'].runtimeType})');
      print('  age: ${patientData['age']} (${patientData['age'].runtimeType})');
      print('  dob: ${patientData['dob']} (${patientData['dob'].runtimeType})');
      print('  gender: ${patientData['gender']} (${patientData['gender'].runtimeType})');
      print('  phone: ${patientData['phone']} (${patientData['phone'].runtimeType})');
      print('  consent1: ${patientData['consent1']} (${patientData['consent1'].runtimeType})');
      print('  consent2: ${patientData['consent2']} (${patientData['consent2'].runtimeType})');
      print('  fileUrls: ${patientData['fileUrls']} (${patientData['fileUrls'].runtimeType})');
      print('  healthId: ${patientData['healthId']}');

      // Simulate backend processing delay
      print('⏳ Processing registration...');
      await Future.delayed(const Duration(seconds: 2));
      
      // Save user data
      print('💾 Saving user data...');
      await _saveUserData(patientData);
      
      print('✅ Registration successful!');
      
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(
              language: _getCurrentLanguage(),
              userData: patientData,
            ),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      print('❌ REGISTRATION ERROR: $e');
      print('❌ Error details: ${e.toString()}');
      
      setState(() => _message = 'Registration failed: ${e.toString()}. Please check all fields and try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildMessageCard() {
    if (_message.isEmpty) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        border: Border.all(color: Colors.red[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error, color: Colors.red[600], size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(_message, style: TextStyle(color: Colors.red[700], fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    String? hint,
    bool required = false,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label${required ? ' *' : ''}',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF222222)),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF6B73FF), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          validator: validator ?? (required ? (value) => value?.isEmpty == true ? 'Please enter $label' : null : null),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label${required ? ' *' : ''}',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF222222)),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF6B73FF), width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          hint: Text('Select $label'),
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          onChanged: onChanged,
          validator: required ? (value) => value == null ? 'Please select $label' : null : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6B73FF),
        elevation: 0,
        title: const Text('KERIS', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Patient Registration',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF6B73FF)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Complete your KERIS health profile',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            _buildMessageCard(),

            // Step Progress
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: _steps.asMap().entries.map((entry) {
                  int index = entry.key;
                  return Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: index < _currentStep
                                ? Colors.green[500]
                                : index == _currentStep
                                    ? const Color(0xFF6B73FF)
                                    : Colors.white,
                            border: Border.all(
                              color: index <= _currentStep
                                  ? (index < _currentStep ? Colors.green[500]! : const Color(0xFF6B73FF))
                                  : Colors.grey[400]!,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: index < _currentStep
                              ? const Icon(Icons.check, color: Colors.white, size: 16)
                              : Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      color: index == _currentStep ? Colors.white : Colors.grey[600],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                        ),
                        if (index < _steps.length - 1)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: index < _currentStep ? Colors.green[500] : Colors.grey[300],
                            ),
                          ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            // Form Content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentStep = index),
                itemCount: _steps.length,
                itemBuilder: (context, index) {
                  switch (index) {
                    case 0: return _buildBasicInformationStep();
                    case 1: return _buildHealthInformationStep();
                    case 2: return _buildFamilyHistoryStep();
                    case 3: return _buildEmergencyContactStep();
                    default: return Container();
                  }
                },
              ),
            ),

            // Navigation Buttons
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: _currentStep > 0 ? _previousStep : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF222222),
                      side: const BorderSide(color: Color(0xFFDDDDDD)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [Icon(Icons.arrow_back, size: 16), SizedBox(width: 4), Text('Back')],
                    ),
                  ),
                  Text(
                    'Step ${_currentStep + 1} of ${_steps.length}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  if (_currentStep < _steps.length - 1)
                    ElevatedButton(
                      onPressed: _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B73FF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [Text('Next'), SizedBox(width: 4), Icon(Icons.arrow_forward, size: 16)],
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B73FF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: _isLoading
                          ? const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white))),
                                SizedBox(width: 6),
                                Text('Registering...'),
                              ],
                            )
                          : const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [Icon(Icons.check, size: 16), SizedBox(width: 4), Text('Register')],
                            ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInformationStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B73FF).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.person, color: Color(0xFF6B73FF), size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Basic Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF222222))),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _buildFormField(label: 'Full Name', controller: _fullNameController, required: true, hint: 'Enter full name'),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: _buildFormField(label: 'Age', controller: _ageController, required: true, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)])),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Date of Birth *', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF222222))),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _dobController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          hintText: 'Select DOB',
                          suffixIcon: Icon(Icons.calendar_today, size: 18),
                          border: OutlineInputBorder(),
                          focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF6B73FF), width: 2)),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            _dobController.text = date.toString().split(' ')[0];
                            _ageController.text = _getAge(_dobController.text).toString();
                          }
                        },
                        validator: (value) => value?.isEmpty == true ? 'Please select date of birth' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildDropdownField(label: 'Gender', value: _selectedGender, items: _genders, onChanged: (value) => setState(() => _selectedGender = value), required: true),
            const SizedBox(height: 16),

            _buildFormField(label: 'Current Address in Kerala', controller: _addressController, required: true, maxLines: 2, hint: 'Enter current address'),
            const SizedBox(height: 16),

            _buildFormField(label: 'Occupation', controller: _occupationController, required: true, hint: 'e.g., Construction Worker, Driver'),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: _buildDropdownField(label: 'Home State', value: _selectedHomeState, items: _indianStates, onChanged: (value) => setState(() => _selectedHomeState = value), required: true)),
                const SizedBox(width: 12),
                Expanded(child: _buildDropdownField(label: 'Language', value: _selectedLanguage, items: _languages, onChanged: (value) => setState(() => _selectedLanguage = value), required: true)),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: _buildFormField(label: 'Habits', controller: _habitsController, required: true, hint: 'e.g., Smoking, Drinking')),
                const SizedBox(width: 12),
                Expanded(child: _buildFormField(label: 'Work Environment', controller: _workEnvironmentTypeController, required: true, hint: 'e.g., Indoor, Outdoor')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthInformationStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B73FF).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.favorite, color: Color(0xFF6B73FF), size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Health Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF222222))),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(child: _buildDropdownField(label: 'Blood Group', value: _selectedBloodGroup, items: _bloodGroups, onChanged: (value) => setState(() => _selectedBloodGroup = value))),
                const SizedBox(width: 12),
                Expanded(child: _buildFormField(label: 'Height', controller: _heightController, hint: '170cm', keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: _buildFormField(label: 'Weight', controller: _weightController, hint: '70kg', keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 16),

            _buildFormField(label: 'Known Allergies', controller: _allergiesController, maxLines: 2, hint: 'List any known allergies'),
            const SizedBox(height: 16),

            _buildFormField(label: 'Current Medications', controller: _medicationsController, maxLines: 2, hint: 'List current medications'),
            const SizedBox(height: 16),

            _buildFormField(label: 'Current Complaint', controller: _complaintController, maxLines: 2, hint: 'Describe current health issues'),
            const SizedBox(height: 16),

            _buildFormField(label: 'Symptoms', controller: _symptomsController, maxLines: 2, hint: 'Describe any symptoms'),
          ],
        ),
      ),
    );
  }

  Widget _buildFamilyHistoryStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B73FF).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.family_restroom, color: Color(0xFF6B73FF), size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Family History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF222222))),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _buildFormField(label: 'Diabetes History', controller: _familyHistoryDiabetesController, hint: 'Any family history of diabetes'),
            const SizedBox(height: 16),

            _buildFormField(label: 'Heart Disease History', controller: _familyHistoryHeartDiseaseController, hint: 'Any family history of heart disease'),
            const SizedBox(height: 16),

            _buildFormField(label: 'Hypertension History', controller: _familyHistoryHypertensionController, hint: 'Any family history of high blood pressure'),
            const SizedBox(height: 16),

            _buildFormField(label: 'Allergies History', controller: _familyHistoryAllergiesController, hint: 'Any family history of allergies'),
            const SizedBox(height: 16),

            _buildFormField(label: 'Chronic Conditions', controller: _familyHistoryChronicConditionsController, maxLines: 2, hint: 'Any other chronic conditions in family'),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyContactStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B73FF).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.contact_emergency, color: Color(0xFF6B73FF), size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Emergency Contact', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF222222))),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(child: _buildFormField(label: 'Emergency Contact Name', controller: _emergencyNameController, required: true, hint: 'Full name')),
                const SizedBox(width: 12),
                Expanded(child: _buildFormField(label: 'Emergency Phone', controller: _emergencyPhoneController, required: true, hint: '9876543210', keyboardType: TextInputType.phone, inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)])),
              ],
            ),
            const SizedBox(height: 24),

            // Consent Checkboxes
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF6B73FF).withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  CheckboxListTile(
                    title: const Text('I consent to medical treatment', style: TextStyle(fontSize: 14)),
                    value: _consent1,
                    onChanged: (value) => setState(() => _consent1 = value ?? true),
                    activeColor: const Color(0xFF6B73FF),
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    title: const Text('I consent to data sharing for healthcare purposes', style: TextStyle(fontSize: 14)),
                    value: _consent2,
                    onChanged: (value) => setState(() => _consent2 = value ?? true),
                    activeColor: const Color(0xFF6B73FF),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Health ID Preview
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF6B73FF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.preview, color: Color(0xFF6B73FF), size: 18),
                      SizedBox(width: 8),
                      Text('Health ID Preview', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF6B73FF))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Name: ${_fullNameController.text.isEmpty ? "-" : _fullNameController.text}', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                  Text('Age: ${_ageController.text.isEmpty ? "-" : "${_ageController.text} years"}', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                  Text('Language: ${_selectedLanguage ?? "-"}', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                  Text('Blood Group: ${_selectedBloodGroup ?? "-"}', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                  Text('Emergency: ${_emergencyNameController.text.isEmpty ? "-" : _emergencyNameController.text}', style: TextStyle(fontSize: 12, color: Colors.grey[700])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
