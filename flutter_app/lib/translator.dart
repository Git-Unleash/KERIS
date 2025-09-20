import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'api_service.dart';

// --- MAIN WIDGET ---

class MedicalTranslatorScreen extends StatefulWidget {
  final String? baseUrl;
  final Locale? currentLocale;

  const MedicalTranslatorScreen({super.key, this.baseUrl, this.currentLocale});

  @override
  State<MedicalTranslatorScreen> createState() =>
      _MedicalTranslatorScreenState();
}

class _MedicalTranslatorScreenState extends State<MedicalTranslatorScreen> {
  final TextEditingController _inputTextController = TextEditingController();
  final TextEditingController _outputTextController = TextEditingController();
  final ScrollController _historyScrollController = ScrollController();

  String _fromLang = 'Hindi';
  String _toLang = 'Malayalam';
  bool _isLoading = false;
  String? _error;
  List<Map<String, dynamic>> _history = [];
  String _selectedLanguage = 'en'; // UI Language

  // Speech Recognition & Synthesis
  late stt.SpeechToText _speech;
  bool _isListening = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlySpeaking; // 'input' or 'output'

  // Backend Communication
  final ApiService _apiService = ApiService();
  String? _userId;
  bool _isInitializing = true;

  // Keep installed STT locales for validation
  List<stt.LocaleName> _installedLocales = [];

  // Native language labels for UI
  final Map<String, String> _languageLabels = {
    'en': 'English',
    'hi': 'हिन्दी',
    'ta': 'தமிழ்',
    'ml': 'മലയാളം',
    'te': 'తెలుగు',
    'kn': 'ಕನ್ನಡ',
    'bn': 'বাংলা',
    'or': 'ଓଡିଆ',
    'as': 'অসমীয়া',
  };

