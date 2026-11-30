import 'package:flutter/material.dart';

import '../l10n/admin_copy.dart';
import '../l10n/chat_copy.dart';
import '../l10n/profile_copy.dart';
import '../models/models.dart';
import '../widgets/mc_widgets.dart';
import 'admin_attention_screen.dart';
import 'admin_look.dart';

class AdminFamiliesScreen extends StatefulWidget {
  const AdminFamiliesScreen({super.key});

  @override
  State<AdminFamiliesScreen> createState() => _AdminFamiliesScreenState();
}

class _AdminFamiliesScreenState extends State<AdminFamiliesScreen> {
  final _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppScope.of(context).refreshFamilies();
    });
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final colors = AdminLook.of(context);
    final families = _families(state);
    final query = _query.text.trim().toLowerCase();
    final shown = [
      for (final family in families)
        if (query.isEmpty || family.matches(query)) family,
    ];
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                _bar(context, colors, ad(lang, 'ourFamilies')),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    children: [
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: colors.line, width: 1.5), boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 8, offset: const Offset(0, 2))]),
                        child: Row(
                          children: [
                            Icon(Icons.search, size: 19, color: colors.text2),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _query,
                                onChanged: (_) => setState(() {}),
                                style: TextStyle(fontFamily: 'Nunito', fontSize: 15, color: colors.ink),
                                decoration: InputDecoration(border: InputBorder.none, hintText: ad(lang, 'searchFamilies'), hintStyle: TextStyle(fontFamily: 'Nunito', color: colors.text2)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(ad(lang, 'familyCount', {'n': '${shown.length}'}), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 12.5, color: colors.text2)),
                      const SizedBox(height: 11),
                      if (shown.isEmpty)
                        Padding(padding: const EdgeInsets.symmetric(vertical: 40), child: Text(ad(lang, 'noFamilies'), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontSize: 14, color: colors.text2)))
                      else
                        for (final family in shown) _tile(context, colors, lang, family),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, AdminLook colors, AppLang lang, _Family family) {
    final active = family.active;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminFamilyScreen(userId: family.user.id))),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line, width: 1.5), boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 8, offset: const Offset(0, 2))]),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(12)),
                  child: Text('#${family.number}', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 14, color: colors.mentaD)),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(family.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15.5, color: colors.ink)),
                      const SizedBox(height: 2),
                      Text('${family.zone} · ${family.childCount == 1 ? ad(lang, 'oneChild') : ad(lang, 'manyChildren', {'n': '${family.childCount}'})}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Nunito', fontSize: 12.5, color: colors.text2)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(color: (active ? colors.ok : colors.warn).withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
                  child: Text(ad(lang, active ? 'activeClient' : 'occasionalClient').toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 10.5, letterSpacing: 0.3, color: active ? colors.ok : colors.warn)),
                ),
                Icon(Icons.chevron_right, color: colors.text2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AdminFamilyScreen extends StatefulWidget {
  const AdminFamilyScreen({required this.userId, super.key});

  final String userId;

  @override
  State<AdminFamilyScreen> createState() => _AdminFamilyScreenState();
}

class _AdminFamilyScreenState extends State<AdminFamilyScreen> {
  AppUser? _family;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final family = await AppScope.of(context).familyAccount(widget.userId);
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
    final colors = AdminLook.of(context);
    final family = _family;
    final perfil = family?.perfil ?? const <String, dynamic>{};
    final title = _title(perfil, family?.nombre ?? '');
    final kids = _kids(perfil['infants']);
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
                _bar(context, colors, title),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 66,
                            height: 66,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: const Color(0xFF6E82A6), borderRadius: BorderRadius.circular(20)),
                            child: Text(_initial(title), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 26, color: Colors.white)),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 20, color: colors.ink)),
                                if ((family?.email ?? '').isNotEmpty) Text(family!.email, style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: colors.text2)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (_loading) ...[
                        const SizedBox(height: 16),
                        LinearProgressIndicator(color: colors.mentaD, backgroundColor: colors.line),
                      ],
                      if (consent.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        _consent(colors, lang, consent),
                      ],
                      ..._section(colors, ad(lang, 'contact'), [
                        _row(colors, ad(lang, 'contactName'), _first([_text(perfil['nombreCompleto']), family?.nombre ?? ''])),
                        _row(colors, ad(lang, 'relation'), _relation(lang, _text(perfil['parentiu']))),
                        _row(colors, ad(lang, 'phone'), _first([_text(perfil['telefono']), family?.telefono ?? ''])),
                        _row(colors, ad(lang, 'email'), family?.email ?? ''),
                        _row(colors, ad(lang, 'language'), _language(lang, _text(perfil['idiomaServicio']))),
                      ]),
                      ..._section(colors, ad(lang, 'home'), [
                        _row(colors, ad(lang, 'address'), _first([_text(perfil['direccion']), family?.direccion ?? ''])),
                        _row(colors, ad(lang, 'parish'), _text(perfil['parroquia'])),
                      ]),
                      if (kids.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(ad(lang, 'kids').toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.2, color: colors.mentaD)),
                        const SizedBox(height: 11),
                        for (var i = 0; i < kids.length; i++) _kid(colors, lang, kids[i], _tints[i % _tints.length]),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminAttentionScreen(familyId: widget.userId))),
                      icon: const Icon(Icons.chat_bubble_outline, size: 19),
                      label: Text(ad(lang, 'openChat')),
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.mentaD,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        textStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 16),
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

  Widget _consent(AdminLook colors, AppLang lang, String value) {
    final green = value == 'corporatiu';
    final red = value == 'cap';
    final tone = green ? colors.ok : (red ? colors.red : const Color(0xFFE0A93B));
    final label = green ? cx(lang, 'photoCorp') : (red ? cx(lang, 'photoNone') : cx(lang, 'photoChat'));
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(color: tone.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line, width: 1.5)),
      child: Row(
        children: [
          Container(width: 15, height: 15, decoration: BoxDecoration(color: tone, shape: BoxShape.circle)),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ad(lang, 'consent').toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.7, color: colors.text2)),
                Text(label, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15, color: colors.ink)),
              ],
            ),
          ),
          Icon(Icons.photo_camera_outlined, color: colors.text2),
        ],
      ),
    );
  }

  Widget _kid(AdminLook colors, AppLang lang, _Kid kid, Color tint) {
    final age = kid.years;
    final bits = [if (age != null) ad(lang, 'years', {'n': '$age'}), if (kid.school.isNotEmpty) kid.school];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line, width: 1.5), boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 46, height: 46, alignment: Alignment.center, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(13)), child: Text(_initial(kid.name), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(kid.name.isEmpty ? '—' : kid.name, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 16, color: colors.ink)),
                if (bits.isNotEmpty) Text(bits.join(' · '), style: TextStyle(fontFamily: 'Nunito', fontSize: 12.5, color: colors.text2)),
              ])),
            ],
          ),
          if (kid.about.isNotEmpty) _kidRow(colors, ad(lang, 'howIs'), kid.about),
          if (kid.routines.isNotEmpty) _kidRow(colors, ad(lang, 'routines'), kid.routines),
          _kidRow(colors, ad(lang, 'health'), kid.allergy.isEmpty ? ad(lang, 'noAllergy') : ad(lang, 'allergyTag', {'what': kid.allergy}), allergy: kid.allergy.isNotEmpty),
        ],
      ),
    );
  }

  Widget _kidRow(AdminLook colors, String label, String value, {bool allergy = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Container(
        padding: const EdgeInsets.only(top: 7),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.line))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 95, child: Text(label, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 13.5, color: colors.text2))),
            Expanded(
              child: allergy
                  ? Align(alignment: Alignment.centerLeft, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2), decoration: BoxDecoration(color: const Color(0x24C0705F), borderRadius: BorderRadius.circular(999)), child: Text(value, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 11.5, color: Color(0xFFB5674F)))))
                  : Text(value, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 13.5, color: colors.ink)),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _bar(BuildContext context, AdminLook colors, String title) {
  return DecoratedBox(
    decoration: BoxDecoration(color: colors.bg, border: Border(bottom: BorderSide(color: colors.line))),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          AdminBack(colors: colors, onTap: () => Navigator.pop(context)),
          const SizedBox(width: 13),
          Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 18, color: colors.ink))),
          const AdminPill(),
        ],
      ),
    ),
  );
}

