import 'package:flutter/material.dart';

import '../l10n/bookings_copy.dart';
import '../l10n/cangur_copy.dart';
import '../l10n/chat_copy.dart';
import '../l10n/profile_copy.dart';
import '../models/models.dart';
import '../widgets/mc_widgets.dart';
import 'cangur_chat_screen.dart';

class CangurFamilyScreen extends StatefulWidget {
  const CangurFamilyScreen({required this.booking, super.key});

  final Booking booking;

  @override
  State<CangurFamilyScreen> createState() => _CangurFamilyScreenState();
}

class _CangurFamilyScreenState extends State<CangurFamilyScreen> {
  AppUser? _family;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final family = await AppScope.of(context).familyAccount(widget.booking.padreId);
    if (!mounted) return;
    setState(() {
      _family = family;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final colors = _Look.of(context);
    final perfil = _family?.perfil ?? const <String, dynamic>{};
    final title = _familyTitle(lang, _text(perfil['apellidoFamilia']), widget.booking.padreNombre);
    final zone = _first([_text(perfil['parroquia']), widget.booking.direccionServicio, _family?.direccion ?? '']);
    final kids = _kids(perfil['infants']);
    final allergies = [for (final kid in kids) if (kid.allergy.isNotEmpty) kid];
    final consent = _text(perfil['consentimentImatge']);
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                    children: [
                      Row(
                        children: [
                          _Back(colors: colors),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(999)),
                            child: Text(_role(lang).toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.4, color: colors.mentaD)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: colors.menta, borderRadius: BorderRadius.circular(18)),
                            child: Text(_initial(title), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 24, color: colors.ink)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 22, height: 1.1, color: colors.ink)),
                                const SizedBox(height: 4),
                                Text(_subtitle(lang, zone), style: TextStyle(fontFamily: 'Nunito', fontSize: 13.5, color: colors.text2)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (_loading) ...[
                        const SizedBox(height: 18),
                        LinearProgressIndicator(color: colors.mentaD, backgroundColor: colors.line),
                      ],
                      if (allergies.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _Alert(text: allergies.map((kid) => '${kid.name.isEmpty ? cg(lang, 'kidsSection') : kid.name}: ${kid.allergy}').join('\n')),
                      ],
                      if (consent.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _Consent(colors: colors, lang: lang, value: consent),
                      ],
                      ..._section(colors, cg(lang, 'contactSection'), [
                        _row(colors, cg(lang, 'contactName'), _first([_text(perfil['nombreCompleto']), _family?.nombre ?? ''])),
                        _row(colors, cg(lang, 'relation'), _relation(lang, _text(perfil['parentiu']))),
                        _row(colors, cg(lang, 'phoneWa'), _first([_text(perfil['telefono']), _family?.telefono ?? ''])),
                        _row(colors, cg(lang, 'emergency'), _emergency(_family)),
                        _row(colors, cg(lang, 'homeLang'), _language(lang, _text(perfil['idiomaServicio']))),
                      ]),
                      ..._section(colors, cg(lang, 'homeSection'), [
                        _row(colors, cg(lang, 'address'), _first([_text(perfil['direccion']), _family?.direccion ?? '', widget.booking.direccionServicio])),
                        _row(colors, cg(lang, 'parish'), _text(perfil['parroquia'])),
                        _row(colors, cg(lang, 'petsHome'), _pets(lang, perfil)),
                      ]),
                      if (kids.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(cg(lang, 'kidsSection').toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.6, color: colors.text2)),
                        const SizedBox(height: 8),
                        for (var i = 0; i < kids.length; i++) _KidCard(colors: colors, lang: lang, kid: kids[i], tint: _tints[i % _tints.length]),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                  decoration: BoxDecoration(color: colors.bg, border: Border(top: BorderSide(color: colors.line))),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CangurChatScreen(openBooking: widget.booking))),
                      icon: const Icon(Icons.chat_bubble_outline, size: 18),
                      label: Text(cg(lang, 'openFamilyChat')),
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.mentaD,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        textStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _subtitle(AppLang lang, String zone) {
    final date = cg(lang, 'bookingOn', {'date': bookingDate(lang, widget.booking.fecha)});
    return zone.isEmpty ? date : '$date · $zone';
  }

