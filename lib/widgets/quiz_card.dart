import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vibration/vibration.dart';
import '../models/quiz_model.dart';

class QuizCard extends StatefulWidget {
  final QuizModel quiz;
  final String? selectedAnswer;
  final ValueChanged<String> onAnswerSelected;

  const QuizCard({
    super.key,
    required this.quiz,
    required this.selectedAnswer,
    required this.onAnswerSelected,
  });

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnim;
  bool _shakeTrigger = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.linear));
  }

  @override
  void didUpdateWidget(QuizCard old) {
    super.didUpdateWidget(old);
    // Detect a wrong answer being selected — trigger shake + haptic
    final wasWrong = old.selectedAnswer != null &&
        old.selectedAnswer != old.quiz.answer;
    final isWrong = widget.selectedAnswer != null &&
        widget.selectedAnswer != widget.quiz.answer;

    if (isWrong && widget.selectedAnswer != old.selectedAnswer) {
      _triggerShake();
    }
    if (!isWrong && wasWrong) {
      _shakeController.reset();
    }
  }

  Future<void> _triggerShake() async {
    _shakeController.reset();
    _shakeController.forward();

    try {
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (hasVibrator) {
        Vibration.vibrate(pattern: [0, 80, 60, 80], intensities: [0, 200, 0, 200]);
      } else {
        HapticFeedback.mediumImpact();
      }
    } catch (_) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  bool get _isWrongAnswer =>
      widget.selectedAnswer != null &&
      widget.selectedAnswer != widget.quiz.answer;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnim,
      builder: (context, child) => Transform.translate(
        offset: Offset(_shakeAnim.value, 0),
        child: child,
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x206C63FF),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quiz label
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B9D), Color(0xFFFF8E53)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.quiz, color: Colors.white, size: 14),
                    SizedBox(width: 5),
                    Text(
                      'Quiz Time! 🤔',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Text(
                widget.quiz.question,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A1A2E),
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 6),

              if (_isWrongAnswer)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 8),
                  child: Text(
                    'Oops! Try again! 💪',
                    style: TextStyle(
                      color: Colors.red.shade400,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(duration: 200.ms)
                    .shakeX(amount: 2, duration: 300.ms),

              const SizedBox(height: 14),

              ...widget.quiz.options.asMap().entries.map((entry) {
                final index = entry.key;
                final option = entry.value;
                return _OptionButton(
                  label: option,
                  index: index,
                  selectedAnswer: widget.selectedAnswer,
                  correctAnswer: widget.quiz.answer,
                  onTap: () => widget.onAnswerSelected(option),
                );
              }),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.15, end: 0, duration: 500.ms, curve: Curves.easeOut);
  }
}

class _OptionButton extends StatelessWidget {
  final String label;
  final int index;
  final String? selectedAnswer;
  final String correctAnswer;
  final VoidCallback onTap;

  const _OptionButton({
    required this.label,
    required this.index,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.onTap,
  });

  static const _optionLabels = ['A', 'B', 'C', 'D', 'E'];
  static const _optionColors = [
    Color(0xFF6C63FF),
    Color(0xFFFF6B9D),
    Color(0xFF00C896),
    Color(0xFFFF8E53),
    Color(0xFF4A90E2),
  ];

  bool get _isSelected => selectedAnswer == label;
  bool get _isCorrect => label == correctAnswer;
  bool get _isWrong => _isSelected && !_isCorrect;
  bool get _answered => selectedAnswer != null;

  Color get _buttonColor {
    if (_isWrong) return Colors.red.shade400;
    if (_isSelected && _isCorrect) return const Color(0xFF00C896);
    return _optionColors[index % _optionColors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _answered && !_isWrong ? null : onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: _isSelected
                  ? _buttonColor
                  : _buttonColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _isSelected
                    ? _buttonColor
                    : _buttonColor.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                // Option letter badge
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: _isSelected
                        ? Colors.white.withOpacity(0.25)
                        : _buttonColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _optionLabels[index % _optionLabels.length],
                    style: TextStyle(
                      color: _isSelected ? Colors.white : Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: _isSelected
                          ? Colors.white
                          : const Color(0xFF1A1A2E),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (_isSelected)
                  Icon(
                    _isCorrect ? Icons.check_circle : Icons.cancel,
                    color: Colors.white,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: 80 * index))
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.08, end: 0, duration: 300.ms, curve: Curves.easeOut);
  }
}
