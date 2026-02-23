import 'package:flutter_tts/flutter_tts.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    await _tts.setLanguage('en-GB');
    await _tts.setSpeechRate(0.4);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.1);

    _isInitialized = true;
  }

  Future<void> speakLetter(String letter) async {
    await init();
    await _tts.setSpeechRate(0.3);
    await _tts.speak(letter);
  }

  Future<void> speakSound(String sound) async {
    await init();
    await _tts.setSpeechRate(0.25);
    await _tts.speak(sound);
  }

  Future<void> speakWord(String word) async {
    await init();
    await _tts.setSpeechRate(0.35);
    await _tts.speak(word);
  }

  Future<void> speakSoundsSequentially(List<String> sounds) async {
    await init();
    await _tts.setSpeechRate(0.25);
    for (final sound in sounds) {
      await _tts.speak(sound);
      await Future.delayed(const Duration(milliseconds: 600));
    }
  }

  Future<void> speakBlend(List<String> sounds, String word) async {
    await init();
    // First say each sound separately
    await _tts.setSpeechRate(0.25);
    for (final sound in sounds) {
      await _tts.speak(sound);
      await Future.delayed(const Duration(milliseconds: 700));
    }
    // Then blend the whole word
    await Future.delayed(const Duration(milliseconds: 400));
    await _tts.setSpeechRate(0.35);
    await _tts.speak(word);
  }

  Future<void> speakPhrase(String phrase) async {
    await init();
    await _tts.setSpeechRate(0.45);
    await _tts.speak(phrase);
  }

  Future<void> speakEncouragement() async {
    final phrases = [
      'Well done!',
      'Great job!',
      'Fantastic!',
      'You are amazing!',
      'Keep going!',
      'Brilliant!',
      'Super star!',
    ];
    phrases.shuffle();
    await speakPhrase(phrases.first);
  }

  Future<void> stop() async {
    await _tts.stop();
  }

  void dispose() {
    _tts.stop();
  }
}
