import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'healthDetails.dart';
import 'services/localization_service.dart';

class CampsPage extends StatefulWidget {
  final String language;
  const CampsPage({super.key, required this.language});
  @override
  State<CampsPage> createState() => _CampsPageState();
}

class _CampsPageState extends State<CampsPage> with TickerProviderStateMixin {
  String selectedSeatsFilter = 'all';
  String selectedDistanceFilter = 'all';
  late AnimationController _animationController;
  
  // ✅ ADDED: Booking management
  List<Map<String, dynamic>> bookedCamps = [];
  Map<String, List<String>> campAvailableDates = {
    'Bandhu Mobile Clinic': ['September 18, 2025', 'September 19, 2025', 'September 20, 2025', 'September 22, 2025'],
    'Kerala Community Health Drive': ['September 19, 2025', 'September 20, 2025', 'September 21, 2025', 'September 23, 2025'],
    'Rural Health & Wellness Camp': ['September 20, 2025', 'September 21, 2025', 'September 22, 2025', 'September 24, 2025'],
    'Mobile Health Initiative': ['September 21, 2025', 'September 22, 2025', 'September 23, 2025', 'September 25, 2025'],
    'Digital Health Awareness Camp': ['September 22, 2025', 'September 23, 2025', 'September 24, 2025', 'September 26, 2025'],
  };

