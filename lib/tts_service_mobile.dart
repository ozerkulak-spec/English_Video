import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  bool isSpeaking = false;

  VoidCallback? onStart;
  VoidCallback? onComplete;
  VoidCallback? onError;

  Future<void> init() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.48);
    await _tts.setPitch(1.0);

    _tts.setStartHandler(() {
      isSpeaking = true;
      onStart?.call();
    });

    _tts.setCompletionHandler(() {
      isSpeaking = false;
      onComplete?.call();
    });

    _tts.setCancelHandler(() {
      isSpeaking = false;
      onComplete?.call();
    });

    _tts.setErrorHandler((_) {
      isSpeaking = false;
      onError?.call();
    });
  }

  Future<void> speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
  }
}
