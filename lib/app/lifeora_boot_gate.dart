import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated Japanese-inspired opening screen for LIFEORA.
/// Wrap the existing HomeShell with LifeoraBootGate(child: HomeShell(...)).
class LifeoraBootGate extends StatefulWidget {
  const LifeoraBootGate({super.key, required this.child});
  final Widget child;

  @override
  State<LifeoraBootGate> createState() => _LifeoraBootGateState();
}

class _LifeoraBootGateState extends State<LifeoraBootGate>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();
  late final AnimationController _petals = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    _petals.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          ignoring: !_showSplash,
          child: AnimatedOpacity(
            opacity: _showSplash ? 1 : 0,
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            child: _SplashScene(intro: _intro, petals: _petals),
          ),
        ),
      ],
    );
  }
}

class _SplashScene extends StatelessWidget {
  const _SplashScene({required this.intro, required this.petals});
  final AnimationController intro;
  final AnimationController petals;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return AnimatedBuilder(
      animation: Listenable.merge([intro, petals]),
      builder: (context, _) {
        final reveal = Curves.easeOutCubic.transform(intro.value);
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/japan_lake.png', fit: BoxFit.cover),
            Container(color: const Color(0x33101B3C)),
            CustomPaint(painter: _PetalPainter(progress: reduceMotion ? 0 : petals.value)),
            Align(
              alignment: const Alignment(0, -0.02),
              child: Opacity(
                opacity: reveal,
                child: Transform.translate(
                  offset: Offset(0, (1 - reveal) * 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white70, width: 1.2),
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                        child: const Icon(Icons.spa_rounded, color: Colors.white, size: 34),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'L I F E O R A',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          letterSpacing: 5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'Plan  •  Focus  •  Grow',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.92), fontSize: 13, letterSpacing: 1.1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 42,
              right: 42,
              bottom: 54,
              child: Column(
                children: [
                  const Text('A better you, one day at a time ♡', style: TextStyle(color: Colors.white, fontSize: 13)),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      minHeight: 4,
                      value: reduceMotion ? 1 : intro.value,
                      backgroundColor: Colors.white.withValues(alpha: 0.28),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFFD9E5)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('Preparing your peaceful space…', style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 11)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PetalPainter extends CustomPainter {
  const _PetalPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFFFD5E3).withValues(alpha: 0.78);
    for (var i = 0; i < 15; i++) {
      final x = ((i * 79.0 + math.sin(progress * math.pi * 2 + i) * 22) % size.width);
      final y = ((i * 97.0 + progress * size.height * 1.3) % size.height);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * math.pi * 2 + i);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 7, height: 4), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _PetalPainter oldDelegate) => oldDelegate.progress != progress;
}
