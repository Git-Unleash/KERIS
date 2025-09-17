import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ambassadorDash.dart'; // ✅ Import dashboard
import 'healthDetails.dart';

class AmbassadorPage extends StatefulWidget {
  final String language;
  const AmbassadorPage({super.key, required this.language});
  @override
  State<AmbassadorPage> createState() => _AmbassadorPageState();
}

class _AmbassadorPageState extends State<AmbassadorPage> with TickerProviderStateMixin {
  bool _hasApplied = false;
  bool _isLoading = false;
  bool _isApproved = false; // ✅ New: Ambassador approval status
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animationController.forward();
    _checkApplicationStatus();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkApplicationStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _hasApplied = prefs.getBool('ambassador_applied') ?? false;
      _isApproved = prefs.getBool('ambassador_approved') ?? false; // ✅ Check approval status
    });
  }

  Future<void> _setApplicationStatus(bool applied) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ambassador_applied', applied);
    // ✅ Simulate approval after 5 seconds (for demo)
    if (applied) {
      Future.delayed(const Duration(seconds: 5), () async {
        await prefs.setBool('ambassador_approved', true);
        if (mounted) {
          setState(() => _isApproved = true);
          _showApprovalNotification();
        }
      });
    }
    setState(() => _hasApplied = applied);
  }

  // ✅ Show approval notification
  void _showApprovalNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('🎉 Congratulations! You are now approved as a Health Ambassador!'),
        backgroundColor: const Color(0xFF6B73FF),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'View Dashboard',
          textColor: Colors.white,
          onPressed: () => _navigateToDashboard(),
        ),
      ),
    );
  }

  // ✅ Navigate to Ambassador Dashboard
  void _navigateToDashboard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AmbassadorDashboard(language: widget.language),
      ),
    );
  }

  Map<String, Map<String, String>> get translations => {
    'title': {
      'hindi': 'स्वास्थ्य राजदूत',
      'tamil': 'சுகாதார தூதர्कள்',
      'telugu': 'ఆరోగ్య రాయబారులు',
      'bengali': 'স্বাস্থ্য দূত',
      'gujarati': 'આરોગ્ય રાજદૂત',
      'marathi': 'आरोग्य राजदूत',
    },
    'subtitle': {
      'hindi': 'समुदाय के स्वास्थ्य के लिए सेवा',
      'tamil': 'சமூก நலনুக्कान სेवা',
      'telugu': 'సమాజ ఆరోగ్యం కోసం సేవ',
      'bengali': 'সমাজের স্বাস্থ্যের জন্য সেবা',
      'gujarati': 'સમુદાયના આરોগ્ય માટે સેવા',
      'marathi': 'समुदायाच्या आरोग्यासाठी सेवा',
    },
    'what_is': {
      'hindi': 'स्वास्थ्य राजदूत क्या है?',
      'tamil': 'சुகাதार தूतர் என्றாল् என्न?',
      'telugu': 'ఆరోగ్య రాయబారి అంటే ఏమిటి?',
      'bengali': 'স্বাস্থ্য দূত কী?',
      'gujarati': 'આરોগ્ય રાજદૂત શું છે?',
      'marathi': 'आरोग्य राजदूत काय आहे?',
    },
    'description': {
      'hindi': 'स्वास्थ्य राजदूत प्रवासी मजदूरों के लिए स्वास्थ्य सेवाओं को बेहतर बनाने में मदद करने वाले सामुदायिक नेता हैं। अपनी सेवाओं के लिए पुरस्कार भी मिलता है।',
      'tamil': 'সুকাতার தূতর্கள் इडম্পেयर्न्त তোজিलালিকளुक্কু சুকাতার सেवैकळै मেम्पडुত্ত উতবुम् சমূহ তলैवর্कল्. উন्गল् सেবैকळুক्काক পुरস्कারম् কুডা கিডैক্কুম্.',
      'telugu': 'ఆరোగ్య రాయబారులు వలస కార్మికులకు ఆరోগ్య సేవలను మెరుగుపరచడంలో సహాయం చేసే సమాజ నాయకులు. మీ సేవలకు బహుమతులు కూడా లభిస్తాయి.',
      'bengali': 'স্বাস্থ্য দূতরা অভিবাসী শ্রমিকদের জন্য স্বাস্থ্যসেবা উন্নত করতে সহায়তাকারী সমাজের নেতা। আপনার সেবার জন্য পুরস্কারও পাবেন।',
      'gujarati': 'આરોગ્ય રાજદૂતો સ્થળાંતરિત કામદારોની આરોગ્ય સેવાઓ સુધારવામાં મદદ કરતા સામુદાયિક નેતાઓ છે. તમારી સેવાઓ માટે પુરસ્કારો પણ મળે છે.',
      'marathi': 'आरोग्य राजदूत हे स्थलांतरित कामगारांच्या आरोग्य सेवा सुधारण्यास मदत करणारे समुदायिक नेते आहेत. तुमच्या सेवांसाठी बक्षिसे देखील मिळतात.',
    },
    'earning_opportunities': {
      'hindi': 'कमाई के अवसर',
      'tamil': 'সামবাদিক্কুম् অবসরम्',
      'telugu': 'సంపాదన అవకాశాలు',
      'bengali': 'আয়ের সুযোগ',
      'gujarati': 'કમાણીની તકો',
      'marathi': 'कमाईच्या संधी',
    },
    'earning1': {
      'hindi': '💰 रेफरल कोड - ₹50 प्रति व्यक्ति',
      'tamil': '💰 रेফরल् কোড - ₹50 প্রতি ব্যক্তি',
      'telugu': '💰 రెఫరల్ కోడ్ - ₹50 వ్యక్తికి',
      'bengali': '💰 রেফারেল কোড - ₹50 প্রতি ব্যক্তি',
      'gujarati': '💰 રેફરલ કોડ - ₹50 પ્રતિ વ્યક્તિ',
      'marathi': '💰 रेफरल कोड - ₹50 प्रति व्यक्ती',
    },
    'earning2': {
      'hindi': '🏥 स्वास्थ्य शिविर सहायता - ₹200-500',
      'tamil': '🏥 সুকাতার মুকাম् সাহায্য - ₹200-500',
      'telugu': '🏥 ఆరోగ్య శిబిర సహాయం - ₹200-500',
      'bengali': '🏥 স্বাস্থ্য শিবির সহায়তা - ₹200-500',
      'gujarati': '🏥 આરોগ્য શિબિર સહાય - ₹200-500',
      'marathi': '🏥 आरोग्य शिबिर मदत - ₹200-500',
    },
    'earning3': {
      'hindi': '📋 समुदायिक सर्वेक्षण - ₹300-800',
      'tamil': '📋 সমুদায়িক সর্বেক্ষণ - ₹300-800',
      'telugu': '📋 కమ్యూనిటీ సర్వే - ₹300-800',
      'bengali': '📋 কমিউনিটি সার্ভে - ₹300-800',
      'gujarati': '📋 કોમ્યુનિટી સર્વે - ₹300-800',
      'marathi': '📋 समुदायिक सर्वेक्षण - ₹300-800',
    },
    'earning4': {
      'hindi': '🚨 आपातकालीन रिपोर्टिंग - ₹100-300',
      'tamil': '🚨 আপাতকালীন রিপোর্টিং - ₹100-300',
      'telugu': '🚨 అత్యవసర రిపోర్టింగ్ - ₹100-300',
      'bengali': '🚨 জরুরি রিপোর্টিং - ₹100-300',
      'gujarati': '🚨 કટોકટી રિપોર્ટિંગ - ₹100-300',
      'marathi': '🚨 आपत्कालीन अहवाल - ₹100-300',
    },
    'apply_button': {
      'hindi': 'राजदूत बनने के लिए आवेदन करें',
      'tamil': 'தূতराक পতিবু সেয়யুম्கল्',
      'telugu': 'రాయబారిగా దరఖాస్తు చేయండి',
      'bengali': 'দূত হওয়ার জন্য আবেদন করুন',
      'gujarati': 'રાજદૂત બનવા માટે અરજી કરો',
      'marathi': 'राजदूत बनण्यासाठी अर्ज करा',
    },
    'pending_approval': {
      'hindi': 'अनुमोदन की प्रतीक्षा में...',
      'tamil': 'অनুমোদনের প্রতীক্ষায়...',
      'telugu': 'ఆమోదం కోసం వేచి ఉంది...',
      'bengali': 'অনুমোদনের জন্য অপেক্ষা করছে...',
      'gujarati': 'મંજૂરીની રાહ જોઈ રહ્યા છે...',
      'marathi': 'मंजुरीची प्रतीक्षा करीत आहे...',
    },
    'approved_ambassador': {
      'hindi': 'अनुमोদित राजदूत',
      'tamil': 'অনুমোদিত দূত',
      'telugu': 'ఆమోదించబడిన రాయబారి',
      'bengali': 'অনুমোদিত দূত',
      'gujarati': 'મંજૂર રાજદૂત',
      'marathi': 'मंजूर राजदूत',
    },
    'view_dashboard': {
      'hindi': 'डैशबोर्ड देखें',
      'tamil': 'ডাশবোর্ড দেখুন',
      'telugu': 'డాష్‌బోర్డ్ చూడండి',
      'bengali': 'ড্যাশবোর্ড দেখুন',
      'gujarati': 'ડેશબોર્ડ જુઓ',
      'marathi': 'डॅशबोर्ड पहा',
    },
    // ... (keeping all existing translations)
    'eligibility_title': {
      'hindi': 'पात्रता मापदंड',
      'tamil': 'তকুতি অলবুকোল্কল্',
      'telugu': 'అర్హత ప్రమాణాలు',
      'bengali': 'যোগ্যতার শর্ত',
      'gujarati': 'લાયકાતના માપદંડ',
      'marathi': 'पात्रतेचे निकष',
    },
    'apply_now': {
      'hindi': 'अभी आवेदन करें',
      'tamil': 'இப्पোতে বিন্নপ্পিক্কবুম্',
      'telugu': 'ఇప్పుడే దరఖాస్తు చేయండি',
      'bengali': 'এখনই আবেদন করুন',
      'gujarati': 'હવે અરજી કરો',
      'marathi': 'आता अर्ज करा',
    },
    'cancel': {
      'hindi': 'रद्द करें',
      'tamil': 'রদ্দ',
      'telugu': 'రద్దు చేయండి',
      'bengali': 'বাতিল',
      'gujarati': 'રદ કરો',
      'marathi': 'रद्द करा',
    },
    'success_message': {
      'hindi': 'आपका आवेदन सफलतापूर्वक भेज दिया गया है! 24-48 घंटों में अनुमोदन की जांच करें।',
      'tamil': 'উম্গল् বিন্নপ্পম् বেত্রিকরমাক অনুপ্পপ্পট্টুতু! 24-48 মণিক্কুরিল् অनুমোদনম् পরিশোধিক্কবুম্.',
      'telugu': 'మీ దరఖాస్తు విజయవంతంగా పంపబడింది! 24-48 గంటల్లో ఆమోదం తనిఖీ చేయండి.',
      'bengali': 'আপনার আবেদন সফলভাবে পাঠানো হয়েছে! 24-48 ঘন্টার মধ্যে অনুমোদন পরীক্ষা করুন।',
      'gujarati': 'તમારી અરજી સફળતાપૂર્વક મોકલી દીધી! 24-48 કલાકમાં મંજૂરી તપાસો.',
      'marathi': 'तुमचा अर्ज यशस्वीपणे पाठवला गेला! 24-48 तासांत मंजुरी तपासा.',
    },
  };

  String getTranslation(String key) {
    return translations[key]?[widget.language] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // ✅ Healthcare background
      body: Stack(
        children: [
          // Hospital Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/Rajagiri_Hospital_Kerala.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Gradient Overlay
          Container(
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
          ),
          
          // Content
          SafeArea(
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
                            getTranslation('title'),
                            style: const TextStyle(
                              color: Color(0xFF2D3748), // ✅ Dark text
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      
                      // ✅ Profile Icon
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
                
                // Main Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Hero Section
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFBBF0F8).withOpacity(0.3), // ✅ Light Blue shadow
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFBBF0F8), // ✅ Light Blue
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: const Icon(
                                  Icons.people_outline,
                                  color: Color(0xFF6B73FF), // ✅ Primary Blue
                                  size: 32,
                                ),
                              ),
                              
                              const SizedBox(height: 16),
                              
                              Text(
                                getTranslation('what_is'),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D3748), // ✅ Dark text
                                ),
                                textAlign: TextAlign.center,
                              ),
                              
                              const SizedBox(height: 12),
                              
                              Text(
                                getTranslation('description'),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF4A5568), // ✅ Light text
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // ✅ NEW: Earning Opportunities Section
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFBBF0F8).withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                getTranslation('earning_opportunities'),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6B73FF), // ✅ Primary Blue
                                ),
                              ),
                              
                              const SizedBox(height: 16),
                              
                              _buildEarningItem(getTranslation('earning1')),
                              _buildEarningItem(getTranslation('earning2')),
                              _buildEarningItem(getTranslation('earning3')),
                              _buildEarningItem(getTranslation('earning4')),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Stats Section
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6B73FF), // ✅ Primary Blue
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF6B73FF).withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    const Text(
                                      "23",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Active Ambassadors",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            
                            const SizedBox(width: 16),
                            
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFBBF0F8), // ✅ Light Blue
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFBBF0F8).withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      "₹15,240",
                                      style: TextStyle(
                                        color: Color(0xFF6B73FF), // ✅ Primary Blue
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Average Monthly Earning",
                                      style: TextStyle(
                                        color: Color(0xFF6B73FF),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // ✅ UPDATED: Dynamic Button based on status
                        SizedBox(
                          width: double.infinity,
                          child: _buildActionButton(),
                        ),
                        
                        const SizedBox(height: 40),
                      ],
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

  // ✅ NEW: Build earning item
  Widget _buildEarningItem(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFBBF0F8), // ✅ Light Blue
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF2D3748), // ✅ Dark text
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // ✅ NEW: Build dynamic action button
  Widget _buildActionButton() {
    if (_isApproved) {
      // Approved Ambassador - Show Dashboard Button
      return ElevatedButton.icon(
        onPressed: _navigateToDashboard,
        icon: const Icon(Icons.dashboard, size: 20),
        label: Text(
          getTranslation('view_dashboard'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } else if (_hasApplied) {
      // Applied but not approved - Show pending status
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFBBF0F8), // ✅ Light Blue
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6B73FF)),
                strokeWidth: 2,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              getTranslation('pending_approval'),
              style: const TextStyle(
                color: Color(0xFF6B73FF), // ✅ Primary Blue
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    } else {
      // Not applied - Show apply button
      return ElevatedButton.icon(
        onPressed: _showEligibilityDialog,
        icon: const Icon(Icons.person_add, size: 20),
        label: Text(
          getTranslation('apply_button'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  // ✅ UPDATED: Show eligibility dialog (keeping existing functionality)
  void _showEligibilityDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6B73FF), // ✅ Primary Blue
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_user, color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          getTranslation('eligibility_title'),
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Criteria List (simplified for brevity)
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildCriteriaItem("• Migrant worker (3+ years experience)"),
                        _buildCriteriaItem("• Resident in Kerala for 2+ years"),
                        _buildCriteriaItem("• Basic health knowledge"),
                        _buildCriteriaItem("• Community respected image"),
                        _buildCriteriaItem("• Local language communication"),
                        _buildCriteriaItem("• Age: 18-55 years"),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(getTranslation('cancel'), style: const TextStyle(color: Color(0xFF8B93A6))),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitApplication,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6B73FF),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white), strokeWidth: 2))
                            : Text(getTranslation('apply_now'), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCriteriaItem(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFBBF0F8), // ✅ Light Blue
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14, fontWeight: FontWeight.w500), // ✅ Dark text
      ),
    );
  }

  Future<void> _submitApplication() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // Simulate API call
    await _setApplicationStatus(true);
    setState(() => _isLoading = false);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(getTranslation('success_message')),
        backgroundColor: const Color(0xFF6B73FF), // ✅ Primary Blue
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}