  final List<Map<String, dynamic>> camps = [
    {
      'nameKey': 'camps_bandhuMobileClinic',
      'locationKey': 'camps_perumbavoorBengaliMarket',
      'addressKey': 'camps_marketRoadPerumbavoor',
      'timeKey': 'camps_nineAmToThreePm',
      'dateKey': 'camps_september18',
      'seats': 34,
      'distance': 2.5,
      'rating': 4.8,
      'benefitKeys': [
        'camps_freeCompleteHealthCheckup',
        'camps_bloodPressureSugarMonitoring',
        'camps_diabetesScreeningConsultation',
        'camps_freeMedicineDistribution',
        'camps_eyeDentalExamination',
        'camps_bmiWeightAssessment',
      ],
      'coordinates': '10.1102, 76.4729',
      'organizerKey': 'camps_keralaHealthDepartment',
      'contact': '+91 9876543210',
    },
    {
      'nameKey': 'camps_keralaCommunityHealthDrive',
      'locationKey': 'camps_kochiMedicalCollege',
      'addressKey': 'camps_kalamasseryKochi',
      'timeKey': 'camps_eightAmToFivePm',
      'dateKey': 'camps_september19',
      'seats': 50,
      'distance': 5.2,
      'rating': 4.9,
      'benefitKeys': [
        'camps_comprehensiveHealthScreening',
        'camps_cardiologyConsultation',
        'camps_cancerDetectionScreening',
        'camps_mentalHealthCounseling',
        'camps_childImmunizationProgram',
        'camps_womenHealthCheckup',
      ],
      'coordinates': '9.9312, 76.2673',
      'organizerKey': 'camps_kochiMedicalCollegeOrg',
      'contact': '+91 9876543211',
    },
    {
      'nameKey': 'camps_ruralHealthWellnessCamp',
      'locationKey': 'camps_thiruvananthapuramDistrictHospital',
      'addressKey': 'camps_medicalCollegeCampusTvm',
      'timeKey': 'camps_tenAmToFourPm',
      'dateKey': 'camps_september20',
      'seats': 25,
      'distance': 12.8,
      'rating': 4.7,
      'benefitKeys': [
        'camps_heartLungScreening',
        'camps_orthopaedicConsultation',
        'camps_nutritionDietGuidance',
        'camps_physiotherapySession',
        'camps_seniorCitizenSpecialCare',
        'camps_healthEducationWorkshop',
      ],
      'coordinates': '8.5241, 76.9366',
      'organizerKey': 'camps_districtHealthAuthority',
      'contact': '+91 9876543212',
    },
    {
      'nameKey': 'camps_mobileHealthInitiative',
      'locationKey': 'camps_palakkadCommunityCenter',
      'addressKey': 'camps_townHallRoadPalakkad',
      'timeKey': 'camps_sevenAmToTwoPm',
      'dateKey': 'camps_september21',
      'seats': 40,
      'distance': 8.3,
      'rating': 4.6,
      'benefitKeys': [
        'camps_prenatalCareCounseling',
        'camps_childDevelopmentAssessment',
        'camps_vaccinationImmunization',
        'camps_elderCareServices',
        'camps_healthInsuranceEnrollment',
        'camps_telemedicineConsultation',
      ],
      'coordinates': '10.7867, 76.6548',
      'organizerKey': 'camps_palakkadHealthSociety',
      'contact': '+91 9876543213',
    },
    {
      'nameKey': 'camps_digitalHealthAwarenessCamp',
      'locationKey': 'camps_kozhikodeMedicalHub',
      'addressKey': 'camps_beachRoadKozhikode',
      'timeKey': 'camps_nineAmToSixPm',
      'dateKey': 'camps_september22',
      'seats': 60,
      'distance': 15.7,
      'rating': 4.9,
      'benefitKeys': [
        'camps_digitalHealthRecordSetup',
        'camps_telemedicineTraining',
        'camps_healthAppDemonstration',
        'camps_onlineDoctorConsultation',
        'camps_healthMonitoringDevices',
        'camps_aiPoweredHealthAssessment',
      ],
      'coordinates': '11.2588, 75.7804',
      'organizerKey': 'camps_kozhikodeTechHealth',
      'contact': '+91 9876543214',
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredCamps {
    List<Map<String, dynamic>> filtered = camps;
    
    // Filter by seats
    if (selectedSeatsFilter == '20+') {
      filtered = filtered.where((camp) => camp['seats'] >= 20).toList();
    } else if (selectedSeatsFilter == '30+') {
      filtered = filtered.where((camp) => camp['seats'] >= 30).toList();
    } else if (selectedSeatsFilter == '40+') {
      filtered = filtered.where((camp) => camp['seats'] >= 40).toList();
    } else if (selectedSeatsFilter == '50+') {
      filtered = filtered.where((camp) => camp['seats'] >= 50).toList();
    }
    
    // Filter by distance
    if (selectedDistanceFilter == 'nearby') {
      filtered = filtered.where((camp) => camp['distance'] <= 5).toList();
    } else if (selectedDistanceFilter == 'moderate') {
      filtered = filtered.where((camp) => camp['distance'] > 5 && camp['distance'] <= 15).toList();
    } else if (selectedDistanceFilter == 'far') {
      filtered = filtered.where((camp) => camp['distance'] > 15).toList();
    }
    
    return filtered;
  }

  // ✅ ADDED: Check if camp is already booked for a specific date
  bool isCampBookedForDate(String campName, String date) {
    return bookedCamps.any((booking) => 
      booking['camp']['nameKey'] == campName && booking['selectedDate'] == date
    );
  }

  // ✅ ADDED: Check if any camp is booked for a specific date
  bool isDateBlocked(String date) {
    return bookedCamps.any((booking) => booking['selectedDate'] == date);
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

  // ✅ ADDED: Show date selection dialog
  void _showDateSelection(BuildContext context, Map<String, dynamic> camp, LocalizationService localization) {
    // Get camp name using localization
    String campName = localization.translate(camp['nameKey']);
    List<String> availableDates = campAvailableDates[campName] ?? [];
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            localization.translate('camps_selectDate'),
            style: const TextStyle(color: Color(0xFF2D3748), fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: availableDates.length,
              itemBuilder: (context, index) {
                String date = availableDates[index];
                bool isBlocked = isDateBlocked(date);
                bool isAlreadyBooked = isCampBookedForDate(camp['nameKey'], date);
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      isBlocked || isAlreadyBooked ? Icons.block : Icons.calendar_today,
                      color: isBlocked || isAlreadyBooked ? const Color(0xFF8B93A6) : const Color(0xFF6B73FF),
                    ),
                    title: Text(
                      date,
                      style: TextStyle(
                        color: isBlocked || isAlreadyBooked ? const Color(0xFF8B93A6) : const Color(0xFF2D3748),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      isAlreadyBooked ? localization.translate('camps_alreadyBooked') : 
                      isBlocked ? localization.translate('camps_otherCampBooked') : localization.translate('camps_available'),
                      style: TextStyle(
                        fontSize: 12,
                        color: isBlocked || isAlreadyBooked ? const Color(0xFF8B93A6) : const Color(0xFF4A5568),
                      ),
                    ),
                    onTap: (isBlocked || isAlreadyBooked) ? null : () {
                      Navigator.of(context).pop();
                      _showBookingConfirmation(context, camp, date, localization);
                    },
                    tileColor: isBlocked || isAlreadyBooked ? const Color(0xFFF8F9FA) : const Color(0xFFBBF0F8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(localization.translate('camps_cancel'), style: const TextStyle(color: Color(0xFF6B73FF))),
            ),
          ],
        );
      },
    );
  }

  // ✅ ADDED: Show booking confirmation dialog
  void _showBookingConfirmation(BuildContext context, Map<String, dynamic> camp, String selectedDate, LocalizationService localization) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            localization.translate('camps_bookingConfirmation'),
            style: const TextStyle(color: Color(0xFF2D3748), fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localization.translate('camps_campDetails'),
                style: const TextStyle(color: Color(0xFF6B73FF), fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              _buildConfirmationDetail(localization.translate('camps_campName'), localization.translate(camp['nameKey']), localization),
              _buildConfirmationDetail(localization.translate('camps_location'), localization.translate(camp['locationKey']), localization),
              _buildConfirmationDetail(localization.translate('camps_date'), selectedDate, localization),
              _buildConfirmationDetail(localization.translate('camps_time'), localization.translate(camp['timeKey']), localization),
              _buildConfirmationDetail(localization.translate('camps_organizer'), localization.translate(camp['organizerKey']), localization),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFBBF0F8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization.translate('camps_benefits'),
                      style: const TextStyle(color: Color(0xFF6B73FF), fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    ...camp['benefitKeys'].map<Widget>((benefitKey) => 
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.check, color: Color(0xFF6B73FF), size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                localization.translate(benefitKey),
                                style: const TextStyle(color: Color(0xFF2D3748), fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      )
                    ).toList(),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(localization.translate('camps_cancel'), style: const TextStyle(color: Color(0xFF8B93A6))),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _confirmBooking(context, camp, selectedDate, localization);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B73FF),
                foregroundColor: Colors.white,
              ),
              child: Text(localization.translate('camps_confirmBooking')),
            ),
          ],
        );
      },
    );
  }

  Widget _buildConfirmationDetail(String label, String value, LocalizationService localization) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              "$label:",
              style: const TextStyle(color: Color(0xFF8B93A6), fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Color(0xFF2D3748), fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ ADDED: Confirm booking and add to booked camps
  void _confirmBooking(BuildContext context, Map<String, dynamic> camp, String selectedDate, LocalizationService localization) {
    setState(() {
      bookedCamps.add({
        'camp': camp,
        'selectedDate': selectedDate,
        'bookingTime': DateTime.now(),
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "${localization.translate('camps_bookingSuccessful')}!\n${localization.translate(camp['nameKey'])} - $selectedDate",
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF6B73FF),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _openGoogleMaps(BuildContext context, String destinationKey, String coordinates, LocalizationService localization) async {
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final url = "https://www.google.com/maps/dir/?api=1&origin=${position.latitude},${position.longitude}&destination=$coordinates&travelmode=driving";
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } else {
        throw localization.translate('camps_couldNotLaunchMaps');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${localization.translate('camps_couldNotOpenMaps')} $e"),
          backgroundColor: const Color(0xFF6B73FF),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localization, child) {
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
                    // Navigation Header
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
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_rounded,
                                color: Color(0xFF6B73FF), // ✅ Primary Blue
                                size: 20,
                              ),
                            ),
                          ),
                          
                          Expanded(
                            child: Center(
                              child: Text(
                                localization.translate('camps_nearbyCamps'),
                                style: const TextStyle(
                                  color: Color(0xFF2D3748), // ✅ Dark text
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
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
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.language,
                                color: Color(0xFF6B73FF), // ✅ Primary Blue
                                size: 20,
                              ),
                            ),
                          ),
                          
                          const SizedBox(width: 8),
                          
                          // ✅ ADDED: Profile Icon
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HealthDetailsPage(language: widget.language))),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFBBF0F8), // ✅ Light Blue
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.account_circle_outlined,
                                color: Color(0xFF6B73FF), // ✅ Primary Blue
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Filter Section
                    Container(
                      margin: const EdgeInsets.all(20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFBBF0F8).withOpacity(0.3), // ✅ Light Blue shadow
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildFilterDropdown(
                              title: localization.translate('camps_filterSeats'),
                              currentValue: selectedSeatsFilter,
                              items: ['all', '20+', '30+', '40+', '50+'],
                              itemLabels: [
                                localization.translate('camps_all'),
                                localization.translate('camps_twentyPlus'),
                                localization.translate('camps_thirtyPlus'),
                                localization.translate('camps_fortyPlus'),
                                localization.translate('camps_fiftyPlus'),
                              ],
                              onChanged: (String? newValue) {
                                setState(() {
                                  selectedSeatsFilter = newValue!;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildFilterDropdown(
                              title: localization.translate('camps_filterDistance'),
                              currentValue: selectedDistanceFilter,
                              items: ['all', 'nearby', 'moderate', 'far'],
                              itemLabels: [
                                localization.translate('camps_all'),
                                localization.translate('camps_nearby'),
                                localization.translate('camps_moderate'),
                                localization.translate('camps_far'),
                              ],
                              onChanged: (String? newValue) {
                                setState(() {
                                  selectedDistanceFilter = newValue!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Camp Cards List
                    Expanded(
                      child: AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: filteredCamps.length,
                            itemBuilder: (context, index) {
                              final camp = filteredCamps[index];
                              
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(1.0, 0.0),
                                  end: Offset.zero,
                                ).animate(
                                  CurvedAnimation(
                                    parent: _animationController,
                                    curve: Interval(
                                      index * 0.1,
                                      1.0,
                                      curve: Curves.easeOutBack,
                                    ),
                                  ),
                                ),
                                child: _buildCampCard(camp, localization),
                              );
                            },
                          );
                        },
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

  Widget _buildFilterDropdown({
    required String title,
    required String currentValue,
    required List<String> items,
    required List<String> itemLabels,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF4A5568), // ✅ Light text
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: currentValue,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderSide: BorderSide(color: const Color(0xFFBBF0F8)), // ✅ Light Blue border
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: const Color(0xFFBBF0F8)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: const Color(0xFF6B73FF)), // ✅ Primary Blue border
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            isDense: true,
          ),
          items: items.asMap().entries.map((entry) {
            int index = entry.key;
            String item = entry.value;
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                itemLabels[index].toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF2D3748), // ✅ Dark text
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildCampCard(Map<String, dynamic> camp, LocalizationService localization) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBBF0F8).withOpacity(0.2), // ✅ Light Blue shadow
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Camp Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization.translate(camp['nameKey']),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748), // ✅ Dark text
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      localization.translate(camp['locationKey']),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF8B93A6), // ✅ Medium text
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFBBF0F8), // ✅ Light Blue
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${camp['distance']}${localization.translate('camps_kmAway')}",
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF6B73FF), // ✅ Primary Blue
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Camp Info
          Row(
            children: [
              Icon(Icons.calendar_today, color: const Color(0xFF6B73FF), size: 14), // ✅ Primary Blue
              const SizedBox(width: 4),
              Text(
                localization.translate(camp['dateKey']),
                style: const TextStyle(fontSize: 11, color: Color(0xFF4A5568)), // ✅ Light text
              ),
              const SizedBox(width: 16),
              Icon(Icons.access_time, color: const Color(0xFF6B73FF), size: 14),
              const SizedBox(width: 4),
              Text(
                localization.translate(camp['timeKey']),
                style: const TextStyle(fontSize: 11, color: Color(0xFF4A5568)),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          Row(
            children: [
              Icon(Icons.people, color: const Color(0xFF6B73FF), size: 14),
              const SizedBox(width: 4),
              Text(
                "${camp['seats']} ${localization.translate('camps_seatsAvailable')}",
                style: const TextStyle(fontSize: 11, color: Color(0xFF4A5568)),
              ),
              const SizedBox(width: 16),
              Icon(Icons.star, color: const Color(0xFF6B73FF), size: 14),
              const SizedBox(width: 4),
              Text(
                "${camp['rating']}",
                style: const TextStyle(fontSize: 11, color: Color(0xFF4A5568)),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          Text(
            "📍 ${localization.translate(camp['addressKey'])}",
            style: const TextStyle(fontSize: 10, color: Color(0xFF8B93A6)), // ✅ Medium text
          ),
          
          const SizedBox(height: 12),
          
          // Action Buttons
          Row(
            children: [
              // ✅ UPDATED: Book Now Button (was Register Now)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showDateSelection(context, camp, localization),
                  icon: const Icon(Icons.book_online, size: 14),
                  label: Text(localization.translate('camps_bookNow'), style: const TextStyle(fontSize: 11)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 8),
              
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _openGoogleMaps(context, camp['locationKey'], camp['coordinates'], localization),
                  icon: const Icon(Icons.directions, size: 14),
                  label: Text(localization.translate('camps_getDirections'), style: const TextStyle(fontSize: 11)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
                    side: const BorderSide(color: Color(0xFF6B73FF)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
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
