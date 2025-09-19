import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import 'healthDetails.dart';
import 'services/localization_service.dart';

class SchemesPage extends StatefulWidget {
  final String language;
  const SchemesPage({super.key, required this.language});

  @override
  State<SchemesPage> createState() => _SchemesPageState();
}

class _SchemesPageState extends State<SchemesPage> with TickerProviderStateMixin {
  String selectedSchemeFilter = 'all';
  String selectedDistanceFilter = 'all';
  late AnimationController _animationController;
  
  // ✅ Location tracking variables
  Position? _userLocation;
  bool _isLocationLoading = true;
  String _locationStatus = 'Getting your location...';

  // ✅ REAL HOSPITAL DATA from your kerala_pmjay1.csv
  List<Map<String, dynamic>> hospitals = [
    {
      'name': 'District Model Hospital Peroorkada',
      'location': 'Thiruvananthapuram',
      'address': 'Peroorkada, Thiruvananthapuram, Kerala',
      'latitude': 8.53549274,
      'longitude': 76.96732942,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['General Medicine', 'Surgery', 'Emergency Care'],
      'rating': 4.2,
      'contact': '+91 471 2432071',
      'email': 'dmhperoorkada@gmail.com',
      'timing': '24/7 Emergency | OPD: 8AM-5PM',
      'eligible': true,
    },
    {
      'name': 'Taluk Head Quarters Hospital Malayinkil',
      'location': 'Thiruvananthapuram',
      'address': 'Malayinkil, Thiruvananthapuram, Kerala',
      'latitude': 8.483510743,
      'longitude': 77.04497295,
      'distance': 0.0,
      'schemes': ['PM-JAY'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
      },
      'specialties': ['General Medicine', 'Pediatrics', 'Emergency'],
      'rating': 4.0,
      'contact': '+91 984 7669095',
      'email': 'thmkyl@gmail.com',
      'timing': '24/7 Emergency | OPD: 9AM-5PM',
      'eligible': true,
    },
    {
      'name': 'Taluk Hospital Varkala',
      'location': 'Thiruvananthapuram',
      'address': 'Varkala, Thiruvananthapuram, Kerala',
      'latitude': 8.733242107,
      'longitude': 76.72021567,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['General Medicine', 'Surgery', 'Maternity'],
      'rating': 4.3,
      'contact': '+91 470 2602549',
      'email': 'prothvarkala@gmail.com',
      'timing': '24/7 Emergency | OPD: 8AM-6PM',
      'eligible': true,
    },
    {
      'name': 'District Hospital Nedumangad',
      'location': 'Thiruvananthapuram',
      'address': 'Nedumangad, Thiruvananthapuram, Kerala',
      'latitude': 8.60370148102727,
      'longitude': 77.00091621,
      'distance': 0.0,
      'schemes': ['PM-JAY'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
      },
      'specialties': ['Multi-Specialty', 'Surgery', 'ICU'],
      'rating': 4.1,
      'contact': '+91 974 7211414',
      'email': 'thqhndd@gmail.com',
      'timing': '24/7 All Services',
      'eligible': true,
    },
    {
      'name': 'General Hospital Trivandrum',
      'location': 'Thiruvananthapuram',
      'address': 'General Hospital Road, Thiruvananthapuram',
      'latitude': 8.499869331,
      'longitude': 76.94347656,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['Multi-Specialty', 'Emergency', 'Trauma Care'],
      'rating': 4.5,
      'contact': '+91 471 2303870',
      'email': 'generalhospitaltrivandrum@gmail.com',
      'timing': '24/7 All Services',
      'eligible': true,
    },
    {
      'name': 'Sree Chitra Tirunal Institute',
      'location': 'Thiruvananthapuram',
      'address': 'SCTIMST Campus, Thiruvananthapuram',
      'latitude': 8.52150155,
      'longitude': 76.92587253,
      'distance': 0.0,
      'schemes': ['PM-JAY'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
      },
      'specialties': ['Cardiology', 'Cardiothoracic Surgery', 'Neurology'],
      'rating': 4.9,
      'contact': '+91 944 6473469',
      'email': 'amo@sctimst.ac.in',
      'timing': '24/7 Emergency | OPD: 8AM-4PM',
      'eligible': true,
    },
    {
      'name': 'Medical College Thiruvananthapuram',
      'location': 'Thiruvananthapuram',
      'address': 'Medical College P.O, Thiruvananthapuram',
      'latitude': 8.528099038,
      'longitude': 76.92885545,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['Multi-Specialty', 'Medical Education', 'Research'],
      'rating': 4.7,
      'contact': '+91 974 7211427',
      'email': 'promedicalcollegetvm@gmail.com',
      'timing': '24/7 Emergency | OPD: 9AM-5PM',
      'eligible': true,
    },
    {
      'name': 'Regional Cancer Centre',
      'location': 'Thiruvananthapuram',
      'address': 'RCC Campus, Thiruvananthapuram',
      'latitude': 8.521211743,
      'longitude': 76.925151,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['Oncology', 'Cancer Treatment', 'Radiation Therapy'],
      'rating': 4.6,
      'contact': '+91 940 0766250',
      'email': 'nmasha.70@gmail.com',
      'timing': '24/7 Cancer Care',
      'eligible': true,
    },
    {
      'name': 'Medical College Hospital Kollam',
      'location': 'Kollam',
      'address': 'Medical College, Kollam, Kerala',
      'latitude': 8.813367134,
      'longitude': 76.74923298,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['Multi-Specialty', 'Emergency', 'Medical Education'],
      'rating': 4.3,
      'contact': '+91 474 2575050',
      'email': 'progmchkollam@gmail.com',
      'timing': '24/7 All Services',
      'eligible': true,
    },
    {
      'name': 'Government Medical College Ernakulam',
      'location': 'Ernakulam',
      'address': 'Kalamassery, Ernakulam, Kerala',
      'latitude': 10.05364844,
      'longitude': 76.35554931,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['Cardiology', 'Neurology', 'Pediatrics', 'Surgery'],
      'rating': 4.4,
      'contact': '+91 484 2754419',
      'email': 'kaspgmcekm@gmail.com',
      'timing': '24/7 Emergency | OPD: 8AM-6PM',
      'eligible': true,
    },
    {
      'name': 'General Hospital Thrissur',
      'location': 'Thrissur',
      'address': 'Thrissur, Kerala',
      'latitude': 10.52320643,
      'longitude': 76.21728019,
      'distance': 0.0,
      'schemes': ['PM-JAY'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
      },
      'specialties': ['General Medicine', 'Surgery', 'Emergency'],
      'rating': 4.1,
      'contact': '+91 487 2427383',
      'email': 'prodhtsr@gmail.com',
      'timing': '24/7 Emergency | OPD: 9AM-5PM',
      'eligible': true,
    },
    {
      'name': 'Government Medical College Kottayam',
      'location': 'Kottayam',
      'address': 'Kottayam, Kerala',
      'latitude': 9.633381608,
      'longitude': 76.52094916,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['Multi-Specialty', 'Medical Education', 'Research'],
      'rating': 4.5,
      'contact': '+91 703 4725777',
      'email': 'pro.mchktm@gmail.com',
      'timing': '24/7 All Services',
      'eligible': true,
    },
    {
      'name': 'District Hospital Thodupuzha',
      'location': 'Idukki',
      'address': 'Thodupuzha, Idukki, Kerala',
      'latitude': 9.899980751,
      'longitude': 76.72671145,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['General Medicine', 'Surgery', 'Emergency'],
      'rating': 4.0,
      'contact': '+91 486 2224070',
      'email': 'rsbythqhtdpa@gmail.com',
      'timing': '24/7 Emergency | OPD: 8AM-5PM',
      'eligible': true,
    },
    {
      'name': 'Al Azhar Medical College',
      'location': 'Idukki',
      'address': 'Thodupuzha, Idukki, Kerala',
      'latitude': 9.939547436,
      'longitude': 76.72062992,
      'distance': 0.0,
      'schemes': ['PM-JAY'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
      },
      'specialties': ['Multi-Specialty', 'Medical Education'],
      'rating': 4.2,
      'contact': '+91 486 2284021',
      'email': 'hospital@aamc.org.in',
      'timing': '24/7 Emergency | OPD: 9AM-6PM',
      'eligible': true,
    },
    {
      'name': 'General Hospital Alappuzha',
      'location': 'Alappuzha',
      'address': 'Alappuzha, Kerala',
      'latitude': 9.4910616,
      'longitude': 76.34061456,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['General Medicine', 'Surgery', 'Maternity'],
      'rating': 4.2,
      'contact': '+91 944 7575730',
      'email': 'ghalappuzha@gmail.com',
      'timing': '24/7 Emergency | OPD: 8AM-6PM',
      'eligible': true,
    },
    {
      'name': 'Medical College Vandanam',
      'location': 'Alappuzha',
      'address': 'Vandanam, Alappuzha, Kerala',
      'latitude': 9.409180651,
      'longitude': 76.34737635,
      'distance': 0.0,
      'schemes': ['PM-JAY'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
      },
      'specialties': ['Multi-Specialty', 'Medical Education'],
      'rating': 4.4,
      'contact': '+91 984 7051170',
      'email': 'supdtdmchvandanam@gmail.com',
      'timing': '24/7 Emergency | OPD: 9AM-5PM',
      'eligible': true,
    },
    {
      'name': 'General Hospital Ernakulam',
      'location': 'Ernakulam',
      'address': 'Ernakulam, Kerala',
      'latitude': 9.972500735,
      'longitude': 76.28188289,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['General Medicine', 'Emergency', 'Surgery'],
      'rating': 4.0,
      'contact': '+91 484 2386000',
      'email': 'proghernakulam@gmail.com',
      'timing': '24/7 Emergency | OPD: 8AM-6PM',
      'eligible': true,
    },
    {
      'name': 'General Hospital Muvattupuzha',
      'location': 'Ernakulam',
      'address': 'Muvattupuzha, Ernakulam, Kerala',
      'latitude': 9.979471197,
      'longitude': 76.57972468,
      'distance': 0.0,
      'schemes': ['PM-JAY'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
      },
      'specialties': ['General Medicine', 'Surgery', 'Pediatrics'],
      'rating': 4.1,
      'contact': '+91 859 0319716',
      'email': 'prothqhmuvattupuzha@gmail.com',
      'timing': '24/7 Emergency | OPD: 9AM-5PM',
      'eligible': true,
    },
    {
      'name': 'General Hospital Irinjalakuda',
      'location': 'Thrissur',
      'address': 'Irinjalakuda, Thrissur, Kerala',
      'latitude': 10.34848608,
      'longitude': 76.21844528,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['General Medicine', 'Surgery', 'Emergency'],
      'rating': 3.9,
      'contact': '+91 940 0063447',
      'email': 'thqhijk@gmail.com',
      'timing': '24/7 Emergency | OPD: 8AM-5PM',
      'eligible': true,
    },
    {
      'name': 'General Hospital Kottayam',
      'location': 'Kottayam',
      'address': 'Kottayam, Kerala',
      'latitude': 9.590126873,
      'longitude': 76.52596009,
      'distance': 0.0,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['General Medicine', 'Surgery', 'Maternity'],
      'rating': 4.2,
      'contact': '+91 481 2563611',
      'email': 'districthospitalktm@gmail.com',
      'timing': '24/7 Emergency | OPD: 8AM-6PM',
      'eligible': true,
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
          'Please enable location services to see accurate distances to hospitals.');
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
            'Location permission is required to calculate distances to hospitals.');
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

