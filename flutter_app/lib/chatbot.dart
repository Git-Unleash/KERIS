import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';

class EnhancedChatbotPage extends StatefulWidget {
  final String baseUrl;
  final Locale currentLocale;

  const EnhancedChatbotPage({
    super.key,
    required this.baseUrl,
    required this.currentLocale,
  });

  @override
  State<EnhancedChatbotPage> createState() => _EnhancedChatbotPageState();
}

class _EnhancedChatbotPageState extends State<EnhancedChatbotPage> {
  final TextEditingController _msg = TextEditingController();
  final stt.SpeechToText _stt = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  String? _answer;
  List<Map<String, dynamic>> _nearby = [];
  bool _loading = false;
  String? _error;
  bool _sttReady = false;
  bool _listening = false;
  String _currentSTTLocale = 'en-IN';
  String _debugInfo = '';
  String _permissionStatus = '';
  String _selectedLanguage = 'en';

  // Native language button labels
  final Map<String, String> _languageLabels = {
    'en': 'English',
    'hi': 'हिन्दी',
    'ta': 'தமிழ்',
    'ml': 'മലയാളം',
    'te': 'తెలుగు',
    'kn': 'ಕನ್ನಡ',
  };

  // Hospital UI translations
  final Map<String, Map<String, String>> _translations = {
    'en': {
      'findHospitals': 'Find Nearest Hospitals',
      'hospitalsFound': 'hospitals found',
      'address': 'Address',
      'phone': 'Phone',
      'distance': 'Distance',
      'location': 'Location',
      'openMaps': 'Open in Maps',
      'notAvailable': 'Not available',
      'km': 'km',
      'locationServicesDisabled': 'Please enable location services',
      'locationPermissionDenied': 'Location permission denied',
    },
    'hi': {
      'findHospitals': 'निकटतम अस्पताल खोजें',
      'hospitalsFound': 'अस्पताल मिले',
      'address': 'पता',
      'phone': 'फोन',
      'distance': 'दूरी',
      'location': 'स्थान',
      'openMaps': 'मैप में खोलें',
      'notAvailable': 'उपलब्ध नहीं',
      'km': 'किमी',
      'locationServicesDisabled': 'कृपया स्थान सेवाएं सक्षम करें',
      'locationPermissionDenied': 'स्थान अनुमति अस्वीकार',
    },
    'ta': {
      'findHospitals': 'அருகிலுள்ள மருத்துவமனைகளைக் கண்டறியவும்',
      'hospitalsFound': 'மருத்துவமனைகள் கிடைத்தன',
      'address': 'முகவரி',
      'phone': 'தொலைபேசி',
      'distance': 'தூரம்',
      'location': 'இடம்',
      'openMaps': 'வரைபடத்தில் திற',
      'notAvailable': 'கிடைக்கவில்லை',
      'km': 'கிமீ',
      'locationServicesDisabled': 'தயவுசெய்து இடம் சேவைகளை இயக்கவும்',
      'locationPermissionDenied': 'இடம் அனுமதி மறுக்கப்பட்டது',
    },
    'ml': {
      'findHospitals': 'അടുത്തുള്ള ആശുപത്രികൾ കണ്ടെത്തുക',
      'hospitalsFound': 'ആശുപത്രികൾ കണ്ടെത്തി',
      'address': 'വിലാസം',
      'phone': 'ഫോൺ',
      'distance': 'ദൂരം',
      'location': 'സ്ഥലം',
      'openMaps': 'മാപ്പിൽ തുറക്കുക',
      'notAvailable': 'ലഭ്യമല്ല',
      'km': 'കിമീ',
      'locationServicesDisabled':
          'ദയവായി ലൊക്കേഷൻ സേവനങ്ങൾ പ്രവർത്തനക്ഷമമാക്കുക',
      'locationPermissionDenied': 'ലൊക്കേഷൻ അനുമതി നിരസിച്ചു',
    },
    'te': {
      'findHospitals': 'సమీప ఆసుపత్రులను కనుగొనండి',
      'hospitalsFound': 'ఆసుపత్రులు దొరికాయి',
      'address': 'చిరునామా',
      'phone': 'ఫోన్',
      'distance': 'దూరం',
      'location': 'స్థలం',
      'openMaps': 'మ్యాప్‌లో తెరవండి',
      'notAvailable': 'అందుబాటులో లేదు',
      'km': 'కిమీ',
      'locationServicesDisabled': 'దయచేసి లొకేషన్ సేవలను ప్రారంభించండి',
      'locationPermissionDenied': 'లొకేషన్ అనుమతి తిరస్కరించబడింది',
    },
    'kn': {
      'findHospitals': 'ಹತ್ತಿರದ ಆಸ್ಪತ್ರೆಗಳನ್ನು ಹುಡುಕಿ',
      'hospitalsFound': 'ಆಸ್ಪತ್ರೆಗಳು ಸಿಕ್ಕಿವೆ',
      'address': 'ವಿಳಾಸ',
      'phone': 'ಫೋನ್',
      'distance': 'ದೂರ',
      'location': 'ಸ್ಥಳ',
      'openMaps': 'ನಕ್ಷೆಯಲ್ಲಿ ತೆರೆಯಿರಿ',
      'notAvailable': 'ಲಭ್ಯವಿಲ್ಲ',
      'km': 'ಕಿಮೀ',
      'locationServicesDisabled': 'ದಯವಿಟ್ಟು ಸ್ಥಳ ಸೇವೆಗಳನ್ನು ಸಕ್ರಿಯಗೊಳಿಸಿ',
      'locationPermissionDenied': 'ಸ್ಥಳ ಅನುಮತಿ ನಿರಾಕರಿಸಲಾಗಿದೆ',
    },
  };