  List<Widget> _section(_Look colors, String title, List<Widget?> rows) {
    final visible = rows.whereType<Widget>().toList();
    if (visible.isEmpty) return const [];
    return [
      const SizedBox(height: 18),
      Text(title.toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.6, color: colors.text2)),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line)),
        child: Column(children: visible),
      ),
    ];
  }

  Widget? _row(_Look colors, String label, String value) {
    if (value.trim().isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 132, child: Text(label, style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: colors.text2))),
          Expanded(child: Text(value, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 14, height: 1.35, color: colors.ink))),
        ],
      ),
    );
  }
}

class _Alert extends StatelessWidget {
  const _Alert({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final lang = AppScope.of(context).lang;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(color: const Color(0xFFFBECEB), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFEFC8C4))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, size: 18, color: Color(0xFFA85A52)),
          const SizedBox(width: 8),
          Expanded(child: Text('${cg(lang, 'allergyAlert')}: $text', style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 13.5, height: 1.4, color: Color(0xFFA85A52)))),
        ],
      ),
    );
  }
}

class _Consent extends StatelessWidget {
  const _Consent({required this.colors, required this.lang, required this.value});

  final _Look colors;
  final AppLang lang;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tone = _tone(value);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: colors.line)),
      child: Row(
        children: [
          Icon(tone.icon, size: 18, color: tone.ink),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cg(lang, 'consentTitle'), style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: colors.text2)),
                Text(tone.label, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 13.5, color: tone.ink)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _Tone _tone(String raw) {
    switch (raw) {
      case 'corporatiu':
        return _Tone(cx(lang, 'photoCorp'), Icons.verified_outlined, const Color(0xFF3C7A5E));
      case 'cap':
        return _Tone(cx(lang, 'photoNone'), Icons.no_photography_outlined, const Color(0xFFA85A52));
      default:
        return _Tone(cx(lang, 'photoChat'), Icons.photo_camera_outlined, const Color(0xFF9A7430));
    }
  }
}

class _KidCard extends StatelessWidget {
  const _KidCard({required this.colors, required this.lang, required this.kid, required this.tint});

  final _Look colors;
  final AppLang lang;
  final _Kid kid;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final age = kid.years;
    final bits = [if (age != null) cg(lang, 'kidYears', {'n': '$age'}), if (kid.school.isNotEmpty) kid.school];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: tint, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(kid.name.isEmpty ? '—' : kid.name, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 16, color: colors.ink))),
            ],
          ),
          if (bits.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(bits.join(' · '), style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: colors.text2)),
          ],
          if (kid.about.isNotEmpty) _line(cg(lang, 'howIs'), kid.about),
          if (kid.routines.isNotEmpty) _line(cg(lang, 'routines'), kid.routines),
          if (kid.calm.isNotEmpty) _line(cg(lang, 'calms'), kid.calm),
          _line(cg(lang, 'health'), kid.allergy.isEmpty ? cg(lang, 'noAllergy') : kid.allergy),
        ],
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text.rich(TextSpan(children: [
        TextSpan(text: '$label  ', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 13, color: colors.ink)),
        TextSpan(text: value, style: TextStyle(fontFamily: 'Nunito', fontSize: 13, height: 1.4, color: colors.text)),
      ])),
    );
  }
}

class _Back extends StatelessWidget {
  const _Back({required this.colors});

  final _Look colors;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colors.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: colors.line)),
          child: Icon(Icons.chevron_left, color: colors.ink),
        ),
      ),
    );
  }
}

class _Kid {
  _Kid(Map<dynamic, dynamic> raw) : map = Map<String, dynamic>.from(raw);

  final Map<String, dynamic> map;

  String get name => _text(map['nombre'] ?? map['nom']);
  String get school => _text(map['escola']);
  String get about => _text(map['com']);
  String get calm => _text(map['calma']);
  String get allergy {
    final direct = _text(map['allergies']);
    if (direct.isNotEmpty) return direct;
    return map['allergia'] == true ? _text(map['notes']) : '';
  }