  // UI Text translations
  final Map<String, Map<String, String>> _translations = {
    'en': {
      'appTitle': 'Medical Communication Bridge',
      'connecting': 'Connecting to server...',
      'describeSymptoms': '1. Describe Symptoms',
      'typeOrMic': 'Type or use the mic...',
      'translateSave': '2. Translate & Save',
      'viewTranslation': '3. View Medical Translation',
      'translationAppears': 'Translation appears here...',
      'conversationHistory': 'Conversation History',
      'noHistory': 'No history yet.',
      'patient': 'Patient',
      'medical': 'Medical',
      'swapLanguages': 'Swap Languages',
      'speak': 'Speak',
      'listen': 'Listen',
      'stop': 'Stop',
      'close': 'Close',
      'enterText': 'Please enter some text to translate.',
      'apiKeyError': 'API Key not found. Please check your .env file.',
      'translationFailed': 'Translation failed',
      'speechError': 'Speech recognition error',
      'speechNotAvailable': 'Speech recognition not available on this device.',
      'micPermissionDenied': 'Microphone permission denied.',
      'couldNotConnect': 'Could not connect to the backend. Please restart.',
      'saveConversationFailed': 'Failed to save the conversation.',
      'audioGenerationFailed': 'Could not generate audio',
    },
    'hi': {
      'appTitle': 'चिकित्सा संचार सेतु',
      'connecting': 'सर्वर से कनेक्ट हो रहे हैं...',
      'describeSymptoms': '1. लक्षणों का वर्णन करें',
      'typeOrMic': 'टाइप करें या माइक का उपयोग करें...',
      'translateSave': '2. अनुवाद करें और सेव करें',
      'viewTranslation': '3. चिकित्सा अनुवाद देखें',
      'translationAppears': 'अनुवाद यहाँ दिखाई देगा...',
      'conversationHistory': 'बातचीत का इतिहास',
      'noHistory': 'अभी तक कोई इतिहास नहीं।',
      'patient': 'रोगी',
      'medical': 'चिकित्सा',
      'swapLanguages': 'भाषाएं बदलें',
      'speak': 'बोलें',
      'listen': 'सुनें',
      'stop': 'रुकें',
      'close': 'बंद करें',
      'enterText': 'कृपया अनुवाद के लिए कुछ टेक्स्ट दर्ज करें।',
      'apiKeyError': 'API की नहीं मिली। कृपया अपनी .env फ़ाइल जांचें।',
      'translationFailed': 'अनुवाद असफल',
      'speechError': 'भाषण पहचान त्रुटि',
      'speechNotAvailable': 'इस डिवाइस पर भाषण पहचान उपलब्ध नहीं।',
      'micPermissionDenied': 'माइक्रोफोन अनुमति अस्वीकार।',
      'couldNotConnect': 'बैकएंड से कनेक्ट नहीं हो सका। कृपया पुनः आरंभ करें।',
      'saveConversationFailed': 'बातचीत सेव करने में असफल।',
      'audioGenerationFailed': 'ऑडियो जेनरेट नहीं हो सका',
    },
    'ta': {
      'appTitle': 'மருத்துவ தொடர்பு பாலம்',
      'connecting': 'சர்வருடன் இணைக்கிறது...',
      'describeSymptoms': '1. அறிகுறிகளை விவரிக்கவும்',
      'typeOrMic': 'டைப் செய்யவும் அல்லது மைக்கைப் பயன்படுத்தவும்...',
      'translateSave': '2. மொழிபெயர்த்து சேமிக்கவும்',
      'viewTranslation': '3. மருத்துவ மொழிபெயர்ப்பைப் பார்க்கவும்',
      'translationAppears': 'மொழிபெயர்ப்பு இங்கே தோன்றும்...',
      'conversationHistory': 'உரையாடல் வரலாறு',
      'noHistory': 'இன்னும் வரலாறு இல்லை।',
      'patient': 'நோயாளி',
      'medical': 'மருத்துவம்',
      'swapLanguages': 'மொழிகளை மாற்று',
      'speak': 'பேசு',
      'listen': 'கேள்',
      'stop': 'நிறுத்து',
      'close': 'மூடு',
      'enterText': 'மொழிபெயர்க்க சில உரையை உள்ளிடவும்।',
      'apiKeyError': 'API கீ காணவில்லை। உங்கள் .env கோப்பைச் சரிபார்க்கவும்।',
      'translationFailed': 'மொழிபெயர்ப்பு தோல்வி',
      'speechError': 'பேச்சு அடையாள பிழை',
      'speechNotAvailable': 'இந்த சாதனத்தில் பேச்சு அடையாளம் கிடைக்கவில்லை।',
      'micPermissionDenied': 'மைக்ரோஃபோன் அனுமதி மறுக்கப்பட்டது।',
      'couldNotConnect':
          'பின்தள சேவையுடன் இணைக்க முடியவில்லை। மீண்டும் தொடங்கவும்।',
      'saveConversationFailed': 'உரையாடலைச் சேமிக்க முடியவில்லை।',
      'audioGenerationFailed': 'ஆடியோ உருவாக்க முடியவில்லை',
    },
    'ml': {
      'appTitle': 'മെഡിക്കൽ കമ്മ്യൂണിക്കേഷൻ ബ്രിഡ്ജ്',
      'connecting': 'സെർവറുമായി കണക്ട് ചെയ്യുന്നു...',
      'describeSymptoms': '1. ലക്ഷണങ്ങൾ വിവരിക്കുക',
      'typeOrMic': 'ടൈപ്പ് ചെയ്യുക അല്ലെങ്കിൽ മൈക്ക് ഉപയോഗിക്കുക...',
      'translateSave': '2. വിവർത്തനം ചെയ്ത് സേവ് ചെയ്യുക',
      'viewTranslation': '3. മെഡിക്കൽ വിവർത്തനം കാണുക',
      'translationAppears': 'വിവർത്തനം ഇവിടെ പ്രത്യക്ഷപ്പെടും...',
      'conversationHistory': 'സംഭാഷണ ചരിത്രം',
      'noHistory': 'ഇതുവരെ ചരിത്രമില്ല.',
      'patient': 'രോഗി',
      'medical': 'മെഡിക്കൽ',
      'swapLanguages': 'ഭാഷകൾ മാറ്റുക',
      'speak': 'സംസാരിക്കുക',
      'listen': 'കേൾക്കുക',
      'stop': 'നിർത്തുക',
      'close': 'അടയ്ക്കുക',
      'enterText': 'വിവർത്തനത്തിനായി കുറച്ച് ടെക്സ്റ്റ് നൽകുക.',
      'apiKeyError': 'API കീ കണ്ടെത്തിയില്ല. നിങ്ങളുടെ .env ഫയൽ പരിശോധിക്കുക.',
      'translationFailed': 'വിവർത്തനം പരാജയപ്പെട്ടു',
      'speechError': 'സ്പീച്ച് റെക്കഗ്നിഷൻ പിശക്',
      'speechNotAvailable': 'ഈ ഉപകരണത്തിൽ സ്പീച്ച് റെക്കഗ്നിഷൻ ലഭ്യമല്ല.',
      'micPermissionDenied': 'മൈക്രോഫോൺ അനുമതി നിരസിച്ചു.',
      'couldNotConnect':
          'ബാക്കെൻഡുമായി കണക്ട് ചെയ്യാൻ കഴിഞ്ഞില്ല. പുനരാരംഭിക്കുക.',
      'saveConversationFailed': 'സംഭാഷണം സേവ് ചെയ്യുന്നതിൽ പരാജയപ്പെട്ടു.',
      'audioGenerationFailed': 'ഓഡിയോ ജനറേറ്റ് ചെയ്യാൻ കഴിഞ്ഞില്ല',
    },
    'te': {
      'appTitle': 'వైద్య సంభాషణ వంతెన',
      'connecting': 'సర్వర్‌తో కనెక్ట్ అవుతోంది...',
      'describeSymptoms': '1. లక్షణాలను వివరించండి',
      'typeOrMic': 'టైప్ చేయండి లేదా మైక్‌ను ఉపయోగించండి...',
      'translateSave': '2. అనువదించి సేవ్ చేయండి',
      'viewTranslation': '3. వైద్య అనువాదాన్ని చూడండి',
      'translationAppears': 'అనువాదం ఇక్కడ కనిపిస్తుంది...',
      'conversationHistory': 'సంభాషణ చరిత్ర',
      'noHistory': 'ఇంకా చరిత్ర లేదు.',
      'patient': 'రోగి',
      'medical': 'వైద్య',
      'swapLanguages': 'భాషలను మార్చు',
      'speak': 'మాట్లాడు',
      'listen': 'వినండి',
      'stop': 'ఆపు',
      'close': 'మూసివేయి',
      'enterText': 'అనువాదం చేయడానికి కొంత టెక్స్ట్ నమోదు చేయండి.',
      'apiKeyError': 'API కీ కనుగొనబడలేదు. మీ .env ఫైల్‌ను తనిఖీ చేయండి.',
      'translationFailed': 'అనువాదం విఫలమైంది',
      'speechError': 'స్పీచ్ రికగ్నిషన్ లోపం',
      'speechNotAvailable': 'ఈ పరికరంలో స్పీచ్ రికగ్నిషన్ అందుబాటులో లేదు.',
      'micPermissionDenied': 'మైక్రోఫోన్ అనుమతి నిరాకరించబడింది.',
      'couldNotConnect':
          'బ్యాకెండ్‌తో కనెక్ట్ చేయడం సాధ్యం కాలేదు. మళ్లీ ప్రారంభించండి.',
      'saveConversationFailed': 'సంభాషణను సేవ్ చేయడంలో విఫలమైంది.',
      'audioGenerationFailed': 'ఆడియో జెనరేట్ చేయలేకపోయింది',
    },
    'kn': {
      'appTitle': 'ವೈದ್ಯಕೀಯ ಸಂವಹನ ಸೇತುವೆ',
      'connecting': 'ಸರ್ವರ್‌ಗೆ ಸಂಪರ್ಕಿಸುತ್ತಿದೆ...',
      'describeSymptoms': '1. ಲಕ್ಷಣಗಳನ್ನು ವಿವರಿಸಿ',
      'typeOrMic': 'ಟೈಪ್ ಮಾಡಿ ಅಥವಾ ಮೈಕ್ ಬಳಸಿ...',
      'translateSave': '2. ಅನುವಾದಿಸಿ ಮತ್ತು ಉಳಿಸಿ',
      'viewTranslation': '3. ವೈದ್ಯಕೀಯ ಅನುವಾದವನ್ನು ನೋಡಿ',
      'translationAppears': 'ಅನುವಾದ ಇಲ್ಲಿ ಕಾಣಿಸುತ್ತದೆ...',
      'conversationHistory': 'ಸಂಭಾಷಣೆ ಇತಿಹಾಸ',
      'noHistory': 'ಇನ್ನೂ ಇತಿಹಾಸವಿಲ್ಲ.',
      'patient': 'ರೋಗಿ',
      'medical': 'ವೈದ್ಯಕೀಯ',
      'swapLanguages': 'ಭಾಷೆಗಳನ್ನು ಬದಲಾಯಿಸಿ',
      'speak': 'ಮಾತನಾಡು',
      'listen': 'ಆಲಿಸು',
      'stop': 'ನಿಲ್ಲಿಸು',
      'close': 'ಮುಚ್ಚು',
      'enterText': 'ಅನುವಾದಕ್ಕಾಗಿ ಸ್ವಲ್ಪ ಪಠ್ಯವನ್ನು ನಮೂದಿಸಿ.',
      'apiKeyError': 'API ಕೀ ಕಂಡುಬಂದಿಲ್ಲ. ನಿಮ್ಮ .env ಫೈಲ್ ಪರಿಶೀಲಿಸಿ.',
      'translationFailed': 'ಅನುವಾದ ವಿಫಲವಾಗಿದೆ',
      'speechError': 'ಭಾಷಣ ಗುರುತಿಸುವಿಕೆ ದೋಷ',
      'speechNotAvailable': 'ಈ ಸಾಧನದಲ್ಲಿ ಭಾಷಣ ಗುರುತಿಸುವಿಕೆ ಲಭ್ಯವಿಲ್ಲ.',
      'micPermissionDenied': 'ಮೈಕ್ರೊಫೋನ್ ಅನುಮತಿ ನಿರಾಕರಿಸಲಾಗಿದೆ.',
      'couldNotConnect':
          'ಬ್ಯಾಕೆಂಡ್‌ಗೆ ಸಂಪರ್ಕಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ಮರುಪ್ರಾರಂಭಿಸಿ.',
      'saveConversationFailed': 'ಸಂಭಾಷಣೆಯನ್ನು ಉಳಿಸುವಲ್ಲಿ ವಿಫಲವಾಗಿದೆ.',
      'audioGenerationFailed': 'ಆಡಿಯೋ ಉತ್ಪಾದಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ',
    },
  };

