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
  String selectedDistanceFilter = 'all';
  late AnimationController _animationController;
  
  // ✅ Location tracking variables
  Position? _userLocation;
  bool _isLocationLoading = true;
  String _locationStatus = 'Getting your location...';
  
  // ✅ Booking management
  List<Map<String, dynamic>> bookedCamps = [];
  
  // ✅ FIXED: Booking dates using simple date format (language-independent)
  Map<String, List<String>> campAvailableDates = {
    'camps_bandhuMobileClinic': ['2025-09-18', '2025-09-19', '2025-09-20', '2025-09-22'],
    'camps_keralaCommunityHealthDrive': ['2025-09-19', '2025-09-20', '2025-09-21', '2025-09-23'],
    'camps_ruralHealthWellnessCamp': ['2025-09-20', '2025-09-21', '2025-09-22', '2025-09-24'],
    'camps_mobileHealthInitiative': ['2025-09-21', '2025-09-22', '2025-09-23', '2025-09-25'],
    'camps_digitalHealthAwarenessCamp': ['2025-09-22', '2025-09-23', '2025-09-24', '2025-09-26'],
  };

  // ✅ UPDATED: Camps with real Kerala coordinates and removed ratings/seats
  List<Map<String, dynamic>> camps = [
    {
      'nameKey': 'camps_bandhuMobileClinic',
      'locationKey': 'camps_perumbavoorBengaliMarket',
      'addressKey': 'camps_marketRoadPerumbavoor',
      'time': '09:00 - 15:00', // ✅ Simple time format (no localization keys)
      'date': '18 Sep 2025',
      'distance': 0.0, // Will be calculated
      'latitude': 10.1102,
      'longitude': 76.4729,
      'benefitKeys': [
        'camps_freeCompleteHealthCheckup',
        'camps_bloodPressureSugarMonitoring', 
        'camps_diabetesScreeningConsultation',
        'camps_freeMedicineDistribution',
        'camps_eyeDentalExamination',
      ],
      'organizerKey': 'camps_keralaHealthDepartment',
      'contact': '+91 9876543210',
    },
    {
      'nameKey': 'camps_keralaCommunityHealthDrive',
      'locationKey': 'camps_kochiMedicalCollege',
      'addressKey': 'camps_kalamasseryKochi',
      'time': '08:00 - 17:00',
      'date': '19 Sep 2025',
      'distance': 0.0,
      'latitude': 9.9312,
      'longitude': 76.2673,
      'benefitKeys': [
        'camps_comprehensiveHealthScreening',
        'camps_cardiologyConsultation',
        'camps_cancerDetectionScreening',
        'camps_mentalHealthCounseling',
        'camps_childImmunizationProgram',
      ],
      'organizerKey': 'camps_kochiMedicalCollegeOrg',
      'contact': '+91 9876543211',
    },
    {
      'nameKey': 'camps_ruralHealthWellnessCamp',
      'locationKey': 'camps_thiruvananthapuramDistrictHospital',
      'addressKey': 'camps_medicalCollegeCampusTvm',
      'time': '10:00 - 16:00',
      'date': '20 Sep 2025',
      'distance': 0.0,
      'latitude': 8.5241,
      'longitude': 76.9366,
      'benefitKeys': [
        'camps_heartLungScreening',
        'camps_orthopaedicConsultation',
        'camps_nutritionDietGuidance',
        'camps_physiotherapySession',
        'camps_seniorCitizenSpecialCare',
      ],
      'organizerKey': 'camps_districtHealthAuthority',
      'contact': '+91 9876543212',
    },
    {
      'nameKey': 'camps_mobileHealthInitiative',
      'locationKey': 'camps_palakkadCommunityCenter',
      'addressKey': 'camps_townHallRoadPalakkad',
      'time': '07:00 - 14:00',
      'date': '21 Sep 2025',
      'distance': 0.0,
      'latitude': 10.7867,
      'longitude': 76.6548,
      'benefitKeys': [
        'camps_prenatalCareCounseling',
        'camps_childDevelopmentAssessment',
        'camps_vaccinationImmunization',
        'camps_elderCareServices',
        'camps_healthInsuranceEnrollment',
      ],
      'organizerKey': 'camps_palakkadHealthSociety',
      'contact': '+91 9876543213',
    },
    {
      'nameKey': 'camps_digitalHealthAwarenessCamp',
      'locationKey': 'camps_kozhikodeMedicalHub',
      'addressKey': 'camps_beachRoadKozhikode',
      'time': '09:00 - 18:00',
      'date': '22 Sep 2025',
      'distance': 0.0,
      'latitude': 11.2588,
      'longitude': 75.7804,
      'benefitKeys': [
        'camps_digitalHealthRecordSetup',
        'camps_telemedicineTraining',
        'camps_healthAppDemonstration',
        'camps_onlineDoctorConsultation',
        'camps_healthMonitoringDevices',
      ],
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
    
    // ✅ Request location permission immediately when page loads
    _requestLocationAndCalculateDistances();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // ✅ Request location permission and calculate distances
  Future<void> _requestLocationAndCalculateDistances() async {
    try {
      setState(() {
        _locationStatus = 'Requesting location permission...';
        _isLocationLoading = true;
      });

      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _locationStatus = 'Location services disabled';
          _isLocationLoading = false;
        });
        _showLocationDialog('Location Services Disabled', 
          'Please enable location services to see accurate distances to camps.');
        return;
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _locationStatus = 'Requesting permission...';
        });
        
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _locationStatus = 'Location permission denied';
            _isLocationLoading = false;
          });
          _showLocationDialog('Permission Denied', 
            'Location permission is required to calculate distances to camps.');
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationStatus = 'Location permission permanently denied';
          _isLocationLoading = false;
        });
        _showLocationDialog('Permission Permanently Denied', 
          'Please enable location permission in device settings to see accurate distances.');
        return;
      }

      // Get current position
      setState(() {
        _locationStatus = 'Getting your location...';
      });

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      setState(() {
        _userLocation = position;
        _locationStatus = 'Location found • Calculating distances';
        _isLocationLoading = false;
      });

      // Calculate distances for all camps
      _calculateDistances();

    } catch (e) {
      setState(() {
        _locationStatus = 'Error getting location: $e';
        _isLocationLoading = false;
      });
      
      _showLocationDialog('Location Error', 
        'Could not get your location: $e\nDistances will be shown as approximate.');
    }
  }

  // ✅ Calculate distances from user location to all camps
  void _calculateDistances() {
    if (_userLocation == null) return;

    setState(() {
      for (int i = 0; i < camps.length; i++) {
        double distance = Geolocator.distanceBetween(
          _userLocation!.latitude,
          _userLocation!.longitude,
          camps[i]['latitude'],
          camps[i]['longitude'],
        );
        
        // Convert meters to kilometers and round to 1 decimal place
        camps[i]['distance'] = double.parse((distance / 1000).toStringAsFixed(1));
      }
      
      // Sort camps by distance (nearest first)
      camps.sort((a, b) => a['distance'].compareTo(b['distance']));
      
      _locationStatus = 'Distances calculated • Sorted by nearest';
    });
  }

  // ✅ Show location dialog
  void _showLocationDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.location_off, color: Color(0xFF6B73FF)),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: const TextStyle(fontSize: 16))),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK', style: TextStyle(color: Color(0xFF6B73FF))),
            ),
            if (title.contains('Permission'))
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Geolocator.openAppSettings();
                },
                child: const Text('Settings', style: TextStyle(color: Color(0xFF6B73FF))),
              ),
          ],
        );
      },
    );
  }

  List<Map<String, dynamic>> get filteredCamps {
    List<Map<String, dynamic>> filtered = camps;
    
    // Filter by distance (only if location is available)
    if (_userLocation != null) {
      if (selectedDistanceFilter == 'nearby') {
        filtered = filtered.where((camp) => camp['distance'] <= 5).toList();
      } else if (selectedDistanceFilter == 'moderate') {
        filtered = filtered.where((camp) => camp['distance'] > 5 && camp['distance'] <= 15).toList();
      } else if (selectedDistanceFilter == 'far') {
        filtered = filtered.where((camp) => camp['distance'] > 15).toList();
      }
    }
    
    return filtered;
  }

  // ✅ Check if camp is already booked for a specific date
  bool isCampBookedForDate(String campName, String date) {
    return bookedCamps.any((booking) => 
      booking['camp']['nameKey'] == campName && booking['selectedDate'] == date
    );
  }

  // ✅ Check if any camp is booked for a specific date
  bool isDateBlocked(String date) {
    return bookedCamps.any((booking) => booking['selectedDate'] == date);
  }

  // ✅ Show language selector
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
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Choose Language',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF2D3748)),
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

  // ✅ FIXED: Show date selection dialog (works in all languages)
  void _showDateSelection(BuildContext context, Map<String, dynamic> camp, LocalizationService localization) {
    List<String> availableDates = campAvailableDates[camp['nameKey']] ?? [];
    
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
                
                // ✅ FIXED: Format date display for all languages
                String displayDate = _formatDateForDisplay(date);
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      isBlocked || isAlreadyBooked ? Icons.block : Icons.calendar_today,
                      color: isBlocked || isAlreadyBooked ? const Color(0xFF8B93A6) : const Color(0xFF6B73FF),
                    ),
                    title: Text(
                      displayDate,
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

  // ✅ Format date for display (language-independent)
  String _formatDateForDisplay(String dateString) {
    try {
      // Convert from 'YYYY-MM-DD' to readable format
      List<String> parts = dateString.split('-');
      if (parts.length == 3) {
        int year = int.parse(parts[0]);
        int month = int.parse(parts[1]);
        int day = int.parse(parts[2]);
        
        List<String> monthNames = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];
        
        return '$day ${monthNames[month - 1]} $year';
      }
    } catch (e) {
      print('Error formatting date: $e');
    }
    return dateString; // Fallback
  }

  // ✅ Show booking confirmation dialog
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
              _buildConfirmationDetail(localization.translate('camps_date'), _formatDateForDisplay(selectedDate), localization),
              _buildConfirmationDetail(localization.translate('camps_time'), camp['time'], localization), // ✅ Direct time display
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

  // ✅ Confirm booking and add to booked camps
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
          "${localization.translate('camps_bookingSuccessful')}!\n${localization.translate(camp['nameKey'])} - ${_formatDateForDisplay(selectedDate)}",
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF6B73FF),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _openGoogleMaps(BuildContext context, String destinationKey, Map<String, dynamic> camp, LocalizationService localization) async {
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final url = "https://www.google.com/maps/dir/?api=1&origin=${position.latitude},${position.longitude}&destination=${camp['latitude']},${camp['longitude']}&travelmode=driving";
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
                                color: const Color(0xFFBBF0F8),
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
                                color: Color(0xFF6B73FF),
                                size: 20,
                              ),
                            ),
                          ),
                          
                          Expanded(
                            child: Center(
                              child: Column(
                                children: [
                                  Text(
                                    localization.translate('camps_nearbyCamps'),
                                    style: const TextStyle(
                                      color: Color(0xFF2D3748),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _isLocationLoading ? _locationStatus : 'Health Camps Near You',
                                    style: TextStyle(
                                      color: _isLocationLoading ? const Color(0xFF6B73FF) : const Color(0xFF8B93A6),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          // Language selector button
                          GestureDetector(
                            onTap: () => _showLanguageSelector(context),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFBBF0F8),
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
                                color: Color(0xFF6B73FF),
                                size: 20,
                              ),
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
                                color: Color(0xFF6B73FF),
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ✅ Location Status Banner
                    if (_isLocationLoading)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        color: const Color(0xFFBBF0F8),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6B73FF)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _locationStatus,
                                style: const TextStyle(
                                  color: Color(0xFF6B73FF),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // ✅ User location info
                    if (_userLocation != null && !_isLocationLoading)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        color: const Color(0xFFA7F3D0),
                        child: Row(
                          children: [
                            const Icon(Icons.location_on, color: Color(0xFF059669), size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '📍 Location found • Showing accurate distances • ${camps.length} camps nearby',
                                style: const TextStyle(
                                  color: Color(0xFF059669),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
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
                            color: const Color(0xFFBBF0F8).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildFilterDropdown(
                              title: localization.translate('camps_filterDistance'),
                              currentValue: selectedDistanceFilter,
                              items: ['all', 'nearby', 'moderate', 'far'],
                              itemLabels: [
                                localization.translate('camps_all'),
                                '< 5km',
                                '5-15km',
                                '> 15km',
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
            color: Color(0xFF4A5568),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: currentValue,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderSide: BorderSide(color: const Color(0xFFBBF0F8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: const Color(0xFFBBF0F8)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: const Color(0xFF6B73FF)),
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
                  color: Color(0xFF2D3748),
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
            color: const Color(0xFFBBF0F8).withOpacity(0.2),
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
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      localization.translate(camp['locationKey']),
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
                  color: _userLocation != null ? const Color(0xFFA7F3D0) : const Color(0xFFBBF0F8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _userLocation != null ? Icons.near_me : Icons.location_off,
                      size: 12,
                      color: _userLocation != null ? const Color(0xFF059669) : const Color(0xFF6B73FF),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _userLocation != null 
                        ? "${camp['distance']}km away"
                        : "Location needed",
                      style: TextStyle(
                        fontSize: 10,
                        color: _userLocation != null ? const Color(0xFF059669) : const Color(0xFF6B73FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // ✅ FIXED: Simple Camp Info (removed ratings and seats)
          Row(
            children: [
              Icon(Icons.calendar_today, color: const Color(0xFF6B73FF), size: 14),
              const SizedBox(width: 4),
              Text(
                camp['date'], // ✅ Simple date display
                style: const TextStyle(fontSize: 11, color: Color(0xFF4A5568)),
              ),
              const SizedBox(width: 16),
              Icon(Icons.access_time, color: const Color(0xFF6B73FF), size: 14),
              const SizedBox(width: 4),
              Text(
                camp['time'], // ✅ Simple time display (works in all languages)
                style: const TextStyle(fontSize: 11, color: Color(0xFF4A5568)),
              ),
            ],
          ),
          
          const SizedBox(height: 8),
          
          Text(
            "📍 ${localization.translate(camp['addressKey'])}",
            style: const TextStyle(fontSize: 10, color: Color(0xFF8B93A6)),
          ),
          
          const SizedBox(height: 12),
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showDateSelection(context, camp, localization),
                  icon: const Icon(Icons.book_online, size: 14),
                  label: Text(localization.translate('camps_bookNow'), style: const TextStyle(fontSize: 11)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B73FF),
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
                  onPressed: () => _openGoogleMaps(context, camp['locationKey'], camp, localization),
                  icon: const Icon(Icons.directions, size: 14),
                  label: Text(localization.translate('camps_getDirections'), style: const TextStyle(fontSize: 11)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF6B73FF),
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
