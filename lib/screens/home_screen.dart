// lib/screens/home_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/preferences.dart';
import 'level_select_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 5))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = Preferences.instance.getCompletedCount();
    final totalStars = Preferences.instance.getTotalStars();

    return Scaffold(
      backgroundColor: kBg,
      body: Stack(children: [
        AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _PondPainter(_ctrl.value),
          ),
        ),
        SafeArea(
          child: Column(children: [
            const Spacer(flex: 2),
            // hopping frog emblem
            AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) {
                final t = (_ctrl.value * 2) % 1.0;
                final hop = Curves.easeInOut.transform(
                    (t * 1.6).clamp(0.0, 1.0));
                final arc = sin(hop * pi) * 34;
                return SizedBox(
                  width: 220,
                  height: 96,
                  child: Stack(children: [
                    for (final dx in [20.0, 90.0, 160.0])
                      Positioned(
                        left: dx,
                        top: 58,
                        child: Container(
                          width: 44,
                          height: 22,
                          decoration: BoxDecoration(
                            color: kPad,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: kPadEdge, width: 1.5),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 22 + hop * 140,
                      top: 34 - arc,
                      child: _frogIcon(38),
                    ),
                  ]),
                );
              },
            ),
            const SizedBox(height: 18),
            Text('LILYLEAP',
                style: techno(44,
                    color: kAccent, weight: FontWeight.w900, letterSpacing: 8)),
            const SizedBox(height: 8),
            Text('HOP  ·  SPLASH  ·  LAST FROG STANDING',
                style: techno(11, color: kTextDim, letterSpacing: 3.5)),
            const SizedBox(height: 28),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _chip(Icons.check_circle_outline, '$completed / $kTotalLevels',
                  kEasyColor),
              const SizedBox(width: 14),
              _chip(Icons.star, '$totalStars', kStarOn),
            ]),
            const Spacer(flex: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 52),
              child: Column(children: [
                _btn('PLAY', Icons.play_arrow_rounded, true, () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const LevelSelectScreen()));
                }),
                const SizedBox(height: 14),
                _btn('SETTINGS', Icons.tune_rounded, false, () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const SettingsScreen()));
                }),
              ]),
            ),
            const SizedBox(height: 56),
          ]),
        ),
      ]),
    );
  }

  Widget _frogIcon(double s) => SizedBox(
        width: s,
        height: s,
        child: Stack(alignment: Alignment.center, children: [
          Container(
            width: s,
            height: s * 0.8,
            decoration: BoxDecoration(
              color: kFrog,
              borderRadius: BorderRadius.circular(s / 2),
              boxShadow: [
                BoxShadow(color: kFrog.withOpacity(0.45), blurRadius: 14)
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: s * 0.12,
            child: _eye(s * 0.30),
          ),
          Positioned(
            top: 0,
            right: s * 0.12,
            child: _eye(s * 0.30),
          ),
        ]),
      );

  Widget _eye(double s) => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: kFrogDark, width: 1.5),
        ),
        child: Center(
          child: Container(
            width: s * 0.4,
            height: s * 0.4,
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: Color(0xFF143018)),
          ),
        ),
      );

  Widget _chip(IconData icon, String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kBorder),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(label, style: techno(13)),
        ]),
      );

  Widget _btn(String label, IconData icon, bool primary, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: primary
                ? const LinearGradient(
                    colors: [Color(0xFF3D9A2E), Color(0xFF58C243)])
                : null,
            color: primary ? null : kSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: primary ? kAccent.withOpacity(0.7) : kBorder,
                width: primary ? 1.5 : 1),
            boxShadow: primary
                ? [BoxShadow(color: kAccent.withOpacity(0.3), blurRadius: 22)]
                : null,
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: primary ? kBg : kTextDim, size: 20),
            const SizedBox(width: 10),
            Text(label,
                style: techno(15,
                    color: primary ? kBg : kTextDim, letterSpacing: 3)),
          ]),
        ),
      );
}

/// Moonlit ripples + drifting fireflies
class _PondPainter extends CustomPainter {
  final double t;
  _PondPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(29);
    // expanding ripple rings
    for (int k = 0; k < 4; k++) {
      final phase = ((t + k / 4) % 1.0);
      final o = Offset(size.width * (0.2 + 0.2 * k),
          size.height * (0.25 + 0.16 * ((k * 2) % 3)));
      canvas.drawCircle(
          o,
          phase * 60,
          Paint()
            ..color = kBorder.withOpacity(0.35 * (1 - phase))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4);
    }
    // fireflies
    for (int i = 0; i < 22; i++) {
      final x = rng.nextDouble() * size.width +
          sin(t * 2 * pi + i * 1.3) * 20;
      final y = rng.nextDouble() * size.height +
          cos(t * 2 * pi * 0.7 + i) * 14;
      final tw = 0.4 + 0.6 * ((sin(t * 2 * pi * 2 + i * 2) + 1) / 2);
      canvas.drawCircle(Offset(x, y), 1.6,
          Paint()..color = const Color(0xFFFFE082).withOpacity(0.30 * tw));
    }
  }

  @override
  bool shouldRepaint(_PondPainter o) => o.t != t;
}
