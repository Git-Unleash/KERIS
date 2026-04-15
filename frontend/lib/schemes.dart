import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'healthDetails.dart'; // ✅ Added import for healthDetails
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
      'eligible': true, // ✅ Added eligibility status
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
      'eligible': true,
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
      'eligible': false, // ✅ Some hospitals not eligible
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
      'eligible': true,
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
      'eligible': true,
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
      'eligible': false,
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
                      
                      // ✅ FIXED: Flag mapping for only your 5 languages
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

  // ✅ ADDED: Show scheme benefits popup with localization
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
              child: Text('Close', style: const TextStyle(color: Color(0xFF6B73FF))),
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
                                  const Text(
                                    'Empanelled Hospitals',
                                    style: TextStyle(
                                      color: Color(0xFF8B93A6),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // ✅ Language selector button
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
                          // ✅ ADDED: Profile Icon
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

                    // ✅ SCHEME CARDS - LIGHT PASTEL COLORS + CLICKABLE
                    Container(
                      margin: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          // PM-JAY Card - Light Pastel Green
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _showSchemeBenefits('PM-JAY', localization), // ✅ Made clickable
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFA7F3D0), Color(0xFFBBF7D0)], // ✅ Light pastel green
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFA7F3D0).withOpacity(0.2), // ✅ Softer shadow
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
                                        color: Color(0xFF059669), // ✅ Darker green icon
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      "PM-JAY",
                                      style: TextStyle(
                                        color: Color(0xFF065F46), // ✅ Dark green text
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "₹5L Coverage\nCashless Treatment",
                                      style: TextStyle(
                                        color: Color(0xFF047857), // ✅ Medium green text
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
                          // AWAZ Card - Light Pastel Pink
                          Expanded(
                            child: GestureDetector(
                              onTap: () => _showSchemeBenefits('AWAZ', localization), // ✅ Made clickable
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFCE7F6), Color(0xFFFDF4FF)], // ✅ Light pastel pink
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFCE7F6).withOpacity(0.2), // ✅ Softer shadow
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
                                        color: Color(0xFFBE185D), // ✅ Darker pink icon
                                        size: 28,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      "AWAZ",
                                      style: TextStyle(
                                        color: Color(0xFF9F1239), // ✅ Dark pink text
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "Migrant Workers\nAccident Cover",
                                      style: TextStyle(
                                        color: Color(0xFFBE185D), // ✅ Medium pink text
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
                              itemLabels: ['All', 'Nearby', 'Moderate', 'Far'],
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
                  color: const Color(0xFFBBF0F8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${hospital['distance']}km away",
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF6B73FF),
                    fontWeight: FontWeight.w600,
                  ),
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
          // ✅ EQUAL WIDTH BUTTONS - Call, Directions, Eligibility Status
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
                  onPressed: () => _launchUrl("https://maps.google.com/?q=${hospital['coordinates']}"),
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
              // ✅ ELIGIBILITY STATUS - NON-CLICKABLE
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: hospital['eligible'] ? const Color(0xFFA7F3D0) : const Color(0xFFFCE7F6), // ✅ Light green/pink based on eligibility
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        hospital['eligible'] ? Icons.check_circle : Icons.cancel,
                        size: 14,
                        color: hospital['eligible'] ? const Color(0xFF059669) : const Color(0xFFBE185D), // ✅ Dark green/pink
                      ),
                      const SizedBox(width: 4),
                      Text(
                        hospital['eligible'] ? "Eligible" : "Not Eligible",
                        style: TextStyle(
                          fontSize: 11,
                          color: hospital['eligible'] ? const Color(0xFF059669) : const Color(0xFFBE185D), // ✅ Dark green/pink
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

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location services are disabled. Please enable location services.'),
            backgroundColor: Color(0xFF6B73FF),
          ),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permissions are denied'),
              backgroundColor: Color(0xFF6B73FF),
            ),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location permissions are permanently denied, we cannot request permissions.'),
            backgroundColor: Color(0xFF6B73FF),
          ),
        );
        return;
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Current location: ${position.latitude}, ${position.longitude}'),
          backgroundColor: const Color(0xFF6B73FF),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error getting location: $e'),
          backgroundColor: const Color(0xFF6B73FF),
        ),
      );
    }
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      throw Exception('Could not launch $url');
    }
  }
}
