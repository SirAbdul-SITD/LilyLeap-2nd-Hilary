// lib/game/board_painter.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'game_state.dart';
import '../utils/constants.dart';

/// Paints the pond: water ripples, lily pads, frogs, and jump targets.
class BoardPainter extends CustomPainter {
  final GameState st;
  BoardPainter(this.st);

  @override
  void paint(Canvas canvas, Size size) {
    final s = st.size;
    final cell = size.width / s;

    // water with faint ripple rings
    canvas.drawRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(14)),
        Paint()..color = kWater);
    final rng = Random(st.currentLevelIndex);
    final rp = Paint()
      ..color = kBorder.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (int i = 0; i < 6; i++) {
      final o = Offset(rng.nextDouble() * size.width,
          rng.nextDouble() * size.height);
      canvas.drawCircle(o, 8 + rng.nextDouble() * 16, rp);
    }

    final targets =
        st.selected != null ? st.legalTargets(st.selected!) : const <int>[];

    for (final pad in st.pads) {
      final r = pad ~/ s, c = pad % s;
      final center = Offset(c * cell + cell / 2, r * cell + cell / 2);
      _lilyPad(canvas, center, cell, rng,
          highlight: targets.contains(pad));
    }
    for (final frog in st.frogs) {
      final r = frog ~/ s, c = frog % s;
      final center = Offset(c * cell + cell / 2, r * cell + cell / 2);
      _frog(canvas, center, cell, selected: st.selected == frog);
    }
  }

  void _lilyPad(Canvas canvas, Offset c, double cell, Random rng,
      {required bool highlight}) {
    final r = cell * 0.42;
    if (highlight) {
      canvas.drawCircle(
          c,
          r * 1.18,
          Paint()
            ..color = kTarget.withOpacity(0.45)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    }
    // pad with a notch wedge
    canvas.drawCircle(c, r, Paint()..color = kPad);
    final notch = Path()
      ..moveTo(c.dx, c.dy)
      ..lineTo(c.dx + r * 1.05, c.dy - r * 0.30)
      ..lineTo(c.dx + r * 1.05, c.dy + r * 0.30)
      ..close();
    canvas.drawPath(notch, Paint()..color = kWater);
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = highlight ? kTarget : kPadEdge
          ..style = PaintingStyle.stroke
          ..strokeWidth = highlight ? 2.4 : 1.6);
    // vein lines
    final vp = Paint()
      ..color = kPadDark
      ..strokeWidth = 1.2;
    for (final a in [2.4, 3.4, 4.4]) {
      canvas.drawLine(
          c, c + Offset(cos(a), sin(a)) * r * 0.8, vp);
    }
  }

  void _frog(Canvas canvas, Offset c, double cell, {required bool selected}) {
    final r = cell * 0.27;
    if (selected) {
      canvas.drawCircle(
          c,
          r * 1.6,
          Paint()
            ..color = kFrog.withOpacity(0.45)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    }
    // back legs
    final lp = Paint()..color = kFrogDark;
    canvas.drawOval(
        Rect.fromCenter(
            center: c + Offset(-r * 1.05, r * 0.5),
            width: r * 0.9,
            height: r * 0.62),
        lp);
    canvas.drawOval(
        Rect.fromCenter(
            center: c + Offset(r * 1.05, r * 0.5),
            width: r * 0.9,
            height: r * 0.62),
        lp);
    // body
    canvas.drawOval(
        Rect.fromCenter(center: c + Offset(0, r * 0.15),
            width: r * 2.0, height: r * 1.7),
        Paint()..color = kFrog);
    // belly
    canvas.drawOval(
        Rect.fromCenter(center: c + Offset(0, r * 0.45),
            width: r * 1.1, height: r * 0.8),
        Paint()..color = kFrogBelly.withOpacity(0.8));
    // eyes
    for (final sx in [-1, 1]) {
      final eye = c + Offset(sx * r * 0.55, -r * 0.72);
      canvas.drawCircle(eye, r * 0.36, Paint()..color = kFrog);
      canvas.drawCircle(eye, r * 0.36,
          Paint()
            ..color = kFrogDark
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
      canvas.drawCircle(eye, r * 0.18, Paint()..color = Colors.white);
      canvas.drawCircle(
          eye + Offset(0, r * 0.03), r * 0.09,
          Paint()..color = const Color(0xFF143018));
    }
  }

  @override
  bool shouldRepaint(BoardPainter old) => true;
}
