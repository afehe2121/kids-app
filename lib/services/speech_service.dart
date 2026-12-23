import 'package:flutter_tts/flutter_tts.dart';

/// Spoken instructions, so a five-year-old who cannot read still knows what to do.
class SpeechService {
  final FlutterTts _tts = FlutterTts();
  bool _configured = false;

  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.05);
      await _tts.setVolume(1.0);
    } catch (_) {
      // A browser without speech support simply stays quiet.
    }
  }

  Future<void> speak(String text, {required bool arabic}) async {
    if (text.trim().isEmpty) return;
    try {
      await _configure();
      await _tts.stop();
      await _tts.setLanguage(arabic ? 'ar-SA' : 'en-US');
      await _tts.speak(text);
    } catch (_) {
      // Ignore: speech is an enhancement, never a blocker.
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
