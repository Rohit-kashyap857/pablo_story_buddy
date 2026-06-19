import 'package:flutter_tts/flutter_tts.dart';

typedef VoidCallback = void Function();

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;
  List<String> _words = [];
  int _currentWordIndex = 0;
  int _resumeWordIndex = 0;

  bool get canResume =>
      _resumeWordIndex > 0 && _resumeWordIndex < _words.length;

  void commitResumePoint() {
    _resumeWordIndex = _currentWordIndex;
  }

  void resetProgress() {
    _words = [];
    _currentWordIndex = 0;
    _resumeWordIndex = 0;
  }


  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.1);
      await _tts.setVolume(1.0);
      _isInitialized = true;
    } catch (_) {
      _isInitialized = true;
    }
  }

  Future<void> speak({
    required String fullText,
    required bool resume,
    required VoidCallback onComplete,
    required VoidCallback onCancel,
    required Function(String) onError,
  }) async {
    try {
      await initialize();

      if (!resume || _words.isEmpty) {
        _words = fullText.trim().split(RegExp(r'\s+'));
        _currentWordIndex = 0;
        _resumeWordIndex = 0;
      }

      final textToSpeak = _words.sublist(_resumeWordIndex).join(' ');
      final baseIndex = _resumeWordIndex;

      _tts.setProgressHandler((text, startOffset, endOffset, word) {
        final before = text.substring(0, startOffset);
        final countBefore = before.isEmpty
            ? 0
            : before.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
        _currentWordIndex = (baseIndex + countBefore).clamp(0, _words.length - 1);
      });

      _tts.setCompletionHandler(() {
        _currentWordIndex = 0;
        _resumeWordIndex = 0;
        onComplete();
      });

      _tts.setCancelHandler(onCancel);
      _tts.setErrorHandler((msg) => onError(msg.toString()));

      final result = await _tts.speak(textToSpeak);
      if (result != 1) {
        onError('TTS engine failed to start. Please try again.');
      }
    } catch (e) {
      onError('Could not read the story: $e');
    }
  }
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await stop();
  }
}