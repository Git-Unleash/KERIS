import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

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
  
  final List<Map<String, dynamic>> hospitals = [
    {
      'name': 'AIIMS Kerala',
      'location': 'Kochi Medical College Campus',
      'address': 'Kalamassery, Ernakulam District, Kerala',
      'distance': 3.2,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['Cardiology', 'Neurology', 'Oncology', 'Orthopedics'],
      'rating': 4.8,
      'coordinates': '10.0889, 76.3394',
      'contact': '+91 484 2555000',
      'timing': '24/7 Emergency | OPD: 8AM-6PM',
    },
    {
      'name': 'Government Medical College',
      'location': 'Thiruvananthapuram',
      'address': 'Medical College P.O, Thiruvananthapuram',
      'distance': 8.5,
      'schemes': ['PM-JAY'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
      },
      'specialties': ['General Medicine', 'Surgery', 'Pediatrics', 'Gynecology'],
      'rating': 4.6,
      'coordinates': '8.5137, 76.9471',
      'contact': '+91 471 2528300',
      'timing': '24/7 Emergency | OPD: 9AM-5PM',
    },
    {
      'name': 'Kerala Institute of Medical Sciences',
      'location': 'Anayara, Thiruvananthapuram',
      'address': 'PB No. 1, Anayara P.O, Thiruvananthapuram',
      'distance': 12.1,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['Heart Surgery', 'Neurosurgery', 'Cancer Treatment', 'Kidney Transplant'],
      'rating': 4.9,
      'coordinates': '8.4380, 76.9490',
      'contact': '+91 471 3041000',
      'timing': '24/7 All Services',
    },
    {
      'name': 'Amrita Institute of Medical Sciences',
      'location': 'Kochi',
      'address': 'AIMS Ponekkara P.O, Kochi',
      'distance': 6.8,
      'schemes': ['PM-JAY'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
      },
      'specialties': ['Multi-Organ Transplant', 'Robotic Surgery', 'Cardiac Sciences'],
      'rating': 4.7,
      'coordinates': '10.0418, 76.3498',
      'contact': '+91 484 2851234',
      'timing': '24/7 Emergency | OPD: 8AM-8PM',
    },
    {
      'name': 'Rajiv Gandhi Centre for Biotechnology',
      'location': 'Thiruvananthapuram',
      'address': 'Thycaud P.O, Thiruvananthapuram',
      'distance': 15.3,
      'schemes': ['AWAZ'],
      'savings': {
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['Occupational Health', 'Worker Safety', 'Preventive Medicine'],
      'rating': 4.4,
      'coordinates': '8.5067, 76.9537',
      'contact': '+91 471 2341716',
      'timing': 'Mon-Fri: 9AM-5PM | Sat: 9AM-1PM',
    },
    {
      'name': 'Specialists Hospital',
      'location': 'Kozhikode',
      'address': 'Mini Bypass, Puthiyara, Kozhikode',
      'distance': 18.7,
      'schemes': ['PM-JAY', 'AWAZ'],
      'savings': {
        'PM-JAY': '₹5,00,000 annual coverage',
        'AWAZ': '₹15,000 + ₹2L accident cover',
      },
      'specialties': ['Emergency Medicine', 'Trauma Care', 'Critical Care'],
      'rating': 4.5,
      'coordinates': '11.2588, 75.7804',
      'contact': '+91 495 2720000',
      'timing': '24/7 All Services',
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

  Map<String, Map<String, String>> get translations => {
    'health_schemes': {
      'hindi': 'स्वास्थ्य योजनाएं',
      'tamil': 'சுகாதார திட்டங்கள்',
      'telugu': 'ఆరోగ్య పథకాలు',
      'bengali': 'স্বাস্থ্য প্রকল্প',
      'gujarati': 'આરોગ્ય યોજનાઓ',
      'marathi': 'आरोग्य योजना',
    },
    'empanelled_hospitals': {
      'hindi': 'सूचीबद्ध अस्पताल',
      'tamil': 'பட்டியலிடப்பட்ட மருத்துவமனைகள்',
      'telugu': 'జాబితా చేయబడిన ఆసుపత్రులు',
      'bengali': 'তালিকাভুক্ত হাসপাতাল',
      'gujarati': 'સૂચિબદ્ધ હોસ્પિટલો',
      'marathi': 'यादीबद्ध रुग्णालय',
    },
    'get_directions': {
      'hindi': 'दिशा-निर्देश पाएं',
      'tamil': 'திசைகளைப் பெறுங்கள்',
      'telugu': 'దిశలను పొందండి',
      'bengali': 'দিকনির্দেশ পান',
      'gujarati': 'દિશાઓ મેળવો',
      'marathi': 'दिशा मिळवा',
    },
    'check_eligibility': {
      'hindi': 'पात्रता जांचें',
      'tamil': 'தகுதியைச் சரிபார்க்கவும்',
      'telugu': 'అర్హతను తనిఖీ చేయండి',
      'bengali': 'যোগ্যতা পরীক্ষা করুন',
      'gujarati': 'પાત્રતા તપાસો',
      'marathi': 'पात्रता तपासा',
    },
    'savings_info': {
      'hindi': 'बचत की जानकारी',
      'tamil': 'சேமிப்பு தகவல்',
      'telugu': 'పొదుపు సమాచారం',
      'bengali': 'সঞ্চয়ের তথ্য',
      'gujarati': 'બચત માહિતી',
      'marathi': 'बचत माहिती',
    },
    'filter_by_scheme': {
      'hindi': 'योजना के अनुसार फिल्टर',
      'tamil': 'திட்டத்தின் அடிப்படையில் வடிகட்டு',
      'telugu': 'పథకం ద్వారా ఫిల్టర్',
      'bengali': 'প্রকল্প অনুযায়ী ফিল্টার',
      'gujarati': 'યોજના પ્રમાણે ફિલ્ટર',
      'marathi': 'योजनेनुसार फिल्टर',
    },
    'filter_by_distance': {
      'hindi': 'दूरी के अनुसार फिल्टर',
      'tamil': 'தூரத்தின் அடிப்படையில் வடிகட்டு',
      'telugu': 'దూరం ద్వారా ఫిల్టర్',
      'bengali': 'দূরত্ব অনুযায়ী ফিল্টার',
      'gujarati': 'અંતર પ્રમાણે ફિલ્ટર',
      'marathi': 'अंतरानुसार फिल्टर',
    },
    'specialties': {
      'hindi': 'विशेषताएं',
      'tamil': 'சிறப்புகள்',
      'telugu': 'ప్రత్యేకతలు',
      'bengali': 'বিশেষত্ব',
      'gujarati': 'વિશેષતાઓ',
      'marathi': 'वैशिष्ट्ये',
    },
    'distance_away': {
      'hindi': 'दूरी',
      'tamil': 'தூரம்',
      'telugu': 'దూరం',
      'bengali': 'দূরত্ব',
      'gujarati': 'અંતર',
      'marathi': 'अंतर',
    },
  };

  String getTranslation(String key) {
    return translations[key]?[widget.language] ?? key;
  }

  List<Map<String, dynamic>> get filteredHospitals {
    List<Map<String, dynamic>> filtered = hospitals;
    
    // Filter by scheme
    if (selectedSchemeFilter == 'PM-JAY') {
      filtered = filtered.where((hospital) => hospital['schemes'].contains('PM-JAY')).toList();
    } else if (selectedSchemeFilter == 'AWAZ') {
      filtered = filtered.where((hospital) => hospital['schemes'].contains('AWAZ')).toList();
    }
    
    // Filter by distance
    if (selectedDistanceFilter == 'nearby') {
      filtered = filtered.where((hospital) => hospital['distance'] <= 5).toList();
    } else if (selectedDistanceFilter == 'moderate') {
      filtered = filtered.where((hospital) => hospital['distance'] > 5 && hospital['distance'] <= 15).toList();
    } else if (selectedDistanceFilter == 'far') {
      filtered = filtered.where((hospital) => hospital['distance'] > 15).toList();
    }
    
    return filtered;
  }

  Future<void> _openGoogleMaps(BuildContext context, String destination, String coordinates) async {
    try {
      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final url = "https://www.google.com/maps/dir/?api=1&origin=${position.latitude},${position.longitude}&destination=$coordinates&travelmode=driving";
      
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch Google Maps';
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Could not open Google Maps: $e"),
          backgroundColor: const Color(0xFF6B73FF), // Updated to pastel purple
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showHospitalDetails(BuildContext context, Map<String, dynamic> hospital) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF8F9FA)], // Updated to soft pearl
          ),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFDDCDFF).withOpacity(0.5), // Soft lavender handle
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with rating
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            hospital['name'],
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF6B73FF), // Soft purple-blue
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)], // Mint-blue gradient
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star, color: Color(0xFF2D3748), size: 16),
                              const SizedBox(width: 4),
                              Text(
                                hospital['rating'].toString(),
                                style: const TextStyle(
                                  color: Color(0xFF2D3748),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Info cards
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF8F9FA), Color(0xFFBBF0F8)], // Soft pearl to arctic blue
                        ),
                        borderRadius: BorderRadius.circular(15),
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
                          _buildInfoRow(Icons.location_on_rounded, "Location", hospital['address']),
                          const Divider(height: 20, color: Color(0xFFDDCDFF)),
                          _buildInfoRow(Icons.access_time_rounded, "Timings", hospital['timing']),
                          const Divider(height: 20, color: Color(0xFFDDCDFF)),
                          _buildInfoRow(Icons.phone_rounded, "Contact", hospital['contact']),
                          const Divider(height: 20, color: Color(0xFFDDCDFF)),
                          _buildInfoRow(Icons.directions_car_rounded, getTranslation('distance_away'), "${hospital['distance']} km away"),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 25),
                    
                    // Schemes coverage
                    Text(
                      getTranslation('savings_info'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6B73FF), // Soft purple-blue
                      ),
                    ),
                    
                    const SizedBox(height: 15),
                    
                    ...hospital['schemes'].map<Widget>((scheme) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: scheme == 'PM-JAY' 
                            ? [const Color(0xFF9DF0B3), const Color(0xFFBBF0F8)] // Mint-blue for PM-JAY
                            : [const Color(0xFFF8BBD0), const Color(0xFFDDCDFF)], // Pink-lavender for AWAZ
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: (scheme == 'PM-JAY' ? const Color(0xFF9DF0B3) : const Color(0xFFF8BBD0)).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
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
                                  color: Colors.white.withOpacity(0.7),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  scheme == 'PM-JAY' ? Icons.health_and_safety_rounded : Icons.work_rounded,
                                  color: const Color(0xFF2D3748),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Text(
                                  scheme,
                                  style: const TextStyle(
                                    color: Color(0xFF2D3748),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 12),
                          
                          Text(
                            hospital['savings'][scheme],
                            style: const TextStyle(
                              color: Color(0xFF2D3748),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )).toList(),
                    
                    const SizedBox(height: 25),
                    
                    // Specialties
                    Text(
                      getTranslation('specialties'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6B73FF), // Soft purple-blue
                      ),
                    ),
                    
                    const SizedBox(height: 15),
                    
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: hospital['specialties'].map<Widget>((specialty) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFDDCDFF), Color(0xFFF8BBD0)], // Lavender-pink gradient
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          specialty,
                          style: const TextStyle(
                            color: Color(0xFF2D3748),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      )).toList(),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("✅ Checking eligibility for ${hospital['name']}..."),
                                  backgroundColor: const Color(0xFF6B73FF), // Soft purple
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.verified_user_rounded),
                            label: Text(getTranslation('check_eligibility')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6B73FF), // Soft purple
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 8,
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 15),
                        
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _openGoogleMaps(context, hospital['location'], hospital['coordinates']);
                            },
                            icon: const Icon(Icons.directions_rounded),
                            label: Text(getTranslation('get_directions')),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF6B73FF), // Soft purple
                              side: const BorderSide(color: Color(0xFF6B73FF), width: 2),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6B73FF), Color(0xFF8B93A6)], // Soft purple-gray
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF8B93A6), // Soft gray-blue
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF2D3748),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Soft pearl background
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
                          colors: [Color(0xFFDDCDFF), Color(0xFFF8BBD0)], // Lavender-pink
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
                        getTranslation('health_schemes'),
                        style: const TextStyle(
                          color: Color(0xFF6B73FF), // Soft purple-blue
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
                        colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)], // Mint-blue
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
                    child: Text(
                      "${filteredHospitals.length}",
                      style: const TextStyle(
                        color: Color(0xFF2D3748),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Scheme info cards
            Container(
              margin: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)], // Mint-blue for PM-JAY
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF9DF0B3).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.health_and_safety_rounded, color: Color(0xFF2D3748), size: 32),
                          const SizedBox(height: 8),
                          const Text(
                            "PM-JAY",
                            style: TextStyle(
                              color: Color(0xFF2D3748),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "₹5L Coverage",
                            style: TextStyle(
                              color: Color(0xFF4A5568),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 15),
                  
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFF8BBD0), Color(0xFFDDCDFF)], // Pink-lavender for AWAZ
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF8BBD0).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.work_rounded, color: Color(0xFF2D3748), size: 32),
                          const SizedBox(height: 8),
                          const Text(
                            "AWAZ",
                            style: TextStyle(
                              color: Color(0xFF2D3748),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Migrant Workers",
                            style: TextStyle(
                              color: Color(0xFF4A5568),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Filters
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFBBF0F8).withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getTranslation('filter_by_scheme'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6B73FF), // Soft purple-blue
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: selectedSchemeFilter,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFDDCDFF)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFF6B73FF), width: 2),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'all', child: Text('All Schemes')),
                                DropdownMenuItem(value: 'PM-JAY', child: Text('PM-JAY Only')),
                                DropdownMenuItem(value: 'AWAZ', child: Text('AWAZ Only')),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  selectedSchemeFilter = value!;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getTranslation('filter_by_distance'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6B73FF), // Soft purple-blue
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: selectedDistanceFilter,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFFDDCDFF)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: Color(0xFF6B73FF), width: 2),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                              items: const [
                                DropdownMenuItem(value: 'all', child: Text('All Distances')),
                                DropdownMenuItem(value: 'nearby', child: Text('≤ 5 km (Nearby)')),
                                DropdownMenuItem(value: 'moderate', child: Text('5-15 km (Moderate)')),
                                DropdownMenuItem(value: 'far', child: Text('> 15 km (Far)')),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  selectedDistanceFilter = value!;
                                });
                              },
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
            
            // Hospitals list
            Expanded(
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filteredHospitals.length,
                    itemBuilder: (context, index) {
                      final hospital = filteredHospitals[index];
                      final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                        CurvedAnimation(
                          parent: _animationController,
                          curve: Interval(
                            index * 0.1,
                            1.0,
                            curve: Curves.easeOutBack,
                          ),
                        ),
                      );
                      
                      return Transform.scale(
                        scale: animation.value,
                        child: Opacity(
                          opacity: animation.value,
                          child: GestureDetector(
                            onTap: () => _showHospitalDetails(context, hospital),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFBBF0F8).withOpacity(0.2),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Header row
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                hospital['name'],
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFF6B73FF), // Soft purple-blue
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                hospital['location'],
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Color(0xFF8B93A6), // Soft gray-blue
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                  colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)], // Mint-blue
                                                ),
                                                borderRadius: BorderRadius.circular(15),
                                              ),
                                              child: Text(
                                                "${hospital['distance']} km",
                                                style: const TextStyle(
                                                  color: Color(0xFF2D3748),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(Icons.star, color: Color(0xFFED8936), size: 16),
                                                const SizedBox(width: 2),
                                                Text(
                                                  hospital['rating'].toString(),
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF8B93A6), // Soft gray-blue
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    
                                    const SizedBox(height: 15),
                                    
                                    // Schemes badges
                                    Row(
                                      children: [
                                        ...hospital['schemes'].map<Widget>((scheme) => Container(
                                          margin: const EdgeInsets.only(right: 10),
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: scheme == 'PM-JAY' 
                                                ? [const Color(0xFF9DF0B3), const Color(0xFFBBF0F8)] // Mint-blue for PM-JAY
                                                : [const Color(0xFFF8BBD0), const Color(0xFFDDCDFF)], // Pink-lavender for AWAZ
                                            ),
                                            borderRadius: BorderRadius.circular(15),
                                          ),
                                          child: Text(
                                            scheme,
                                            style: const TextStyle(
                                              color: Color(0xFF2D3748),
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        )).toList(),
                                      ],
                                    ),
                                    
                                    const SizedBox(height: 15),
                                    
                                    // Savings info
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFF8F9FA), Color(0xFFDDCDFF)], // Pearl to lavender
                                        ),
                                        borderRadius: BorderRadius.circular(10),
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
                                          const Icon(Icons.savings_rounded, color: Color(0xFF6B73FF), size: 18),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              hospital['schemes'].length > 1 
                                                ? "Up to ₹5L coverage + Worker benefits"
                                                : hospital['savings'][hospital['schemes'][0]],
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF2D3748),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    
                                    const SizedBox(height: 15),
                                    
                                    // Action buttons
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text("✅ Checking eligibility for ${hospital['name']}..."),
                                                  backgroundColor: const Color(0xFF6B73FF), // Soft purple
                                                  behavior: SnackBarBehavior.floating,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                ),
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFF6B73FF), // Soft purple
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(vertical: 12),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              elevation: 4,
                                            ),
                                            child: Text(
                                              getTranslation('check_eligibility'),
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                            ),
                                          ),
                                        ),
                                        
                                        const SizedBox(width: 10),
                                        
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () => _openGoogleMaps(context, hospital['location'], hospital['coordinates']),
                                            icon: const Icon(Icons.directions_rounded, size: 16),
                                            label: Text(
                                              getTranslation('get_directions'),
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: const Color(0xFF6B73FF), // Soft purple
                                              side: const BorderSide(color: Color(0xFF6B73FF), width: 2),
                                              padding: const EdgeInsets.symmetric(vertical: 12),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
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
}
