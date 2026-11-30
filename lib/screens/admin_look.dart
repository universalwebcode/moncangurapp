import 'package:flutter/material.dart';

class AdminLook {
  const AdminLook({
    required this.bg,
    required this.card,
    required this.menta,
    required this.mentaD,
    required this.menta15,
    required this.ink,
    required this.brun,
    required this.text,
    required this.text2,
    required this.line,
    required this.shadow,
    required this.ok,
    required this.warn,
    required this.red,
  });

  final Color bg;
  final Color card;
  final Color menta;
  final Color mentaD;
  final Color menta15;
  final Color ink;
  final Color brun;
  final Color text;
  final Color text2;
  final Color line;
  final Color shadow;
  final Color ok;
  final Color warn;
  final Color red;

  static const light = AdminLook(
    bg: Color(0xFFFAF8F5),
    card: Color(0xFFFFFFFF),
    menta: Color(0xFFB3CFC4),
    mentaD: Color(0xFF8CA598),
    menta15: Color(0x26B3CFC4),
    ink: Color(0xFF1A1A1A),
    brun: Color(0xFFA98E7B),
    text: Color(0xFF5A5550),
    text2: Color(0xFF6B6560),
    line: Color(0x14000000),
    shadow: Color(0x0D000000),
    ok: Color(0xFF6F9E86),
    warn: Color(0xFFC08457),
    red: Color(0xFFC0705F),
  );

  static const dark = AdminLook(
    bg: Color(0xFF181511),
    card: Color(0xFF221F1B),
    menta: Color(0xFFB3CFC4),
    mentaD: Color(0xFF8CA598),
    menta15: Color(0x1FB3CFC4),
    ink: Color(0xFFF7F3EE),
    brun: Color(0xFFA98E7B),
    text: Color(0xFFC9C3BA),
    text2: Color(0xFFA49D93),
    line: Color(0x1AFFFFFF),
    shadow: Color(0x66000000),
    ok: Color(0xFF6F9E86),
    warn: Color(0xFFC08457),
    red: Color(0xFFC0705F),
  );

  static AdminLook of(BuildContext context) {
    return MediaQuery.platformBrightnessOf(context) == Brightness.dark ? dark : light;
  }
}

class AdminBack extends StatelessWidget {
  const AdminBack({required this.colors, required this.onTap, super.key});

  final AdminLook colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.menta15,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(width: 40, height: 40, child: Icon(Icons.chevron_left, color: colors.ink)),
      ),
    );
  }
}

class AdminPill extends StatelessWidget {
  const AdminPill({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AdminLook.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(color: colors.brun, borderRadius: BorderRadius.circular(999)),
      child: const Text('ADMIN', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.4, color: Colors.white)),
    );
  }
}
