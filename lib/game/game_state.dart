// lib/game/game_state.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../utils/preferences.dart';
import '../utils/audio_manager.dart';

/// LilyLeap is peg solitaire on a pond. A frog jumps OVER an adjacent frog
/// onto an empty lily pad two cells away in a straight line; the jumped
/// frog splashes away. Leave exactly ONE frog to win.
///
/// Levels are generated in REVERSE: start with one frog and apply reverse
/// jumps (frog at C with empties at B=C-d and A=C-2d hops back to A,
/// restoring a frog at B). Replaying the sequence forward solves the level,
/// so every pond is guaranteed solvable down to a single frog.
///
/// Stars reward clean play: every solution uses the same number of jumps,
/// so mastery is measured by how few UNDOs you needed.
class GameState extends ChangeNotifier {
  int currentLevelIndex = 0;
  late int size;
  late String difficulty;
  late Set<int> pads;   // lily pad cells
  late Set<int> frogs;  // occupied pads
  late Set<int> _initialFrogs;
  int? selected;
  int jumps = 0;
  int undosUsed = 0;
  bool isComplete = false;
  bool isStuck = false;
  int stars = 0;
  bool initialized = false;
  final List<Set<int>> _undo = [];

  int get frogCount => frogs.length;
  bool get canUndo => _undo.isNotEmpty && !isComplete;

  void loadLevel(int index) {
    currentLevelIndex = index;
    int reverseJumps;
    if (index < 50) {
      size = 5;
      difficulty = 'Easy';
      reverseJumps = 4 + index ~/ 13; // 5-7 frogs
    } else if (index < 100) {
      size = 6;
      difficulty = 'Medium';
      reverseJumps = 7 + (index - 50) ~/ 13; // 8-10 frogs
    } else {
      size = 7;
      difficulty = 'Hard';
      reverseJumps = 11 + (index - 100) ~/ 10; // 12-15 frogs
    }

    final rng = Random(index * 7993 + index * 17 + 5);
    _generate(reverseJumps, rng);

    _initialFrogs = Set<int>.from(frogs);
    selected = null;
    jumps = 0;
    undosUsed = 0;
    isComplete = false;
    isStuck = false;
    stars = 0;
    _undo.clear();
    initialized = true;
    notifyListeners();
  }

  void _generate(int n, Random rng) {
    for (int attempt = 0; attempt < 200; attempt++) {
      final sub = Random(rng.nextInt(1 << 31));
      final startR = 1 + sub.nextInt(size - 2);
      final startC = 1 + sub.nextInt(size - 2);
      final start = startR * size + startC;
      final p = <int>{start};
      final used = <int>{start};
      bool ok = true;

      for (int k = 0; k < n; k++) {
        final options = <List<int>>[]; // [C, B, A]
        for (final cell in p) {
          final r = cell ~/ size, c = cell % size;
          for (final d in const [
            [1, 0],
            [-1, 0],
            [0, 1],
            [0, -1]
          ]) {
            final br = r - d[0], bc = c - d[1];
            final ar = r - 2 * d[0], ac = c - 2 * d[1];
            if (ar < 0 || ac < 0 || ar >= size || ac >= size) continue;
            final b = br * size + bc, a = ar * size + ac;
            if (!p.contains(b) && !p.contains(a)) {
              options.add([cell, b, a]);
            }
          }
        }
        if (options.isEmpty) {
          ok = false;
          break;
        }
        final mv = options[sub.nextInt(options.length)];
        p.remove(mv[0]);
        p.add(mv[1]);
        p.add(mv[2]);
        used.addAll(mv);
      }

      if (ok) {
        pads = used;
        frogs = p;
        return;
      }
    }
    // Practically unreachable fallback: 3-pad line
    final mid = (size ~/ 2) * size + 1;
    pads = {mid, mid + 1, mid + 2};
    frogs = {mid, mid + 1};
  }

  /// All legal landing pads for the frog at [from].
  List<int> legalTargets(int from) {
    final out = <int>[];
    final r = from ~/ size, c = from % size;
    for (final d in const [
      [1, 0],
      [-1, 0],
      [0, 1],
      [0, -1]
    ]) {
      final br = r + d[0], bc = c + d[1];
      final ar = r + 2 * d[0], ac = c + 2 * d[1];
      if (ar < 0 || ac < 0 || ar >= size || ac >= size) continue;
      final b = br * size + bc, a = ar * size + ac;
      if (pads.contains(a) &&
          frogs.contains(b) &&
          !frogs.contains(a)) {
        out.add(a);
      }
    }
    return out;
  }

  bool get anyMoves => frogs.any((f) => legalTargets(f).isNotEmpty);

  void tapCell(int cell) {
    if (isComplete) return;
    if (frogs.contains(cell)) {
      selected = selected == cell ? null : cell;
      notifyListeners();
      return;
    }
    final from = selected;
    if (from != null && legalTargets(from).contains(cell)) {
      _jump(from, cell);
    }
    notifyListeners();
  }

  void _jump(int from, int to) {
    _undo.add(Set<int>.from(frogs));
    if (_undo.length > 200) _undo.removeAt(0);
    final mid = (from + to) ~/ 2;
    frogs
      ..remove(from)
      ..remove(mid)
      ..add(to);
    jumps++;
    selected = null;
    AudioManager.instance.playHop();

    if (frogs.length == 1) {
      isComplete = true;
      stars = _calcStars();
      AudioManager.instance.playComplete();
      Preferences.instance.saveLevelResult(currentLevelIndex, stars);
    } else if (!anyMoves) {
      isStuck = true;
    }
  }

  void undo() {
    if (!canUndo) return;
    frogs = _undo.removeLast();
    jumps--;
    undosUsed++;
    selected = null;
    isStuck = false;
    notifyListeners();
  }

  int _calcStars() {
    if (undosUsed == 0) return 3;
    if (undosUsed <= 4) return 2;
    return 1;
  }

  void restartLevel() {
    frogs = Set<int>.from(_initialFrogs);
    selected = null;
    jumps = 0;
    undosUsed = 0;
    isComplete = false;
    isStuck = false;
    stars = 0;
    _undo.clear();
    notifyListeners();
  }

  void nextLevel() {
    if (currentLevelIndex < 149) loadLevel(currentLevelIndex + 1);
  }
}