List<Widget> _section(AdminLook colors, String title, List<Widget?> rows) {
  final visible = rows.whereType<Widget>().toList();
  if (visible.isEmpty) return const [];
  return [
    const SizedBox(height: 18),
    Text(title.toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.2, color: colors.mentaD)),
    const SizedBox(height: 11),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line, width: 1.5), boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(children: visible),
    ),
  ];
}

Widget? _row(AdminLook colors, String label, String value) {
  if (value.trim().isEmpty) return null;
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 13),
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 13.5, color: colors.text2)),
        const SizedBox(width: 16),
        Expanded(child: Text(value, textAlign: TextAlign.right, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 14.5, color: colors.ink))),
      ],
    ),
  );
}

class _Family {
  _Family({required this.user, required this.number, required this.title, required this.zone, required this.childCount, required this.active});

  final AppUser user;
  final String number;
  final String title;
  final String zone;
  final int childCount;
  final bool active;

  bool matches(String query) {
    return title.toLowerCase().contains(query) || zone.toLowerCase().contains(query) || '#$number'.contains(query) || number.replaceFirst(RegExp(r'^0+'), '') == query;
  }
}

List<_Family> _families(dynamic state) {
  final fathers = [for (final user in state.users as List<AppUser>) if (user.role == UserRole.father) user]..sort((a, b) => _title(a.perfil, a.nombre).compareTo(_title(b.perfil, b.nombre)));
  final bookings = state.bookings as List<Booking>;
  return [
    for (var i = 0; i < fathers.length; i++)
      _Family(
        user: fathers[i],
        number: (i + 1).toString().padLeft(3, '0'),
        title: _title(fathers[i].perfil, fathers[i].nombre),
        zone: _first([_text(fathers[i].perfil['parroquia']), fathers[i].direccion]).isEmpty ? '—' : _first([_text(fathers[i].perfil['parroquia']), fathers[i].direccion]),
        childCount: _kids(fathers[i].perfil['infants']).length,
        active: bookings.any((booking) => booking.padreId == fathers[i].id && (booking.estado == 'confirmada' || booking.estado == 'completada' || booking.tipoServicio == 'fijo')),
      ),
  ];
}

