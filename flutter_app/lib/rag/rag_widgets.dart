import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'rag_api.dart';
import 'rag_models.dart';

class RagChatPage extends StatefulWidget {
  final RagApi api;
  const RagChatPage({super.key, required this.api});

  @override
  State<RagChatPage> createState() => _RagChatPageState();
}

class _RagChatPageState extends State<RagChatPage> {
  final TextEditingController _ctl = TextEditingController();
  final stt.SpeechToText _stt = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _sttReady = false;
  bool _listening = false;
  RagResponse? _res;
  bool _loading = false;
  String _currentSTTLocale = 'en-IN';
  String? _lastError;

  // Language code mappings for speech-to-text [web:74][web:76][web:79]
  final Map<String, String> _sttLocales = {
    'en': 'en-IN', // English (India)
    'hi': 'hi-IN', // Hindi (India)
    'ta': 'ta-IN', // Tamil (India)
    'ml': 'ml-IN', // Malayalam (India)
    'te': 'te-IN', // Telugu (India)
    'kn': 'kn-IN', // Kannada (India)
  };

  // TTS language mappings [web:78][web:81]
  final Map<String, String> _ttsLanguages = {
    'en': 'en-IN',
    'hi': 'hi-IN',
    'ta': 'ta-IN',
    'ml': 'ml-IN',
    'te': 'te-IN',
    'kn': 'kn-IN',
  };

  @override
  void initState() {
    super.initState();
    _initVoice();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateLocaleForSTT();
  }

  void _updateLocaleForSTT() {
    final locale = Localizations.localeOf(context);
    final sttLocale = _sttLocales[locale.languageCode] ?? 'en-IN';
    setState(() {
      _currentSTTLocale = sttLocale;
    });
  }

  Future<void> _initVoice() async {
    final ok = await _stt.initialize(
      onStatus: (status) => debugPrint('STT Status: $status'),
      onError: (error) {
        debugPrint('STT Error: ${error.errorMsg}');
        setState(() {
          _lastError = error.errorMsg;
          _listening = false;
        });
      },
    );

    if (ok) {
      try {
        final locales = await _stt.locales();
        debugPrint(
          'Available locales: ${locales.map((l) => l.localeId).toList()}',
        );
      } catch (e) {
        debugPrint('Error loading locales: $e');
      }
    }

    setState(() => _sttReady = ok);
  }

  Future<void> _startListen() async {
    if (!_sttReady) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _listening = true;
      _lastError = null;
    });

    try {
      await _stt.listen(
        listenMode: stt.ListenMode.dictation,
        partialResults: true,
        localeId: _currentSTTLocale,
        cancelOnError: false,
        listenFor: const Duration(seconds: 30),
        onResult: (res) {
          setState(() {
            _ctl.text = res.recognizedWords;
          });

          // Auto-stop if final result and confidence is high
          if (res.finalResult &&
              res.hasConfidenceRating &&
              res.confidence > 0.8) {
            _stopListen();
          }
        },
      );

      // Show listening feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.mic, color: Colors.white),
                const SizedBox(width: 8),
                Text('${l10n.listening} ($_currentSTTLocale)'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error starting speech recognition: $e');
      setState(() {
        _listening = false;
        _lastError = e.toString();
      });
    }
  }

  Future<void> _stopListen() async {
    setState(() => _listening = false);
    await _stt.stop();

    if (mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.speechStopped,
          ), // Now properly using localized text
          duration: const Duration(milliseconds: 1000),
        ),
      );
    }
  }

  Future<void> _speak(String text) async {
    final locale = Localizations.localeOf(context);
    final ttsLang = _ttsLanguages[locale.languageCode] ?? 'en-IN';

    try {
      await _tts.setLanguage(ttsLang);
      await _tts.setSpeechRate(0.9);
      await _tts.setPitch(1.0);
      await _tts.speak(text);

      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.speaking} ($ttsLang)'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      debugPrint('TTS Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Speech synthesis error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _send() async {
    if (_ctl.text.trim().isEmpty) return;
    final l10n = AppLocalizations.of(context)!;

    setState(() {
      _loading = true;
      _res = null;
    });

    try {
      final locale = Localizations.localeOf(context);
      final json = await widget.api.query(
        _ctl.text.trim(),
        languageCode: locale.languageCode,
      );
      setState(() => _res = RagResponse.fromJson(json));
      _ctl.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${l10n.error}: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _hospitalTile(Hospital h) {
    return ListTile(
      title: Text(h.name),
      subtitle: Text(
        '${h.address}\n${h.distanceKm == null ? '' : '${h.distanceKm!.toStringAsFixed(1)} km'}',
      ),
      trailing: IconButton(
        icon: const Icon(Icons.map),
        onPressed: () async {
          final uri = Uri.parse(
            'https://www.google.com/maps/search/?api=1&query=${h.lat},${h.lng}',
          );

          try {
            final ok = await canLaunchUrl(uri);
            if (ok) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            } else {
              if (mounted) {
                final l10n = AppLocalizations.of(context)!;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${l10n.error}: Cannot open Maps')),
                );
              }
            }
          } catch (e) {
            if (mounted) {
              final l10n = AppLocalizations.of(context)!;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('${l10n.error}: $e')));
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chatTitle),
        actions: [
          IconButton(
            icon: Icon(_listening ? Icons.mic : Icons.mic_none),
            onPressed:
                _sttReady ? (_listening ? _stopListen : _startListen) : null,
            color: _listening ? Colors.red : null,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _ctl,
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: l10n.searchPlaceholder,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(_listening ? Icons.stop : Icons.mic),
                  onPressed:
                      _sttReady
                          ? (_listening ? _stopListen : _startListen)
                          : null,
                  color: _listening ? Colors.red : Colors.blue,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Error display
            if (_lastError != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Speech Error: $_lastError',
                  style: TextStyle(color: Colors.red.shade800),
                ),
              ),

            // Controls Row
            Row(
              children: [
                ElevatedButton(
                  onPressed: _loading ? null : _send,
                  child: Text(_loading ? l10n.loading : l10n.sendMessage),
                ),
                const SizedBox(width: 12),

                // Voice Control Buttons
                if (_sttReady && !_listening)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.mic_none),
                    label: Text('${l10n.listening} ($_currentSTTLocale)'),
                    onPressed: _startListen,
                  )
                else if (_listening)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.stop),
                    label: Text('Stop'),
                    onPressed: _stopListen,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),

                if (!_sttReady)
                  const Text(
                    'Speech recognition not available',
                    style: TextStyle(color: Colors.grey),
                  ),
              ],
            ),

            const SizedBox(height: 12),
            if (_loading) const LinearProgressIndicator(),

            // Results Section
            if (_res != null) ...[
              Row(
                children: [
                  const Text('Severity: '),
                  Chip(label: Text(_res!.severity)),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Text-to-Speech',
                    icon: const Icon(Icons.volume_up),
                    onPressed: () => _speak(_res!.answer),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Expanded(
                child: SingleChildScrollView(
                  child: SelectableText(
                    _res!.answer,
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),

              const Divider(),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.findHospitals,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),

              Expanded(
                child: ListView.builder(
                  itemCount: _res!.hospitals.length,
                  itemBuilder: (_, i) => _hospitalTile(_res!.hospitals[i]),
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
