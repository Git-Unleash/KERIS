import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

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
  
  final List<Map<String, dynamic>> camps = [
    {
      'name': 'Bandhu Mobile Clinic',
      'location': 'Perumbavoor Bengali Market',
      'address': 'Market Road, Perumbavoor, Ernakulam District',
      'time': '9:00 AM - 3:00 PM',
      'date': 'September 18, 2025',
      'seats': 34,
      'distance': 2.5,
      'rating': 4.8,
      'benefits': [
        'Free Complete Health Checkup',
        'Blood Pressure & Sugar Monitoring',
        'Diabetes Screening & Consultation',
        'Free Medicine Distribution',
        'Eye & Dental Examination',
        'BMI & Weight Assessment',
      ],
      'coordinates': '10.1102, 76.4729',
      'organizer': 'Kerala Health Department',
      'contact': '+91 9876543210',
    },
    {
      'name': 'Kerala Community Health Drive',
      'location': 'Kochi Medical College',
      'address': 'Kalamassery, Kochi, Ernakulam District',
      'time': '8:00 AM - 5:00 PM',
      'date': 'September 19, 2025',
      'seats': 50,
      'distance': 5.2,
      'rating': 4.9,
      'benefits': [
        'Comprehensive Health Screening',
        'Cardiology Consultation',
        'Cancer Detection & Screening',
        'Mental Health Counseling',
        'Child Immunization Program',
        'Women Health Checkup',
      ],
      'coordinates': '9.9312, 76.2673',
      'organizer': 'Kochi Medical College',
      'contact': '+91 9876543211',
    },
    {
      'name': 'Rural Health & Wellness Camp',
      'location': 'Thiruvananthapuram District Hospital',
      'address': 'Medical College Campus, Thiruvananthapuram',
      'time': '10:00 AM - 4:00 PM',
      'date': 'September 20, 2025',
      'seats': 25,
      'distance': 12.8,
      'rating': 4.7,
      'benefits': [
        'Heart & Lung Screening',
        'Orthopaedic Consultation',
        'Nutrition & Diet Guidance',
        'Physiotherapy Session',
        'Senior Citizen Special Care',
        'Health Education Workshop',
      ],
      'coordinates': '8.5241, 76.9366',
      'organizer': 'District Health Authority',
      'contact': '+91 9876543212',
    },
    {
      'name': 'Mobile Health Initiative',
      'location': 'Palakkad Community Center',
      'address': 'Town Hall Road, Palakkad',
      'time': '7:00 AM - 2:00 PM',
      'date': 'September 21, 2025',
      'seats': 40,
      'distance': 8.3,
      'rating': 4.6,
      'benefits': [
        'Prenatal Care & Counseling',
        'Child Development Assessment',
        'Vaccination & Immunization',
        'Elder Care Services',
        'Health Insurance Enrollment',
        'Telemedicine Consultation',
      ],
      'coordinates': '10.7867, 76.6548',
      'organizer': 'Palakkad Health Society',
      'contact': '+91 9876543213',
    },
    {
      'name': 'Digital Health Awareness Camp',
      'location': 'Kozhikode Medical Hub',
      'address': 'Beach Road, Kozhikode',
      'time': '9:00 AM - 6:00 PM',
      'date': 'September 22, 2025',
      'seats': 60,
      'distance': 15.7,
      'rating': 4.9,
      'benefits': [
        'Digital Health Record Setup',
        'Telemedicine Training',
        'Health App Demonstration',
        'Online Doctor Consultation',
        'Health Monitoring Devices',
        'AI-Powered Health Assessment',
      ],
      'coordinates': '11.2588, 75.7804',
      'organizer': 'Kozhikode Tech Health',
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

  Map<String, Map<String, String>> get translations => {
    'nearby_camps': {
      'hindi': 'निकटतम स्वास्थ्य शिविर',
      'tamil': 'அருகிலுள்ள சுகாதார முகாம்கள்',
      'telugu': 'సమీప ఆరోగ్య శిబిరాలు',
      'bengali': 'কাছাকাছি স্বাস্থ্য শিবির',
      'gujarati': 'નજીકના આરોગ્ય શિબિરો',
      'marathi': 'जवळचे आरोग्य शिबिर',
    },
    'register_now': {
      'hindi': 'अभी पंजीकरण करें',
      'tamil': 'இப்போது பதிவு செய்யுங்கள்',
      'telugu': 'ఇప్పుడే నమోదు చేయండి',
      'bengali': 'এখনই নিবন্ধন করুন',
      'gujarati': 'હવે નોંધણી કરો',
      'marathi': 'आता नोंदणी करा',
    },
    'get_directions': {
      'hindi': 'दिशा-निर्देश पाएं',
      'tamil': 'திசைகளைப் பெறுங்कள்',
      'telugu': 'దిశలను పొందండి',
      'bengali': 'দিকনির্দেশ পান',
      'gujarati': 'દિશાઓ મેળવો',
      'marathi': 'दिशा मिळवा',
    },
    'benefits': {
      'hindi': 'लाभ',
      'tamil': 'நன்மைகள்',
      'telugu': 'ప్రయోజనాలు',
      'bengali': 'উপকারিতা',
      'gujarati': 'ફાયદા',
      'marathi': 'फायदे',
    },
    'seats_available': {
      'hindi': 'उपलब्ध सीटें',
      'tamil': 'இருக்கைகள் கிடைக்கின்றன',
      'telugu': 'సీట్లు అందుబాటులో ఉన్నాయి',
      'bengali': 'আসন উপলব্ধ',
      'gujarati': 'બેઠકો ઉપલબ્ધ',
      'marathi': 'जागा उपलब्ध',
    },
    'filter_seats': {
      'hindi': 'सीट के अनुसार फिल्टर',
      'tamil': 'இருக்கைகள் வடிகட்டு',
      'telugu': 'సీట్ల ఫిల్టర్',
      'bengali': 'আসন ফিল্টার',
      'gujarati': 'બેઠક ફિલ્ટર',
      'marathi': 'जागा फिल्टर',
    },
    'filter_distance': {
      'hindi': 'दूरी के अनुसार फिल्टर',
      'tamil': 'தூர வடிकட्டு',
      'telugu': 'దూర ఫిల్టర్',
      'bengali': 'দূরত্ব ফিল্টার',
      'gujarati': 'અંતર ફિલ્ટર',
      'marathi': 'अंतर फिल्टर',
    },
  };

  String getTranslation(String key) {
    return translations[key]?[widget.language] ?? key;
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

  void _showCampDetails(BuildContext context, Map<String, dynamic> camp) {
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
                            camp['name'],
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
                                camp['rating'].toString(),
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
                          _buildInfoRow(Icons.location_on_rounded, "Location", camp['address']),
                          const Divider(height: 20, color: Color(0xFFDDCDFF)),
                          _buildInfoRow(Icons.access_time_rounded, "Time", "${camp['time']} | ${camp['date']}"),
                          const Divider(height: 20, color: Color(0xFFDDCDFF)),
                          _buildInfoRow(Icons.business_rounded, "Organizer", camp['organizer']),
                          const Divider(height: 20, color: Color(0xFFDDCDFF)),
                          _buildInfoRow(Icons.phone_rounded, "Contact", camp['contact']),
                          const Divider(height: 20, color: Color(0xFFDDCDFF)),
                          _buildInfoRow(Icons.directions_car_rounded, "Distance", "${camp['distance']} km away"),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 25),
                    
                    // Seats availability
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)], // Mint-blue gradient
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF9DF0B3).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event_seat_rounded, color: Color(0xFF2D3748), size: 24),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  getTranslation('seats_available'),
                                  style: const TextStyle(
                                    color: Color(0xFF4A5568),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  "${camp['seats']} Seats",
                                  style: const TextStyle(
                                    color: Color(0xFF2D3748),
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              "Available",
                              style: TextStyle(
                                color: Color(0xFF2D3748),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 25),
                    
                    // Benefits section
                    Text(
                      getTranslation('benefits'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6B73FF), // Soft purple-blue
                      ),
                    ),
                    
                    const SizedBox(height: 15),
                    
                    ...camp['benefits'].map<Widget>((benefit) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFDDCDFF).withOpacity(0.3),
                            blurRadius: 8,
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
                                colors: [Color(0xFF6B73FF), Color(0xFF8B93A6)], // Soft purple-gray
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(
                              benefit,
                              style: const TextStyle(
                                fontSize: 15,
                                color: Color(0xFF2D3748),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )).toList(),
                    
                    const SizedBox(height: 30),
                    
                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("✅ Successfully registered for ${camp['name']}!"),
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
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 8,
                            ),
                            child: Text(
                              getTranslation('register_now'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 15),
                        
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _openGoogleMaps(context, camp['location'], camp['coordinates']);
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
                        getTranslation('nearby_camps'),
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
                      "${filteredCamps.length}",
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
            
            // Filters
            Container(
              margin: const EdgeInsets.all(20),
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
                              getTranslation('filter_seats'),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6B73FF), // Soft purple-blue
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: selectedSeatsFilter,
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
                                DropdownMenuItem(value: 'all', child: Text('All Seats')),
                                DropdownMenuItem(value: '20+', child: Text('20+ Seats')),
                                DropdownMenuItem(value: '30+', child: Text('30+ Seats')),
                                DropdownMenuItem(value: '40+', child: Text('40+ Seats')),
                                DropdownMenuItem(value: '50+', child: Text('50+ Seats')),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  selectedSeatsFilter = value!;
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
                              getTranslation('filter_distance'),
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
            
            // Camps list
            Expanded(
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filteredCamps.length,
                    itemBuilder: (context, index) {
                      final camp = filteredCamps[index];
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
                            onTap: () => _showCampDetails(context, camp),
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
                                                camp['name'],
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFF6B73FF), // Soft purple-blue
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                camp['location'],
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
                                                "${camp['distance']} km",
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
                                                  camp['rating'].toString(),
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
                                    
                                    // Info chips
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                colors: [Color(0xFFF8F9FA), Color(0xFFDDCDFF)], // Pearl to lavender
                                              ),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(Icons.access_time_rounded, color: Color(0xFF6B73FF), size: 16),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    camp['time'],
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                      color: Color(0xFF2D3748),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        
                                        const SizedBox(width: 10),
                                        
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [Color(0xFF9DF0B3), Color(0xFFBBF0F8)], // Mint-blue
                                            ),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.event_seat_rounded, color: Color(0xFF2D3748), size: 16),
                                              const SizedBox(width: 6),
                                              Text(
                                                "${camp['seats']}",
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF2D3748),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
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
                                                  content: Text("✅ Successfully registered for ${camp['name']}!"),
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
                                              getTranslation('register_now'),
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                            ),
                                          ),
                                        ),
                                        
                                        const SizedBox(width: 10),
                                        
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            onPressed: () => _openGoogleMaps(context, camp['location'], camp['coordinates']),
                                            icon: const Icon(Icons.directions_rounded, size: 18),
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
