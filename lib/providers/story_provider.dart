import 'package:flutter/foundation.dart';
import '../models/quiz_model.dart';
import '../services/tts_service.dart';

enum StoryState {
  idle,
  loading,
  speaking,
  quizVisible,
  success,
  error,
}

class StoryProvider extends ChangeNotifier {
  StoryProvider() {
    _quiz = QuizModel.fromJson(quizJsonPayload);
  }

  final TtsService _ttsService = TtsService();

  StoryState _state = StoryState.idle;
  StoryState get state => _state;

  late QuizModel _quiz;
  QuizModel get quiz => _quiz;

  String? _selectedAnswer;
  String? get selectedAnswer => _selectedAnswer;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool get isAnswerWrong =>
      _selectedAnswer != null && _selectedAnswer != _quiz.answer;

  bool get isAnswerCorrect =>
      _selectedAnswer != null && _selectedAnswer == _quiz.answer;

  bool get canResume => _ttsService.canResume;
  bool _userStopped = false;
  bool _shouldResume = false;

  static const String storyText =
      'Once upon a time, a clever little robot named Pip '
      'lost his shiny blue gear in the Whispering Woods...';

  Future<void> readStory() async {
    if (_state == StoryState.speaking || _state == StoryState.loading) return;

    _userStopped = false;
    _setState(StoryState.loading);

    await _ttsService.speak(
      fullText: storyText,
      resume: _shouldResume,
      onComplete: _onNarrationComplete,
      onCancel: _onNarrationCancelled,
      onError: _onNarrationError,
    );

    if (_state == StoryState.loading) {
      _setState(StoryState.speaking);
    }
  }

  Future<void> pauseNarration() async {
    _userStopped = true;
    _shouldResume = true;
    _ttsService.commitResumePoint();
    await _ttsService.stop();
    if (_state != StoryState.idle) {
      _setState(StoryState.idle);
    }
  }

  Future<void> skipToQuiz() async {
    _userStopped = true;
    _shouldResume = false;
    _ttsService.resetProgress();
    await _ttsService.stop();
    _setState(StoryState.quizVisible);
  }

  void selectAnswer(String answer) {
    if (_state != StoryState.quizVisible) return;
    _selectedAnswer = answer;
    if (answer == _quiz.answer) {
      _setState(StoryState.success);
    } else {
      notifyListeners();
    }
  }

  void retryAnswer() {
    _selectedAnswer = null;
    notifyListeners();
  }

  void reset() {
    _userStopped = true;
    _shouldResume = false;
    _ttsService.resetProgress();
    _ttsService.stop();
    _selectedAnswer = null;
    _errorMessage = null;
    _setState(StoryState.idle);
  }

  void _onNarrationComplete() {
    if (_userStopped) return;
    _shouldResume = false;
    _ttsService.resetProgress();
    _setState(StoryState.quizVisible);
  }

  void _onNarrationCancelled() {
    if (_userStopped) {
      if (_state == StoryState.speaking || _state == StoryState.loading) {
        _setState(StoryState.idle);
      }
    } else {
      _shouldResume = true;
      _setState(StoryState.idle);
    }
  }

  void _onNarrationError(String message) {
    _errorMessage = message;
    _setState(StoryState.error);
  }

  void _setState(StoryState s) {
    _state = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _ttsService.dispose();
    super.dispose();
  }
}