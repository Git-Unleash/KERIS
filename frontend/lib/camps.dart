import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'healthDetails.dart';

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
      'tamil': 'அருகிலুள்ள சுகாதார முகाম்கள்',
      'telugu': 'సమీప ఆరోగ్య శిবిরాలు',
      'bengali': 'কাছাকাছি স্বাস্থ্য শিবির',
      'gujarati': 'નજીકના આરોગ્ય શિબિરો',
      'marathi': 'जवळचे आरोग्य शिबिर',
    },
    'book_now': { // ✅ Changed from register_now to book_now
      'hindi': 'अभी बुक करें',
      'tamil': 'இப்போது புக் செய்யுங்கள்',
      'telugu': 'ఇప్పుడు బుక్ చేయండి',
      'bengali': 'এখনই বুক করুন',
      'gujarati': 'હવે બુક કરો',
      'marathi': 'आता बुक करा',
    },
    'get_directions': {
      'hindi': 'दिशा-निर्देश पाएं',
      'tamil': 'திசைகளைப் பெறुங்கள்',
      'telugu': 'దిశలను పొందండి',
      'bengali': 'দিকনির্দেশ পান',
      'gujarati': 'દિશાઓ મેળવો',
      'marathi': 'दिशा मिळवा',
    },
    'benefits': {
      'hindi': 'लाभ',
      'tamil': 'நன்मैகள்',
      'telugu': 'ప్రయోజనాలు',
      'bengali': 'উপকারিতা',
      'gujarati': 'ફાયદા',
      'marathi': 'फायदे',
    },
    'seats_available': {
      'hindi': 'उपलब्ध सीटें',
      'tamil': 'இருক്கैகள் கিடைक्किन्றन',
      'telugu': 'సీట్లు అందుబాటులో ఉన్నాయి',
      'bengali': 'আসন উপলব্ধ',
      'gujarati': 'બેઠકો ઉપલબ્ધ',
      'marathi': 'जागा उपलब्ध',
    },
    'filter_seats': {
      'hindi': 'सीट के अनुसार फिल्टर',
      'tamil': 'இருક্কैকள் वडिকट्टু',
      'telugu': 'సీట్ల ఫిల్టర్',
      'bengali': 'আসন ফিল্টার',
      'gujarati': 'બેઠક ફિલ્ટર',
      'marathi': 'जागा फिल्टर',
    },
    'filter_distance': {
      'hindi': 'दूरी के अनुसार फिल्टर',
      'tamil': 'தूர वডिকট्टु',
      'telugu': 'దూర ఫిల్టర్',
      'bengali': 'দূরত্ব ফিল্টার',
      'gujarati': 'અંતર ફિલ્ટર',
      'marathi': 'अंतर फिल्टर',
    },
    // ✅ ADDED: New booking translations
    'select_date': {
      'hindi': 'तारीख चुनें',
      'tamil': 'தারিख् चुनें',
      'telugu': 'తేదీ ఎంచుకోండి',
      'bengali': 'তারিখ বেছে নিন',
      'gujarati': 'તારીખ પસંદ કરો',
      'marathi': 'तारीख निवडा',
    },
    'booking_confirmation': {
      'hindi': 'बुकिंग की पुष्टि',
      'tamil': 'बुकिंग् पुष्टि',
      'telugu': 'బుకింగ్ నిర్ధారణ',
      'bengali': 'বুকিং নিশ্চিতকরণ',
      'gujarati': 'બુકિંગ પુષ્ટિ',
      'marathi': 'बुकिंग पुष्टी',
    },
    'camp_details': {
      'hindi': 'शिविर विवरण',
      'tamil': 'முকाম् विवरण',
      'telugu': 'క్యాంప్ వివరాలు',
      'bengali': 'ক্যাম্প বিবরণ',
      'gujarati': 'કેમ્પ વિગતો',
      'marathi': 'कँप तपशील',
    },
    'confirm_booking': {
      'hindi': 'बुकिंग की पुष्टि करें',
      'tamil': 'बुकिंग् पुष्टि करें',
      'telugu': 'బుకింగ్ను నిర్ధారించండి',
      'bengali': 'বুকিং নিশ্চিত করুন',
      'gujarati': 'બુકિંગની પુષ્ટિ કરો',
      'marathi': 'बुकिंग निश्चित करा',
    },
    'booking_successful': {
      'hindi': 'बुकिंग सफल',
      'tamil': 'बुकिंग् सफल',
      'telugu': 'బుకింగ్ విజయవంతం',
      'bengali': 'বুকিং সফল',
      'gujarati': 'બુકિંગ સફળ',
      'marathi': 'बुकिंग यशस्वी',
    },
    'already_booked': {
      'hindi': 'पहले से बुक किया गया',
      'tamil': 'मुन्बे बुक् किया गया',
      'telugu': 'ఇప్పటికే బుక్ చేయబడింది',
      'bengali': 'ইতিমধ্যে বুক করা হয়েছে',
      'gujarati': 'પહેલેથી બુક કરેલ',
      'marathi': 'आधीच बुक केलेले',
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

  // ✅ ADDED: Check if camp is already booked for a specific date
  bool isCampBookedForDate(String campName, String date) {
    return bookedCamps.any((booking) => 
      booking['camp']['name'] == campName && booking['selectedDate'] == date
    );
  }

  // ✅ ADDED: Check if any camp is booked for a specific date
  bool isDateBlocked(String date) {
    return bookedCamps.any((booking) => booking['selectedDate'] == date);
  }

  // ✅ ADDED: Show date selection dialog
  void _showDateSelection(BuildContext context, Map<String, dynamic> camp) {
    List<String> availableDates = campAvailableDates[camp['name']] ?? [];
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            getTranslation('select_date'),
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
                bool isAlreadyBooked = isCampBookedForDate(camp['name'], date);
                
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
                      isAlreadyBooked ? getTranslation('already_booked') : 
                      isBlocked ? "Other camp booked this day" : "Available",
                      style: TextStyle(
                        fontSize: 12,
                        color: isBlocked || isAlreadyBooked ? const Color(0xFF8B93A6) : const Color(0xFF4A5568),
                      ),
                    ),
                    onTap: (isBlocked || isAlreadyBooked) ? null : () {
                      Navigator.of(context).pop();
                      _showBookingConfirmation(context, camp, date);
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
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF6B73FF))),
            ),
          ],
        );
      },
    );
  }

  // ✅ ADDED: Show booking confirmation dialog
  void _showBookingConfirmation(BuildContext context, Map<String, dynamic> camp, String selectedDate) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            getTranslation('booking_confirmation'),
            style: const TextStyle(color: Color(0xFF2D3748), fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                getTranslation('camp_details'),
                style: const TextStyle(color: Color(0xFF6B73FF), fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              _buildConfirmationDetail("Camp Name", camp['name']),
              _buildConfirmationDetail("Location", camp['location']),
              _buildConfirmationDetail("Date", selectedDate),
              _buildConfirmationDetail("Time", camp['time']),
              _buildConfirmationDetail("Organizer", camp['organizer']),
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
                      getTranslation('benefits'),
                      style: const TextStyle(color: Color(0xFF6B73FF), fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    ...camp['benefits'].map<Widget>((benefit) => 
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            const Icon(Icons.check, color: Color(0xFF6B73FF), size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                benefit,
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
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF8B93A6))),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _confirmBooking(context, camp, selectedDate);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B73FF),
                foregroundColor: Colors.white,
              ),
              child: Text(getTranslation('confirm_booking')),
            ),
          ],
        );
      },
    );
  }

  Widget _buildConfirmationDetail(String label, String value) {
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
  void _confirmBooking(BuildContext context, Map<String, dynamic> camp, String selectedDate) {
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
          "${getTranslation('booking_successful')}!\n${camp['name']} - $selectedDate",
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF6B73FF),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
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
          backgroundColor: const Color(0xFF6B73FF),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                            getTranslation('nearby_camps'),
                            style: const TextStyle(
                              color: Color(0xFF2D3748), // ✅ Dark text
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      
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
                          title: getTranslation('filter_seats'),
                          currentValue: selectedSeatsFilter,
                          items: ['all', '20+', '30+', '40+', '50+'],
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
                          title: getTranslation('filter_distance'),
                          currentValue: selectedDistanceFilter,
                          items: ['all', 'nearby', 'moderate', 'far'],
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
                            child: _buildCampCard(camp),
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
  }

  Widget _buildFilterDropdown({
    required String title,
    required String currentValue,
    required List<String> items,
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
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item.toUpperCase(),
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

  Widget _buildCampCard(Map<String, dynamic> camp) {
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
                      camp['name'],
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748), // ✅ Dark text
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      camp['location'],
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
                  "${camp['distance']}km away",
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
                camp['date'],
                style: const TextStyle(fontSize: 11, color: Color(0xFF4A5568)), // ✅ Light text
              ),
              const SizedBox(width: 16),
              Icon(Icons.access_time, color: const Color(0xFF6B73FF), size: 14),
              const SizedBox(width: 4),
              Text(
                camp['time'],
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
                "${camp['seats']} ${getTranslation('seats_available')}",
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
            "📍 ${camp['address']}",
            style: const TextStyle(fontSize: 10, color: Color(0xFF8B93A6)), // ✅ Medium text
          ),
          
          const SizedBox(height: 12),
          
          // Action Buttons
          Row(
            children: [
              // ✅ UPDATED: Book Now Button (was Register Now)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showDateSelection(context, camp),
                  icon: const Icon(Icons.book_online, size: 14),
                  label: Text(getTranslation('book_now'), style: const TextStyle(fontSize: 11)),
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
                  onPressed: () => _openGoogleMaps(context, camp['location'], camp['coordinates']),
                  icon: const Icon(Icons.directions, size: 14),
                  label: Text(getTranslation('get_directions'), style: const TextStyle(fontSize: 11)),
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