  // Helper function to get translation
  String _t(String key) {
    return _translations[_selectedLanguage]?[key] ?? _translations['en']![key]!;
  }

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _audioPlayer.setVolume(1.0);

    // Initialize selected language from widget parameter
    if (widget.currentLocale != null) {
      final langCode = widget.currentLocale!.languageCode;
      _selectedLanguage =
          _languageLabels.containsKey(langCode) ? langCode : 'en';
    }

    _initializeAndLoadUser();
  }

  Future<void> _initializeAndLoadUser() async {
    // Initialize Speech Recognition
    final available = await _speech.initialize(
      onError:
          (val) =>
              setState(() => _error = '${_t('speechError')}: ${val.errorMsg}'),
      onStatus: (val) {
        if (val == 'done' || val == 'notListening') {
          setState(() => _isListening = false);
        }
      },
    );

    if (available) {
      try {
        _installedLocales = await _speech.locales();
      } catch (_) {
        _installedLocales = [];
      }
    }

    // Get User ID from storage or backend
    final prefs = await SharedPreferences.getInstance();
    String? storedUserId = prefs.getString('userId');
    if (storedUserId == null) {
      storedUserId = await _apiService.getAnonymousUserId();
      if (storedUserId != null) {
        await prefs.setString('userId', storedUserId);
      }
    }
    if (storedUserId != null) {
      setState(() => _userId = storedUserId);
      await _fetchHistory();
    } else {
      setState(() => _error = _t('couldNotConnect'));
    }

    setState(() => _isInitializing = false);
  }

  @override
  void dispose() {
    _inputTextController.dispose();
    _outputTextController.dispose();
    _historyScrollController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _fetchHistory() async {
    if (_userId == null) return;
    final historyData = await _apiService.getHistory(_userId!);
    if (mounted) {
      setState(() => _history = historyData);
      _scrollToBottom();
    }
  }

  Future<void> _saveConversation(String original, String translated) async {
    if (_userId == null) return;
    final historyData = {
      'userId': _userId!,
      'originalText': original,
      'translatedText': translated,
      'fromLang': _fromLang,
      'toLang': _toLang,
    };
    final success = await _apiService.saveHistory(historyData);
    if (success) {
      await _fetchHistory();
    } else {
      setState(() => _error = _t('saveConversationFailed'));
    }
  }

  Future<void> _handleTranslate() async {
    if (_inputTextController.text.trim().isEmpty) {
      setState(() => _error = _t('enterText'));
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
      _outputTextController.clear();
    });

    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null) {
      setState(() => _error = _t('apiKeyError'));
      return;
    }

    print("=== TRANSLATION DEBUG ===");
    print("From: $_fromLang -> To: $_toLang");
    print("Input text: '${_inputTextController.text.trim()}'");

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$apiKey',
    );

    // UPDATED SYSTEM PROMPT - NO FORMATTING
    const systemPrompt =
        "You are a medical translator. Translate the patient's symptom description from the source language to the target language using appropriate medical terminology. Return ONLY the translated text without any formatting, labels, asterisks, or additional explanations.";

    // UPDATED USER QUERY - MORE SPECIFIC
    final userQuery =
        'Translate from $_fromLang to $_toLang: "${_inputTextController.text}"';

    print("System prompt: $systemPrompt");
    print("User query: $userQuery");

    try {
      print("Making request to Gemini API...");

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'contents': [
            {
              'parts': [
                {'text': userQuery},
              ],
            },
          ],
          'systemInstruction': {
            'parts': [
              {'text': systemPrompt},
            ],
          },
        }),
      );

      print("Gemini response status: ${response.statusCode}");
      print("Gemini response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final translatedText =
            data['candidates'][0]['content']['parts'][0]['text'] as String;

        // CLEAN UP THE TRANSLATION - REMOVE FORMATTING
        String cleanTranslation =
            translatedText
                .trim()
                .replaceAll(RegExp(r'\*+'), '') // Remove asterisks
                .replaceAll(RegExp(r'^\w+:\s*'), '') // Remove "Hindi: " etc.
                .replaceAll(
                  RegExp(r'\*\*\w+\*\*:\s*'),
                  '',
                ) // Remove **Hindi**: etc.
                .replaceAll(
                  RegExp(r'Translation:\s*'),
                  '',
                ) // Remove "Translation: "
                .replaceAll(RegExp(r'^\d+\.\s*'), '') // Remove "1. " etc.
                .trim();

        print("Cleaned translation: '$cleanTranslation'");

        setState(() {
          _outputTextController.text = cleanTranslation;
        });

        await _saveConversation(
          _inputTextController.text.trim(),
          cleanTranslation,
        );
      } else {
        throw Exception('API Error: ${response.body}');
      }
    } catch (e) {
      print("Translation error: $e");
      setState(() => _error = '${_t('translationFailed')}: ${e.toString()}');
    } finally {
      print("========================");
      setState(() => _isLoading = false);
    }
  }

  void _swapLanguages() {
    if (_isLoading) return;
    final tempLang = _fromLang;
    final tempInputText = _inputTextController.text;
    setState(() {
      _fromLang = _toLang;
      _toLang = tempLang;
      _inputTextController.text = _outputTextController.text;
      _outputTextController.text = tempInputText;
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_historyScrollController.hasClients) {
        _historyScrollController.animateTo(
          _historyScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // --- SPEECH TO TEXT (STT) ---

  String _resolveLocaleId(String desired) {
    final desiredId = langToCode[desired] ?? 'en-US';
    if (_installedLocales.any((l) => l.localeId == desiredId)) {
      return desiredId;
    }
    _error ??=
        'Selected speech locale ($desiredId) not installed on device. Falling back to English. Install the language pack in system settings for best results.';
    return 'en-US';
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    final hasSpeech = await _speech.initialize(
      onError:
          (val) =>
              setState(() => _error = '${_t('speechError')}: ${val.errorMsg}'),
      onStatus: (val) {
        if (val == 'done' || val == 'notListening') {
          setState(() => _isListening = false);
        }
      },
    );

    if (!hasSpeech) {
      setState(() => _error = _t('speechNotAvailable'));
      return;
    }

    final status = await _speech.hasPermission;
    if (!status) {
      final granted = await _speech.initialize();
      if (!granted) {
        setState(() => _error = _t('micPermissionDenied'));
        return;
      }
    }

    final localeId = _resolveLocaleId(_fromLang);
    _inputTextController.clear();
    _speech.listen(
      localeId: localeId,
      onResult:
          (val) =>
              setState(() => _inputTextController.text = val.recognizedWords),
    );
    setState(() => _isListening = true);
  }

  // --- TEXT TO SPEECH (TTS) ---

  Future<void> _handleSpeak(String text, String source) async {
    if (text.trim().isEmpty) return;
    setState(() => _currentlySpeaking = source);

    final baseUrl = widget.baseUrl ?? dotenv.env['BACKEND_BASE_URL']!;
    final url = Uri.parse('$baseUrl/tts');
    final languageCode = langToCode[_toLang] ?? 'en-US';

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'text': text, 'languageCode': languageCode}),
      );

      debugPrint('TTS status: ${response.statusCode}');
      debugPrint('TTS body length: ${response.body.length}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        final base64Audio = data['audioContent'] as String?;
        if (base64Audio == null || base64Audio.isEmpty) {
          throw Exception('Empty audio content received.');
        }
        final audioBytes = base64Decode(base64Audio);
        await _audioPlayer.stop();
        await _audioPlayer.play(BytesSource(audioBytes));
        _audioPlayer.onPlayerComplete.first.then((_) {
          if (mounted) setState(() => _currentlySpeaking = null);
        });
      } else {
        throw Exception('TTS backend error (status ${response.statusCode}).');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = "${_t('audioGenerationFailed')}: ${e.toString()}";
          _currentlySpeaking = null;
        });
      }
    }
  }

  // --- UI WIDGETS ---

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(_t('connecting')),
            ],
          ),
        ),
      );
    }

    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('appTitle')),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          // Language selection buttons
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: (String langCode) {
              setState(() {
                _selectedLanguage = langCode;
              });
            },
            itemBuilder:
                (context) =>
                    _languageLabels.entries.map((entry) {
                      return PopupMenuItem<String>(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildLanguageSelectors(theme),
                    if (_error != null) _buildMessageBox(),
                    const SizedBox(height: 20),
                    _buildTextInputArea(theme),
                    const SizedBox(height: 20),
                    _buildTranslateButton(theme),
                    const SizedBox(height: 20),
                    _buildOutputTextArea(theme),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _buildHistorySection(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSelectors(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: _LanguageSelector(
            value: _fromLang,
            onChanged: (val) => setState(() => _fromLang = val!),
            disabled: _isLoading,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: IconButton(
            icon: const Icon(Icons.swap_horiz, size: 28),
            onPressed: _isLoading ? null : _swapLanguages,
            color: theme.primaryColor,
            tooltip: _t('swapLanguages'),
          ),
        ),
        Expanded(
          child: _LanguageSelector(
            value: _toLang,
            onChanged: (val) => setState(() => _toLang = val!),
            disabled: _isLoading,
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBox() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade300),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(_error!, style: TextStyle(color: Colors.red.shade900)),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => setState(() => _error = null),
            color: Colors.red.shade900,
            tooltip: _t('close'),
          ),
        ],
      ),
    );
  }

  Widget _buildTextInputArea(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_t('describeSymptoms'), style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _inputTextController,
          maxLines: 5,
          minLines: 5,
          enabled: !_isLoading,
          decoration: InputDecoration(
            hintText: _t('typeOrMic'),
            filled: true,
            fillColor: Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon:
                      _isListening
                          ? const Icon(Icons.stop, color: Colors.red)
                          : const Icon(Icons.mic),
                  onPressed: _isLoading ? null : _toggleListening,
                  tooltip: _isListening ? _t('stop') : _t('listen'),
                ),
                IconButton(
                  icon:
                      _currentlySpeaking == 'input'
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.volume_up),
                  onPressed:
                      (_isLoading || _inputTextController.text.isEmpty)
                          ? null
                          : () =>
                              _handleSpeak(_inputTextController.text, 'input'),
                  tooltip: _t('speak'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTranslateButton(ThemeData theme) {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _handleTranslate,
      icon:
          _isLoading
              ? Container(
                width: 24,
                height: 24,
                padding: const EdgeInsets.all(2.0),
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
              )
              : const Icon(Icons.translate),
      label: Text(_t('translateSave')),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildOutputTextArea(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_t('viewTranslation'), style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _outputTextController,
          readOnly: true,
          maxLines: 5,
          minLines: 5,
          decoration: InputDecoration(
            hintText: _t('translationAppears'),
            filled: true,
            fillColor: Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            suffixIcon: IconButton(
              icon:
                  _currentlySpeaking == 'output'
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.volume_up),
              onPressed:
                  (_isLoading || _outputTextController.text.isEmpty)
                      ? null
                      : () =>
                          _handleSpeak(_outputTextController.text, 'output'),
              tooltip: _t('speak'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHistorySection(ThemeData theme) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_t('conversationHistory'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  _history.isEmpty
                      ? Center(child: Text(_t('noHistory')))
                      : ListView.builder(
                        controller: _historyScrollController,
                        itemCount: _history.length,
                        itemBuilder: (context, index) {
                          final item = _history[index];
                          return _HistoryItem(
                            item: item,
                            translations: _translations[_selectedLanguage]!,
                          );
                        },
                      ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- HELPER WIDGETS ---

class _LanguageSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;
  final bool disabled;

  const _LanguageSelector({
    required this.value,
    required this.onChanged,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      items:
          languages.map((lang) {
            return DropdownMenuItem(value: lang, child: Text(lang));
          }).toList(),
      onChanged: disabled ? null : onChanged,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[200],
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final Map<String, String> translations;

  const _HistoryItem({required this.item, required this.translations});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timestampString = item['createdAt'] as String?;
    final displayDate =
        timestampString != null
            ? DateTime.parse(timestampString).toLocal()
            : null;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHistoryText(
              label:
                  "${item['fromLang']} (${translations['patient'] ?? 'Patient'})",
              text: item['originalText'],
              labelStyle: theme.textTheme.bodySmall!.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const Divider(height: 16),
            _buildHistoryText(
              label:
                  "${item['toLang']} (${translations['medical'] ?? 'Medical'})",
              text: item['translatedText'],
              labelStyle: theme.textTheme.bodySmall!.copyWith(
                color: theme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (displayDate != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "${displayDate.year}-${displayDate.month.toString().padLeft(2, '0')}-${displayDate.day.toString().padLeft(2, '0')} ${displayDate.hour.toString().padLeft(2, '0')}:${displayDate.minute.toString().padLeft(2, '0')}",
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryText({
    required String label,
    required String text,
    required TextStyle labelStyle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle),
        const SizedBox(height: 4),
        Text(text),
      ],
    );
  }
}

// --- DATA & CONSTANTS ---

const List<String> languages = [
  'Hindi',
  'Bengali',
  'Odia',
  'Assamese',
  'Malayalam',
  'English',
  'Tamil',
  'Telugu',
  'Kannada',
];

const Map<String, String> langToCode = {
  'Hindi': 'hi-IN',
  'Bengali': 'bn-IN',
  'English': 'en-US',
  'Malayalam': 'ml-IN',
  'Odia': 'or-IN',
  'Assamese': 'as-IN',
  'Tamil': 'ta-IN',
  'Telugu': 'te-IN',
  'Kannada': 'kn-IN',
};
