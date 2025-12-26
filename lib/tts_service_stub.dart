import 'dart:async';

class TtsService {
  bool isSpeaking = false;

  VoidCallback? onStart;
  VoidCallback? onComplete;
  VoidCallback? onError;

  Future<void> init() async {}

  Future<void> speak(String text) async {
    if (isSpeaking) return;
    isSpeaking = true;
    onStart?.call();
    await Future<void>.delayed(const Duration(milliseconds: 800));
    isSpeaking = false;
    onComplete?.call();
  }

  Future<void> stop() async {
    if (!isSpeaking) return;
    isSpeaking = false;
    onComplete?.call();
  }
}