      // Calculate distances for all hospitals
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

  // ✅ Calculate distances from user location to all hospitals
  void _calculateDistances() {
    if (_userLocation == null) return;

    setState(() {
      for (int i = 0; i < hospitals.length; i++) {
        double distance = Geolocator.distanceBetween(
          _userLocation!.latitude,
          _userLocation!.longitude,
          hospitals[i]['latitude'],
          hospitals[i]['longitude'],
        );
        
        // Convert meters to kilometers and round to 1 decimal place
        hospitals[i]['distance'] = double.parse((distance / 1000).toStringAsFixed(1));
      }
      
      // Sort hospitals by distance (nearest first)
      hospitals.sort((a, b) => a['distance'].compareTo(b['distance']));
      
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

  List<Map<String, dynamic>> get filteredHospitals {
    List<Map<String, dynamic>> filtered = hospitals;

    // Filter by scheme
    if (selectedSchemeFilter == 'PM-JAY') {
      filtered = filtered.where((hospital) => hospital['schemes'].contains('PM-JAY')).toList();
    } else if (selectedSchemeFilter == 'AWAZ') {
      filtered = filtered.where((hospital) => hospital['schemes'].contains('AWAZ')).toList();
    }

    // Filter by distance (only if location is available)
    if (_userLocation != null) {
      if (selectedDistanceFilter == 'nearby') {
        filtered = filtered.where((hospital) => hospital['distance'] <= 10).toList();
      } else if (selectedDistanceFilter == 'moderate') {
        filtered = filtered.where((hospital) => hospital['distance'] > 10 && hospital['distance'] <= 50).toList();
      } else if (selectedDistanceFilter == 'far') {
        filtered = filtered.where((hospital) => hospital['distance'] > 50).toList();
      }
    }

    return filtered;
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

  // ✅ Show scheme benefits popup
  void _showSchemeBenefits(String scheme, LocalizationService localization) {
    String benefits = '';
    if (scheme == 'PM-JAY') {
      benefits = '• ₹5 Lakh annual family coverage\n• Cashless treatment\n• Secondary and tertiary hospitalization\n• Pre-existing diseases covered\n• No age limit\n• Transportation allowance up to ₹1000\n• 1,393 medical packages covered\n• Free medicines and diagnostics';
    } else if (scheme == 'AWAZ') {
      benefits = '• ₹15,000 annual health coverage\n• ₹2 Lakh accident insurance\n• Maternity benefits\n• Occupational health support\n• Emergency medical assistance\n• Free health checkups\n• Medicine subsidy\n• Workplace injury coverage';
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            '$scheme Benefits',
            style: const TextStyle(color: Color(0xFF2D3748), fontWeight: FontWeight.bold),
          ),
          content: Text(
            benefits,
            style: const TextStyle(color: Color(0xFF4A5568), fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close', style: TextStyle(color: Color(0xFF6B73FF))),
            ),
          ],
        );
      },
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
                                    localization.translate('main_schemes'),
                                    style: const TextStyle(
                                      color: Color(0xFF2D3748),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _isLocationLoading ? _locationStatus : 'Empanelled Hospitals',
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
                                '📍 Location found • Showing accurate distances • ${hospitals.length} hospitals nearby',
                                style: const TextStyle(
                                  color: Color(0xFF059669),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            if (_userLocation != null)
                              Text(
                                '(${_userLocation!.latitude.toStringAsFixed(4)}, ${_userLocation!.longitude.toStringAsFixed(4)})',
                                style: const TextStyle(
                                  color: Color(0xFF059669),
                                  fontSize: 10,
                                  fontFamily: 'monospace',
                                ),
                              ),
                          ],
                        ),
                      ),

                    // Scheme Cards
                    Container(
                      margin: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          // PM-JAY Card
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _showSchemeBenefits('PM-JAY', localization),
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFA7F3D0), Color(0xFFBBF7D0)],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFA7F3D0).withOpacity(0.2),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.3),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.security,
                                        color: Color(0xFF059669),
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      "PM-JAY",
                                      style: TextStyle(
                                        color: Color(0xFF065F46),
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "₹5L Coverage\nCashless Treatment",
                                      style: TextStyle(
                                        color: Color(0xFF047857),
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // AWAZ Card
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _showSchemeBenefits('AWAZ', localization),
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFCE7F6), Color(0xFFFDF4FF)],
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFCE7F6).withOpacity(0.2),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.3),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.work,
                                        color: Color(0xFFBE185D),
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      "AWAZ",
                                      style: TextStyle(
                                        color: Color(0xFF9F1239),
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "Migrant Workers\nAccident Cover",
                                      style: TextStyle(
                                        color: Color(0xFFBE185D),
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Filter Section
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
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
                              title: 'Filter by Scheme',
                              currentValue: selectedSchemeFilter,
                              items: ['all', 'PM-JAY', 'AWAZ'],
                              itemLabels: ['All', 'PM-JAY', 'AWAZ'],
                              onChanged: (String? newValue) {
                                setState(() {
                                  selectedSchemeFilter = newValue!;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildFilterDropdown(
                              title: 'Filter by Distance',
                              currentValue: selectedDistanceFilter,
                              items: ['all', 'nearby', 'moderate', 'far'],
                              itemLabels: ['All', '< 10km', '10-50km', '> 50km'],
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

                    // Hospital Cards List
                    Expanded(
                      child: AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return ListView.builder(
                            padding: const EdgeInsets.all(20),
                            itemCount: filteredHospitals.length,
                            itemBuilder: (context, index) {
                              final hospital = filteredHospitals[index];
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
                                child: _buildHospitalCard(hospital, localization),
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

  Widget _buildHospitalCard(Map<String, dynamic> hospital, LocalizationService localization) {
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
          // Hospital Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital['name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hospital['location'],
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
                        ? "${hospital['distance']}km away"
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
          // Scheme Tags
          Wrap(
            spacing: 8,
            children: (hospital['schemes'] as List<dynamic>).map((scheme) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFBBF0F8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  scheme,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF6B73FF),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          // Savings Info
          Text(
            "Savings: ${hospital['savings'].values.join(', ')}",
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF4A5568),
            ),
          ),
          const SizedBox(height: 8),
          // Specialties
          Text(
            "Specialties: ${(hospital['specialties'] as List<dynamic>).join(', ')}",
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF4A5568),
            ),
          ),
          const SizedBox(height: 8),
          // Rating and Address
          Row(
            children: [
              Icon(Icons.star, color: const Color(0xFF6B73FF), size: 14),
              const SizedBox(width: 4),
              Text(
                "${hospital['rating']}",
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF4A5568),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  "📍 ${hospital['address']}",
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF8B93A6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Timing Info
          Row(
            children: [
              Expanded(
                child: Text(
                  "🕒 ${hospital['timing']}",
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF8B93A6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Action Buttons
          Row(
            children: [
              // Call Button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _launchUrl("tel:${hospital['contact']}"),
                  icon: const Icon(Icons.phone, size: 14),
                  label: const Text("Call", style: TextStyle(fontSize: 11)),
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
              // Get Directions Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _launchUrl("https://maps.google.com/?q=${hospital['latitude']},${hospital['longitude']}"),
                  icon: const Icon(Icons.directions, size: 14),
                  label: const Text("Directions", style: TextStyle(fontSize: 11)),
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
              const SizedBox(width: 8),
              // Eligibility Status
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: hospital['eligible'] ? const Color(0xFFA7F3D0) : const Color(0xFFFCE7F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        hospital['eligible'] ? Icons.check_circle : Icons.cancel,
                        size: 14,
                        color: hospital['eligible'] ? const Color(0xFF059669) : const Color(0xFFBE185D),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        hospital['eligible'] ? "Eligible" : "Not Eligible",
                        style: TextStyle(
                          fontSize: 11,
                          color: hospital['eligible'] ? const Color(0xFF059669) : const Color(0xFFBE185D),
                          fontWeight: FontWeight.w600,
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
    );
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      throw Exception('Could not launch $url');
    }
  }
}
