import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme.dart';

/// Mini Radial Stock Ring untuk Hero Card Home (#B1)
class RadialStockRing extends StatelessWidget {
  final int grams;
  final int maxGrams;

  const RadialStockRing({super.key, required this.grams, this.maxGrams = 100});

  @override
  Widget build(BuildContext context) {
    final pct = (grams / maxGrams).clamp(0.0, 1.0);
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(48, 48),
            painter: _RingPainter(progress: pct),
          ),
          Text(
            '${grams}g',
            style: BrewTheme.mono(size: 10, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 5) / 2;
    final trackPaint = Paint()
      ..color = const Color(0xFF222634)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final activePaint = Paint()
      ..color = BrewTheme.accentOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.progress != progress;
}

/// Circular Gauge Arc untuk Timer Seduh (#B4)
class CircularTimerGauge extends StatelessWidget {
  final int seconds;
  final int targetSeconds;
  final String stageLabel;

  const CircularTimerGauge({
    super.key,
    required this.seconds,
    this.targetSeconds = 180,
    required this.stageLabel,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (seconds / targetSeconds).clamp(0.0, 1.0);
    final mm = (seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (seconds % 60).toString().padLeft(2, '0');

    return SizedBox(
      width: 210,
      height: 185,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(210, 185),
            painter: _GaugeArcPainter(progress: progress),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'TOTAL WAKTU',
                  style: BrewTheme.mono(size: 9, color: BrewTheme.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  '$mm:$ss',
                  style: BrewTheme.mono(size: 36, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  stageLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: BrewTheme.accentOrange,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 6,
            left: 18,
            child: Text('00:00', style: BrewTheme.mono(size: 10)),
          ),
          Positioned(
            bottom: 6,
            right: 18,
            child: Text('03:00', style: BrewTheme.mono(size: 10)),
          ),
        ],
      ),
    );
  }
}

class _GaugeArcPainter extends CustomPainter {
  final double progress;
  _GaugeArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.56);
    const radius = 78.0;
    const startAngle = math.pi * 0.75; // 135 deg
    const sweepTotal = math.pi * 1.5; // 270 deg

    final trackPaint = Paint()
      ..color = const Color(0xFF222634)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;
    final activePaint = Paint()
      ..color = BrewTheme.accentOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, startAngle, sweepTotal, false, trackPaint);
    canvas.drawArc(rect, startAngle, sweepTotal * progress, false, activePaint);

    // Knob dot at end of arc
    final angle = startAngle + sweepTotal * progress;
    final knob = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    canvas.drawCircle(knob, 7, Paint()..color = BrewTheme.accentOrange);
    canvas.drawCircle(
      knob,
      7,
      Paint()
        ..color = BrewTheme.bgCanvas
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugeArcPainter old) => old.progress != progress;
}
