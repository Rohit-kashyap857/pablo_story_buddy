import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';
import '../widgets/ai_buddy_widget.dart';
import '../widgets/quiz_card.dart';
import '../widgets/story_card.dart';
import '../widgets/success_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF0EFFE), Color(0xFFE8F4FD), Color(0xFFF9F0FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Consumer<StoryProvider>(
            builder: (context, provider, _) {
              return Stack(
                children: [
                  const _BackgroundBlobs(),

                  CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: _Header(provider: provider)),
                      SliverToBoxAdapter(child: _BuddySection(state: provider.state)),
                      SliverToBoxAdapter(child: _ContentSection(provider: provider)),
                      const SliverToBoxAdapter(child: SizedBox(height: 40)),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}


class _Header extends StatelessWidget {
  final StoryProvider provider;
  const _Header({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Story Buddy 📚',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1A1A2E),
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Learn with Pip the Robot!',
                style: TextStyle(
                  fontSize: 13,
                  color: const Color(0xFF1A1A2E).withOpacity(0.55),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          _StateBadge(state: provider.state),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0);
  }
}

class _StateBadge extends StatelessWidget {
  final StoryState state;
  const _StateBadge({required this.state});

  String get _label {
    switch (state) {
      case StoryState.loading: return '⏳ Loading';
      case StoryState.speaking: return '🔊 Listening';
      case StoryState.quizVisible: return '🧠 Quiz';
      case StoryState.success: return '🌟 Perfect!';
      case StoryState.error: return '❌ Error';
      default: return '📖 Ready';
    }
  }

  Color get _color {
    switch (state) {
      case StoryState.loading: return const Color(0xFFFF8E53);
      case StoryState.speaking: return const Color(0xFF6C63FF);
      case StoryState.quizVisible: return const Color(0xFFFF6B9D);
      case StoryState.success: return const Color(0xFF00C896);
      case StoryState.error: return Colors.red;
      default: return const Color(0xFF4A90E2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.4)),
      ),
      child: Text(
        _label,
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _BuddySection extends StatelessWidget {
  final StoryState state;
  const _BuddySection({required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(child: AiBuddyWidget(state: state)),
    );
  }
}

class _ContentSection extends StatelessWidget {
  final StoryProvider provider;
  const _ContentSection({required this.provider});

  @override
  Widget build(BuildContext context) {
    final state = provider.state;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(anim),
          child: child,
        ),
      ),
      child: switch (state) {
        StoryState.success => KeyedSubtree(
          key: const ValueKey('success'),
          child: SuccessWidget(onPlayAgain: provider.reset),
        ),
        StoryState.quizVisible => KeyedSubtree(
          key: const ValueKey('quiz'),
          child: Column(
            children: [
              StoryCard(state: state),
              const SizedBox(height: 16),
              QuizCard(
                quiz: provider.quiz,
                selectedAnswer: provider.selectedAnswer,
                onAnswerSelected: provider.selectAnswer,
              ),
              if (provider.isAnswerWrong)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: TextButton.icon(
                    onPressed: provider.retryAnswer,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Clear & Try Again'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF6C63FF),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
        ),
        StoryState.error => KeyedSubtree(
          key: const ValueKey('error'),
          child: _ErrorCard(
            message: provider.errorMessage ?? 'Something went wrong.',
            onRetry: provider.readStory,
            onDismiss: provider.reset,
          ),
        ),
        _ => KeyedSubtree(
          key: const ValueKey('story'),
          child: Column(
            children: [
              StoryCard(state: state),
              const SizedBox(height: 24),
              _ReadButton(state: state, canResume: provider.canResume),
            ],
          ),
        ),
      },
    );
  }
}


class _ReadButton extends StatelessWidget {
  final StoryState state;
  final bool canResume;
  const _ReadButton({required this.state, required this.canResume});

  bool get _isLoading  => state == StoryState.loading;
  bool get _isSpeaking => state == StoryState.speaking;

  IconData get _icon {
    if (_isLoading)  return Icons.hourglass_top;
    if (_isSpeaking) return Icons.pause_circle_filled;
    if (canResume)   return Icons.play_circle_outline;
    return Icons.play_circle_filled;
  }

  String get _label {
    if (_isLoading)  return 'Preparing...';
    if (_isSpeaking) return 'Pause';
    if (canResume)   return 'Resume Story';
    return 'Read Me a Story';
  }

  List<Color> get _gradientColors {
    if (_isSpeaking) return [const Color(0xFFFF8E53), const Color(0xFFFF6B6B)];
    if (canResume)   return [const Color(0xFF00C896), const Color(0xFF00B5AD)];
    return [const Color(0xFF6C63FF), const Color(0xFF4A90E2)];
  }

  Color get _shadowColor {
    if (_isSpeaking) return const Color(0xFFFF6B6B);
    if (canResume)   return const Color(0xFF00C896);
    return const Color(0xFF6C63FF);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<StoryProvider>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          GestureDetector(
            onTap: _isLoading
                ? null
                : _isSpeaking
                ? provider.pauseNarration
                : provider.readStory,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              height: 64,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: _gradientColors),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: _shadowColor.withOpacity(0.4),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isLoading)
                    const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  else
                    Icon(_icon, color: Colors.white, size: 26),
                  const SizedBox(width: 10),
                  Text(
                    _label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            )
                .animate(target: _isSpeaking ? 1 : 0)
                .scale(
              begin: const Offset(1, 1),
              end: const Offset(1.02, 1.02),
              duration: 600.ms,
              curve: Curves.easeInOut,
            ),
          ),

          if (!_isLoading) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: provider.skipToQuiz,
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFFF6B9D).withOpacity(0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B9D).withOpacity(0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.fast_forward_rounded,
                        color: Color(0xFFFF6B9D), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Skip to Quiz',
                      style: TextStyle(
                        color: Color(0xFFFF6B9D),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(duration: 300.ms, delay: 100.ms),
          ],
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms, delay: 400.ms)
        .slideY(begin: 0.1, end: 0, duration: 500.ms, curve: Curves.easeOut);
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  const _ErrorCard({
    required this.message,
    required this.onRetry,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.red.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text('😟', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 10),
          const Text(
            "Oops! Something went wrong",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1A1A2E),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDismiss,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey.shade600,
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Dismiss'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .shakeX(amount: 4, duration: 400.ms);
  }
}

class _BackgroundBlobs extends StatelessWidget {
  const _BackgroundBlobs();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      children: [
        Positioned(
          top: -60,
          right: -60,
          child: Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              color: Color(0x156C63FF),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          bottom: size.height * 0.3,
          left: -40,
          child: Container(
            width: 140,
            height: 140,
            decoration: const BoxDecoration(
              color: Color(0x10FF6B9D),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}