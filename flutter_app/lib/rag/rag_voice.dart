import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  final stt.SpeechToText _stt = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  // Indian language locale mappings [web:74][web:76][web:79]
  static const Map<String, String> sttLocales = {
    'en': 'en-IN', // English (India)
    'hi': 'hi-IN', // Hindi (India)
    'ta': 'ta-IN', // Tamil (India)
    'ml': 'ml-IN', // Malayalam (India)
    'te': 'te-IN', // Telugu (India)
    'kn': 'kn-IN', // Kannada (India)
    'bn': 'bn-IN', // Bengali (India)
  };

  static const Map<String, String> ttsLanguages = {
    'en': 'en-IN',
    'hi': 'hi-IN',
    'ta': 'ta-IN',
    'ml': 'ml-IN',
    'te': 'te-IN',
    'kn': 'kn-IN',
    'bn': 'bn-IN',
  };

  Future<bool> initSTT({
    String localeId = 'en-IN',
    Function(String)? onStatus,
    Function(String)? onError,
  }) async {
    final available = await _stt.initialize(
      onStatus: onStatus != null ? (status) => onStatus(status) : null,
      onError:
          onError != null
              ? (errorNotification) => onError(errorNotification.errorMsg)
              : null,
    );

    if (!available) return false;

    // Preload available locales for debugging
    try {
      final locales = await _stt.locales();
      print(
        'Available STT locales: ${locales.map((l) => l.localeId).toList()}',
      );
    } catch (e) {
      print('Error loading locales: $e');
    }

    return true;
  }

  Future<void> startListening({
    String localeId = 'en-IN',
    Function(String)? onResult,
    Function(String)? onPartial,
  }) async {
    await _stt.listen(
      localeId: localeId,
      onResult: (res) {
        if (res.hasConfidenceRating && res.confidence > 0.7) {
          onResult?.call(res.recognizedWords);
        } else {
          onPartial?.call(res.recognizedWords);
        }
      },
      listenMode: stt.ListenMode.dictation,
      partialResults: true,
      cancelOnError: false,
      listenFor: const Duration(seconds: 30), // Max listen duration
    );
  }

  Future<void> stopListening() => _stt.stop();
  Future<void> cancelListening() => _stt.cancel();

  bool get isListening => _stt.isListening;
  bool get hasError => _stt.hasError;

  Future<void> speak(
    String text, {
    String lang = 'en-IN',
    double rate = 0.9,
    double pitch = 1.0,
  }) async {
    await _tts.setLanguage(lang);
    await _tts.setSpeechRate(rate);
    await _tts.setPitch(pitch);
    await _tts.speak(text);
  }

  Future<void> setTTSLanguage(String languageCode) async {
    final ttsLang = ttsLanguages[languageCode] ?? 'en-IN';
    await _tts.setLanguage(ttsLang);
  }

  Future<List<String>> getAvailableSTTLocales() async {
    try {
      final locales = await _stt.locales();
      return locales.map((l) => l.localeId).toList();
    } catch (e) {
      print('Error getting available locales: $e');
      return ['en-IN']; // fallback
    }
  }

  Future<void> dispose() async {
    await _stt.cancel();
    await _tts.stop();
  }
}