  String get routines {
    final parts = [_text(map['rutines']), _text(map['apats']), _text(map['son'])].where((part) => part.isNotEmpty);
    return parts.join(' · ');
  }

  int? get years {
    final birth = DateTime.tryParse(_text(map['naix']));
    if (birth == null) return null;
    final now = DateTime.now();
    var age = now.year - birth.year;
    if (now.month < birth.month || (now.month == birth.month && now.day < birth.day)) age--;
    return age < 0 ? 0 : age;
  }
}

class _Tone {
  const _Tone(this.label, this.icon, this.ink);
  final String label;
  final IconData icon;
  final Color ink;
}

class _Look {
  const _Look({required this.bg, required this.card, required this.ink, required this.text, required this.text2, required this.line, required this.menta, required this.mentaD, required this.menta15});

  final Color bg;
  final Color card;
  final Color ink;
  final Color text;
  final Color text2;
  final Color line;
  final Color menta;
  final Color mentaD;
  final Color menta15;

  static _Look of(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    if (dark) {
      return const _Look(bg: Color(0xFF181511), card: Color(0xFF221F1B), ink: Color(0xFFF7F3EE), text: Color(0xFFE7E1D8), text2: Color(0xFFA49D93), line: Color(0xFF3A342C), menta: Color(0xFF3E5248), mentaD: Color(0xFF8CA598), menta15: Color(0xFF2A3330));
    }
    return const _Look(bg: Color(0xFFFAF8F5), card: Colors.white, ink: Color(0xFF1A1A1A), text: Color(0xFF3A342C), text2: Color(0xFF6B6560), line: Color(0xFFE7E1D8), menta: Color(0xFFB3CFC4), mentaD: Color(0xFF8CA598), menta15: Color(0x1AB3CFC4));
  }
}

const _tints = [Color(0xFF8CA598), Color(0xFFC08457), Color(0xFF6E82A6), Color(0xFF9487B3)];

const _roles = ['Cangur', 'Cangur', 'Nanny', 'Nounou'];

String _role(AppLang lang) => _roles[lang.index];

String _text(Object? value) => value is String ? value.trim() : '';

String _first(List<String> values) {
  for (final value in values) {
    if (value.trim().isNotEmpty) return value.trim();
  }
  return '';
}

String _familyTitle(AppLang lang, String apellido, String fallback) {
  if (apellido.isEmpty) return fallback.trim().isEmpty ? '—' : fallback.trim();
  if (apellido.toLowerCase().startsWith('fam')) return apellido;
  return '${cg(lang, 'family')} $apellido';
}

String _initial(String title) {
  final parts = title.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
  if (parts.isEmpty) return '·';
  final word = parts.length > 1 && parts.first.toLowerCase().startsWith('fam') ? parts.last : parts.first;
  return word[0].toUpperCase();
}

String _relation(AppLang lang, String raw) {
  if (raw.isEmpty) return '';
  final key = 'rel${raw[0].toUpperCase()}${raw.substring(1)}';
  final label = pt(lang, key);
  return label == key ? raw : label;
}

String _language(AppLang lang, String code) {
  const names = {
    'ca': ['Català', 'Catalán', 'Catalan', 'Catalan'],
    'es': ['Castellà', 'Castellano', 'Spanish', 'Espagnol'],
    'en': ['Anglès', 'Inglés', 'English', 'Anglais'],
    'fr': ['Francès', 'Francés', 'French', 'Français'],
  };
  return names[code]?[lang.index] ?? code;
}

String _emergency(AppUser? family) {
  if (family == null) return '';
  final name = family.contactoEmergenciaNombre.trim();
  final phone = family.contactoEmergenciaTelefono.trim();
  if (name.isEmpty) return phone;
  if (phone.isEmpty) return name;
  return '$name · $phone';
}

String _pets(AppLang lang, Map<String, dynamic> perfil) {
  final detail = _text(perfil['animalesDetalle']);
  if (detail.isNotEmpty) return detail;
  if (perfil['animales'] == false) return cg(lang, 'noPets');
  return '';
}

List<_Kid> _kids(Object? raw) {
  if (raw is! List) return const [];
  return [
    for (final item in raw)
      if (item is Map) _Kid(item),
  ];
}
