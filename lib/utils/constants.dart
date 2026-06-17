// lib/utils/constants.dart
import 'package:flutter/material.dart';

// ── LilyLeap palette: moonlit pond + lily greens + frog lime ────────────
const Color kBg          = Color(0xFF071F26);
const Color kWater       = Color(0xFF0A2A33);
const Color kSurface     = Color(0xFF0F3340);
const Color kBorder      = Color(0xFF1E5160);
const Color kAccent      = Color(0xFF7BE36B); // pond green
const Color kPad         = Color(0xFF2E8C4F);
const Color kPadEdge     = Color(0xFF57C26B);
const Color kPadDark     = Color(0xFF1C5A35);
const Color kFrog        = Color(0xFF8BE04A);
const Color kFrogDark    = Color(0xFF4F9426);
const Color kFrogBelly   = Color(0xFFD8F5B8);
const Color kLotus       = Color(0xFFFF7BAC);
const Color kTarget      = Color(0xFFFFE082); // legal-jump glow
const Color kTextPrimary = Color(0xFFEAF8EE);
const Color kTextDim     = Color(0xFF7BA3A8);

const Color kStarOn  = Color(0xFFFFD54F);
const Color kStarOff = Color(0xFF1A3F4A);

const Color kEasyColor   = Color(0xFF7BE36B);
const Color kMediumColor = Color(0xFF4FC3F7);
const Color kHardColor   = Color(0xFFFF7043);

const int kTotalLevels = 150;

TextStyle techno(double size,
        {Color color = kTextPrimary,
        FontWeight weight = FontWeight.bold,
        double letterSpacing = 1.5}) =>
    TextStyle(
        fontSize: size,
        color: color,
        fontWeight: weight,
        letterSpacing: letterSpacing);