  final Map<String, String> _sttLocales = {
    'en': 'en-IN',
    'hi': 'hi-IN',
    'ta': 'ta-IN',
    'ml': 'ml-IN',
    'te': 'te-IN',
    'kn': 'kn-IN',
  };

  final Map<String, String> _ttsLanguages = {
    'en': 'en-IN',
    'hi': 'hi-IN',
    'ta': 'ta-IN',
    'ml': 'ml-IN',
    'te': 'te-IN',
    'kn': 'kn-IN',
  };

  // Helper function to get translation
  String _t(String key) {
    return _translations[_selectedLanguage]?[key] ?? _translations['en']![key]!;
  }

  @override
  void initState() {
    super.initState();
    _initVoiceFixed();

    final currentLang = widget.currentLocale.languageCode;
    _selectedLanguage =
        _languageLabels.containsKey(currentLang) ? currentLang : 'en';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateLocaleForSTT();
  }

  void _updateLocaleForSTT() {
    final sttLocale = _sttLocales[_selectedLanguage] ?? 'en-IN';
    setState(() {
      _currentSTTLocale = sttLocale;
    });
  }

  Future<void> _initVoiceFixed() async {
    print("🚀 INITIALIZING VOICE...");

    setState(() {
      _debugInfo = "Initializing speech...";
      _permissionStatus = "Checking...";
    });

    try {
      bool available = await _stt.initialize(
        onStatus: (status) {
          print("🔊 STT Status: $status");
          setState(() {
            _debugInfo = "Status: $status";
          });

          if (status == 'listening') {
            setState(() => _listening = true);
          } else if (status == 'notListening' || status == 'done') {
            setState(() => _listening = false);
          }
        },

        onError: (error) {
          print("❌ STT Error: ${error.errorMsg}");

          if (error.errorMsg == 'error_speech_timeout') {
            setState(() {
              _debugInfo = "⏰ TIMEOUT - Speak LOUDER and CLEARER!";
              _listening = false;
            });

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    '⏰ Speech timeout! Try speaking LOUDER and CLEARER',
                  ),
                  backgroundColor: Colors.orange,
                  duration: Duration(seconds: 4),
                ),
              );
            }
          } else {
            setState(() {
              _debugInfo = "❌ Error: ${error.errorMsg}";
              _listening = false;
            });
          }
        },
      );

      if (available) {
        bool hasPermission = await _stt.hasPermission;

        setState(() {
          _sttReady = hasPermission;
          _permissionStatus = hasPermission ? "GRANTED" : "DENIED";
          _debugInfo =
              hasPermission
                  ? "✅ Ready - Select language and speak!"
                  : "❌ No microphone permission";
        });
      }
    } catch (e) {
      setState(() {
        _sttReady = false;
        _debugInfo = "Init failed: $e";
      });
    }
  }

  Future<void> _startListen() async {
    if (!_sttReady) {
      _showDebugDialog("Speech not ready");
      return;
    }

    print("🎤 STARTING TO LISTEN...");
    print("🌍 Selected Language: $_selectedLanguage");
    print("🌍 Using STT Locale: $_currentSTTLocale");

    setState(() {
      _listening = true;
      _debugInfo =
          "Listening in ${_languageLabels[_selectedLanguage]} ($_currentSTTLocale)";
    });

    try {
      bool? isListening = await _stt.listen(
        onResult: (result) {
          print(
            "🗣️ SPEECH: '${result.recognizedWords}' in $_currentSTTLocale",
          );

          setState(() {
            _msg.text = result.recognizedWords;
            _debugInfo =
                "Heard (${_languageLabels[_selectedLanguage]}): '${result.recognizedWords}'";
          });

          if (result.finalResult == true && result.recognizedWords.isNotEmpty) {
            print("✅ Final result in $_selectedLanguage");
          }
        },

        localeId: _currentSTTLocale,
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        cancelOnError: false,
        listenMode: stt.ListenMode.dictation,

        onSoundLevelChange: (level) {
          if (level > 0.1) {
            setState(() {
              _debugInfo =
                  "Sound (${_languageLabels[_selectedLanguage]}): ${level.toStringAsFixed(2)}";
            });
          }
        },
      );

      if (isListening == true) {
        setState(() {
          _debugInfo =
              "👂 LISTENING IN ${_languageLabels[_selectedLanguage]?.toUpperCase()} - SPEAK NOW!";
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '🎤 LISTENING IN ${_languageLabels[_selectedLanguage]?.toUpperCase()} - SPEAK NOW!',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      } else {
        setState(() {
          _listening = false;
          _debugInfo = "Failed to start - check mic permissions";
        });
      }
    } catch (e) {
      print("💥 Listen error: $e");
      setState(() {
        _listening = false;
        _debugInfo = "Error: $e";
      });
    }
  }

  Future<void> _stopListen() async {
    print("🛑 STOPPING LISTEN...");
    setState(() {
      _listening = false;
      _debugInfo = "Stopping...";
    });

    try {
      await _stt.stop();
      setState(() {
        _debugInfo = "Stopped listening";
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🛑 Speech recognition stopped'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      print("⚠️ Stop listen error: $e");
    }
  }

  void _showDebugDialog(String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('🐛 Debug Info'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Message: $message'),
                  const Divider(),
                  Text('Permission: $_permissionStatus'),
                  Text('STT Ready: $_sttReady'),
                  Text('Listening: $_listening'),
                  Text('Selected Language: $_selectedLanguage'),
                  Text('STT Locale: $_currentSTTLocale'),
                  Text('Debug: $_debugInfo'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _initVoiceFixed();
                },
                child: const Text('🔄 Retry'),
              ),
            ],
          ),
    );
  }

  Future<void> _testMicrophone() async {
    print("🧪 TESTING MICROPHONE...");

    try {
      bool sttPermission = await _stt.hasPermission;
      bool available = await _stt.initialize();

      String result = """
🧪 MICROPHONE TEST:
STT Permission: $sttPermission  
STT Available: $available
Selected Language: $_selectedLanguage
STT Locale: $_currentSTTLocale
Debug Info: $_debugInfo
""";

      _showDebugDialog(result);
    } catch (e) {
      _showDebugDialog("Microphone test failed: $e");
    }
  }

  Future<void> _speak(String text) async {
    final ttsLang = _ttsLanguages[_selectedLanguage] ?? 'en-IN';

    try {
      // SIMPLE CLEAN - Just remove markdown formatting
      String cleanText =
          text
              .replaceAll('**', '') // Remove bold markers
              .replaceAll('*', '') // Remove asterisks
              .replaceAll(RegExp(r'#{1,6}\s'), '') // Remove headers (# ## ###)
              .replaceAll('_', ' ') // Replace underscores with spaces
              .replaceAll('`', '') // Remove code markers
              .replaceAll('>', '') // Remove quote markers
              .replaceAll(
                RegExp(r'^\s*[-•]\s+', multiLine: true),
                '',
              ) // Remove bullet points
              .replaceAll(
                RegExp(r'^\s*\d+\.\s+', multiLine: true),
                '',
              ) // Remove numbered lists
              .replaceAll(
                RegExp(r'\s+'),
                ' ',
              ) // Replace multiple spaces with single space
              .trim(); // Remove leading/trailing spaces

      print("🔊 Original length: ${text.length}");
      print("🔊 Cleaned length: ${cleanText.length}");
      print(
        "🔊 First 100 chars: ${cleanText.length > 100 ? cleanText.substring(0, 100) : cleanText}",
      );

      // Set TTS parameters for slower, clearer speech
      await _tts.setLanguage(ttsLang);
      await _tts.setSpeechRate(0.6); // SLOWER: 0.6 instead of 0.9
      await _tts.setPitch(1.0); // Normal pitch
      await _tts.setVolume(0.9); // Good volume

      // Speak the ENTIRE cleaned text at once
      await _tts.speak(cleanText);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '🔊 Speaking in ${_languageLabels[_selectedLanguage]} ($ttsLang)',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('TTS Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Text-to-speech failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _send() async {
    if (_msg.text.trim().isEmpty) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final uri = Uri.parse('${widget.baseUrl}/chat');

      print("🌍 FORCING LANGUAGE: $_selectedLanguage");

      final resp = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': _msg.text.trim(),
          'language_code': _selectedLanguage,
        }),
      );

      debugPrint('chat status=${resp.statusCode} body=${resp.body}');

      if (resp.statusCode == 200) {
        final js = jsonDecode(resp.body) as Map<String, dynamic>;
        setState(() => _answer = js['answer']?.toString());
      } else {
        setState(
          () => _answer = '${l10n.error} ${resp.statusCode}: ${resp.body}',
        );
      }
    } catch (e) {
      setState(() => _answer = '${l10n.error}: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _findHospitals() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _answer = _t('locationServicesDisabled'));
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        setState(() => _answer = _t('locationPermissionDenied'));
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final uri = Uri.parse(
        '${widget.baseUrl}/geo/nearest-hospitals'
        '?lat=${pos.latitude}&lng=${pos.longitude}&k=5&max_km=50',
      );

      final resp = await http.get(uri);
      debugPrint('nearest status=${resp.statusCode} body=${resp.body}');

      if (resp.statusCode == 200) {
        final js = jsonDecode(resp.body) as Map<String, dynamic>;
        final results = (js['results'] as List).cast<Map<String, dynamic>>();
        setState(() => _nearby = results);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${results.length} ${_t('hospitalsFound')}'),
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        setState(() => _answer = 'Error ${resp.statusCode}: ${resp.body}');
      }
    } catch (e) {
      setState(() => _answer = 'Error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chatTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: _testMicrophone,
            tooltip: '🐛 Debug Mic',
          ),
          Container(
            decoration: BoxDecoration(
              color:
                  _listening
                      ? Colors.red
                      : (_sttReady ? Colors.green : Colors.grey),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                _listening ? Icons.stop : Icons.mic,
                color: Colors.white,
              ),
              onPressed:
                  _sttReady
                      ? (_listening ? _stopListen : _startListen)
                      : _testMicrophone,
              tooltip:
                  _sttReady ? (_listening ? '🛑 Stop' : '🎤 Speak') : '🧪 Test',
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Debug info container
            if (_debugInfo.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color:
                      _sttReady ? Colors.green.shade100 : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: _sttReady ? Colors.green : Colors.red,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _sttReady ? Icons.check_circle : Icons.error,
                      color: _sttReady ? Colors.green : Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _debugInfo,
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'monospace',
                          color:
                              _sttReady
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Language indicator with native name
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.blue),
              ),
              child: Text(
                'Selected Language: ${_languageLabels[_selectedLanguage]} ($_currentSTTLocale)',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // Native language override buttons with native labels
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(4),
              child: Wrap(
                alignment: WrapAlignment.spaceEvenly,
                spacing: 8,
                children:
                    _languageLabels.entries.map((entry) {
                      final langCode = entry.key;
                      final nativeLabel = entry.value;
                      final isSelected = _selectedLanguage == langCode;

                      return ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedLanguage = langCode;
                            _currentSTTLocale =
                                _sttLocales[langCode] ?? 'en-IN';
                            _debugInfo = 'Selected: $nativeLabel ($langCode)';
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Language set to: $nativeLabel'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isSelected ? Colors.blue : Colors.grey.shade300,
                          foregroundColor:
                              isSelected ? Colors.white : Colors.black,
                          minimumSize: const Size(70, 35),
                        ),
                        child: Text(
                          nativeLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }).toList(),
              ),
            ),

            const SizedBox(height: 8),

            // Text input field
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msg,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: l10n.searchPlaceholder,
                      border: const OutlineInputBorder(),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color:
                                  _listening
                                      ? Colors.red
                                      : (_sttReady ? Colors.blue : Colors.grey),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: Icon(
                                _listening ? Icons.stop : Icons.mic,
                                color: Colors.white,
                                size: 28,
                              ),
                              onPressed:
                                  _sttReady
                                      ? (_listening
                                          ? _stopListen
                                          : _startListen)
                                      : _testMicrophone,
                              tooltip:
                                  _sttReady
                                      ? (_listening
                                          ? '🛑 STOP'
                                          : '🎤 SPEAK NOW!')
                                      : '🧪 TEST',
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: _loading ? null : _send,
                            color: Colors.green,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Status indicator
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  _sttReady
                      ? (_listening ? Icons.mic : Icons.check_circle)
                      : Icons.error,
                  color:
                      _sttReady
                          ? (_listening ? Colors.red : Colors.green)
                          : Colors.red,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _sttReady
                        ? (_listening
                            ? '🎤 LISTENING - SPEAK NOW!'
                            : '✅ Ready - Select language and speak')
                        : '❌ Microphone not ready - Tap debug button',
                    style: TextStyle(
                      color:
                          _sttReady
                              ? (_listening ? Colors.red : Colors.green)
                              : Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Hospital finder button
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _findHospitals,
                icon: const Icon(Icons.local_hospital),
                label: Text(_t('findHospitals')),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Loading indicator
            if (_loading) const LinearProgressIndicator(),

            // Answer display
            if (_answer != null)
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Medical Response (${_languageLabels[_selectedLanguage]})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Listen to response',
                            icon: const Icon(Icons.volume_up),
                            onPressed: () => _speak(_answer!),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: SingleChildScrollView(
                          child: SelectableText(_answer!),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Error display
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),

            // Hospital list
            if (_nearby.isNotEmpty) ...[
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  _t('findHospitals'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: _nearby.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final h = _nearby[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Hospital Name
                            Text(
                              h['name']?.toString() ?? _t('notAvailable'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Address
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${_t('address')}: ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    h['address']?.toString() ??
                                        _t('notAvailable'),
                                    style: TextStyle(
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),

                            // Phone
                            Row(
                              children: [
                                Icon(
                                  Icons.phone,
                                  size: 16,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${_t('phone')}: ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                Text(
                                  h['phone']?.toString() ?? _t('notAvailable'),
                                  style: TextStyle(color: Colors.grey.shade800),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),

                            // Distance
                            Row(
                              children: [
                                Icon(
                                  Icons.straighten,
                                  size: 16,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${_t('distance')}: ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                Text(
                                  '${h['distance_km']} ${_t('km')}',
                                  style: TextStyle(color: Colors.grey.shade800),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Maps button
                            // Maps button - COMPLETE WORKING VERSION
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final mapsUrl = h['maps_url'] as String?;
                                  print(
                                    '🗺️ Maps URL received: $mapsUrl',
                                  ); // Debug log

                                  if (mapsUrl != null && mapsUrl.isNotEmpty) {
                                    try {
                                      // Parse the URL
                                      final uri = Uri.parse(mapsUrl);
                                      print('🔗 Parsed URI: $uri'); // Debug log

                                      // Try to launch the URL
                                      bool launched = await launchUrl(
                                        uri,
                                        mode:
                                            LaunchMode
                                                .externalApplication, // Opens in Maps app
                                      );

                                      print(
                                        '🚀 Launch result: $launched',
                                      ); // Debug log

                                      if (launched && mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '🗺️ Opening ${h['name']} in Maps',
                                            ),
                                            backgroundColor: Colors.green,
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                          ),
                                        );
                                      } else if (!launched && mounted) {
                                        // Fallback: try browser mode
                                        await launchUrl(
                                          uri,
                                          mode: LaunchMode.inAppBrowserView,
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '🌐 Opening ${h['name']} in browser',
                                            ),
                                            backgroundColor: Colors.blue,
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      print('❌ Failed to open maps: $e');

                                      if (mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '❌ Could not open maps: ${e.toString()}',
                                            ),
                                            backgroundColor: Colors.red,
                                            duration: const Duration(
                                              seconds: 3,
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  } else {
                                    print('⚠️ No maps URL available');

                                    if (mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(_t('notAvailable')),
                                          backgroundColor: Colors.orange,
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.map, size: 16),
                                label: Text(_t('openMaps')),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _stt.cancel();
    _tts.stop();
    super.dispose();
  }
}