class _Kid {
  _Kid(Map<dynamic, dynamic> raw) : map = Map<String, dynamic>.from(raw);
  final Map<String, dynamic> map;
  String get name => _text(map['nombre'] ?? map['nom']);
  String get school => _text(map['escola']);
  String get about => _text(map['com']);
  String get allergy {
    final direct = _text(map['allergies']);
    if (direct.isNotEmpty) return direct;
    return map['allergia'] == true ? _text(map['notes']) : '';
  }

  String get routines {
    return [_text(map['rutines']), _text(map['apats']), _text(map['son'])].where((part) => part.isNotEmpty).join(' · ');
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

const _tints = [Color(0xFF8CA598), Color(0xFFC08457), Color(0xFF6E82A6), Color(0xFF9487B3)];

String _text(Object? value) => value is String ? value.trim() : '';

String _first(List<String> values) {
  for (final value in values) {
    if (value.trim().isNotEmpty) return value.trim();
  }
  return '';
}

String _title(Map<String, dynamic> perfil, String fallback) {
  final apellido = _text(perfil['apellidoFamilia']);
  if (apellido.isEmpty) return fallback.trim().isEmpty ? '—' : fallback.trim();
  if (apellido.toLowerCase().startsWith('fam')) return apellido;
  return 'Família $apellido';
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

List<_Kid> _kids(Object? raw) {
  if (raw is! List) return const [];
  return [for (final item in raw) if (item is Map) _Kid(item)];
}
