import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/story_provider.dart';

class AiBuddyWidget extends StatefulWidget {
  final StoryState state;
  const AiBuddyWidget({super.key, required this.state});

  @override
  State<AiBuddyWidget> createState() => _AiBuddyWidgetState();
}

class _AiBuddyWidgetState extends State<AiBuddyWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    // Gentle floating loop — feels alive without being distracting
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -6, end: 6).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  Color get _bodyColor {
    switch (widget.state) {
      case StoryState.speaking:
        return const Color(0xFF6C63FF);
      case StoryState.success:
        return const Color(0xFF00C896);
      case StoryState.error:
        return const Color(0xFFFF6B6B);
      default:
        return const Color(0xFF4A90E2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatAnim,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnim.value),
          child: child,
        );
      },
      child: SizedBox(
        width: 130,
        height: 140,
        child: CustomPaint(
          painter: _RobotPainter(
            bodyColor: _bodyColor,
            isSpeaking: widget.state == StoryState.speaking,
            isHappy: widget.state == StoryState.success,
          ),
        ),
      )
          .animate(target: widget.state == StoryState.success ? 1 : 0)
          .scale(
            begin: const Offset(1, 1),
            end: const Offset(1.15, 1.15),
            duration: 300.ms,
            curve: Curves.elasticOut,
          ),
    );
  }
}

class _RobotPainter extends CustomPainter {
  final Color bodyColor;
  final bool isSpeaking;
  final bool isHappy;

  const _RobotPainter({
    required this.bodyColor,
    required this.isSpeaking,
    required this.isHappy,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    final w = size.width;
    final h = size.height;

    // ── Antenna ──
    paint.color = bodyColor.withOpacity(0.8);
    paint.strokeWidth = 3;
    paint.style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.5, h * 0.04), Offset(w * 0.5, h * 0.18), paint);
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.04), 5, paint
      ..color = isSpeaking ? Colors.yellowAccent : Colors.white
      ..style = PaintingStyle.fill);

    // ── Head ──
    paint.color = bodyColor;
    final headRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.16, w * 0.64, h * 0.3),
      const Radius.circular(18),
    );
    canvas.drawRRect(headRect, paint);

    // Head highlight
    paint.color = Colors.white.withOpacity(0.2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.18, w * 0.56, h * 0.1),
        const Radius.circular(10),
      ),
      paint,
    );

    // ── Eyes ──
    _drawEye(canvas, Offset(w * 0.35, h * 0.285), isSpeaking);
    _drawEye(canvas, Offset(w * 0.65, h * 0.285), isSpeaking);

    // ── Mouth ──
    final mouthPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (isHappy) {
      // Big happy smile
      final path = Path()
        ..moveTo(w * 0.35, h * 0.39)
        ..quadraticBezierTo(w * 0.5, h * 0.47, w * 0.65, h * 0.39);
      canvas.drawPath(path, mouthPaint);
    } else if (isSpeaking) {
      // Animated talking mouth (oval)
      paint.color = Colors.white.withOpacity(0.9);
      paint.style = PaintingStyle.fill;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.5, h * 0.41), width: 20, height: 12),
        paint,
      );
    } else {
      // Neutral smile
      final path = Path()
        ..moveTo(w * 0.38, h * 0.40)
        ..quadraticBezierTo(w * 0.5, h * 0.45, w * 0.62, h * 0.40);
      canvas.drawPath(path, mouthPaint);
    }

    // ── Neck ──
    paint.color = bodyColor.withOpacity(0.7);
    paint.style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(w * 0.43, h * 0.46, w * 0.14, h * 0.06), paint);

    // ── Body ──
    paint.color = bodyColor;
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.52, w * 0.8, h * 0.34),
      const Radius.circular(20),
    );
    canvas.drawRRect(bodyRect, paint);

    // Chest panel
    paint.color = Colors.white.withOpacity(0.15);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.56, w * 0.44, h * 0.22),
        const Radius.circular(10),
      ),
      paint,
    );

    // Chest light
    paint.color = isSpeaking ? Colors.yellowAccent : Colors.lightBlueAccent;
    canvas.drawCircle(Offset(w * 0.5, h * 0.665), 8, paint);

    // ── Arms ──
    paint.color = bodyColor.withOpacity(0.85);
    // Left arm
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.0, h * 0.54, w * 0.12, h * 0.24),
        const Radius.circular(8),
      ),
      paint,
    );
    // Right arm
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.88, h * 0.54, w * 0.12, h * 0.24),
        const Radius.circular(8),
      ),
      paint,
    );

    // ── Legs ──
    // Left leg
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.84, w * 0.22, h * 0.14),
        const Radius.circular(8),
      ),
      paint,
    );
    // Right leg
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.56, h * 0.84, w * 0.22, h * 0.14),
        const Radius.circular(8),
      ),
      paint,
    );
  }

  void _drawEye(Canvas canvas, Offset center, bool isSpeaking) {
    // White sclera
    canvas.drawCircle(center, 10, Paint()..color = Colors.white);
    // Pupil
    canvas.drawCircle(
      center + Offset(0, isSpeaking ? -1 : 0),
      6,
      Paint()..color = const Color(0xFF1A1A2E),
    );
    // Shine
    canvas.drawCircle(
      center + const Offset(-2, -3),
      2.5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_RobotPainter old) =>
      old.bodyColor != bodyColor ||
      old.isSpeaking != isSpeaking ||
      old.isHappy != isHappy;
}
