import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/admin_copy.dart';
import '../models/models.dart';
import '../widgets/mc_widgets.dart';
import 'admin_look.dart';
import 'cangur_availability_screen.dart';
import 'cangur_profile_tab.dart';

class AdminCangurosScreen extends StatefulWidget {
  const AdminCangurosScreen({super.key});

  @override
  State<AdminCangurosScreen> createState() => _AdminCangurosScreenState();
}

class _AdminCangurosScreenState extends State<AdminCangurosScreen> {
  String? _toast;
  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _flash(String message) {
    _toastTimer?.cancel();
    setState(() => _toast = message);
    _toastTimer = Timer(const Duration(milliseconds: 2300), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final colors = AdminLook.of(context);
    final carers = state.canguros;
    final active = carers.where((profile) => profile.activo).length;
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Stack(
              children: [
                Column(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(color: colors.bg, border: Border(bottom: BorderSide(color: colors.line))),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                        child: Row(
                          children: [
                            AdminBack(colors: colors, onTap: () => Navigator.pop(context)),
                            const SizedBox(width: 13),
                            Expanded(child: Text(ad(lang, 'ourCarers'), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 18, color: colors.ink))),
                            const AdminPill(),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                        children: [
                          Text(ad(lang, 'carerCount', {'n': '${carers.length}', 'a': '$active'}), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 12.5, color: colors.text2)),
                          const SizedBox(height: 11),
                          for (final profile in carers) _tile(context, colors, lang, profile),
                        ],
                      ),
                    ),
                  ],
                ),
                if (_toast != null)
                  Positioned(left: 24, right: 24, bottom: 24, child: Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), decoration: BoxDecoration(color: colors.ink, borderRadius: BorderRadius.circular(999)), child: Text(_toast!, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 14, color: colors.bg))))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, AdminLook colors, AppLang lang, CangurProfile profile) {
    final role = profile.rol.trim().isNotEmpty ? profile.rol.trim() : profile.descripcionPersonal.trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: profile.activo ? 1 : 0.6,
        child: Material(
          color: colors.card,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: () => _sheet(profile),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line, width: 1.5), boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 8, offset: const Offset(0, 2))]),
              child: Row(
                children: [
                  Container(width: 48, height: 48, alignment: Alignment.center, decoration: BoxDecoration(color: Color(profile.color), borderRadius: BorderRadius.circular(14)), child: Text(profile.nombre.isEmpty ? '?' : profile.nombre[0].toUpperCase(), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 19, color: Colors.white))),
                  const SizedBox(width: 13),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(profile.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15.5, color: colors.ink)),
                    if (role.isNotEmpty) Text(role, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Nunito', fontSize: 12.5, color: colors.text2)),
                  ])),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(color: profile.activo ? colors.ok.withValues(alpha: 0.16) : colors.line, borderRadius: BorderRadius.circular(999)),
                    child: Text(ad(lang, profile.activo ? 'active' : 'away').toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 10.5, letterSpacing: 0.3, color: profile.activo ? colors.ok : colors.text2)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sheet(CangurProfile profile) async {
    final colors = AdminLook.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) {
        final lang = AppScope.of(sheetContext).lang;
        final role = profile.rol.trim().isNotEmpty ? profile.rol.trim() : profile.descripcionPersonal.trim();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: colors.line, borderRadius: BorderRadius.circular(999)))),
              Row(
                children: [
                  Container(width: 56, height: 56, alignment: Alignment.center, decoration: BoxDecoration(color: Color(profile.color), borderRadius: BorderRadius.circular(16)), child: Text(profile.nombre.isEmpty ? '?' : profile.nombre[0].toUpperCase(), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 22, color: Colors.white))),
                  const SizedBox(width: 13),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(profile.nombre, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 19, color: colors.ink)),
                    if (role.isNotEmpty) Text(role, style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: colors.text2)),
                  ])),
                ],
              ),
              if (profile.idiomas.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 14, bottom: 8),
                  child: Wrap(spacing: 6, runSpacing: 6, children: [for (final language in profile.idiomas) Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5), decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(999)), child: Text(language, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 12, color: colors.text)))]),
                )
              else
                const SizedBox(height: 18),
              _action(colors, Icons.edit_outlined, ad(lang, 'editInfo'), () {
                Navigator.pop(sheetContext);
                Navigator.push(context, MaterialPageRoute(builder: (_) => _ProfilePage(userId: profile.userId)));
              }),
              _action(colors, Icons.calendar_month_outlined, ad(lang, 'editAvail'), () {
                Navigator.pop(sheetContext);
                Navigator.push(context, MaterialPageRoute(builder: (_) => CangurAvailabilityScreen(userId: profile.userId)));
              }),
              _action(
                colors,
                profile.activo ? Icons.person_remove_outlined : Icons.person_add_outlined,
                ad(lang, profile.activo ? 'deactivate' : 'activate'),
                () async {
                  Navigator.pop(sheetContext);
                  final wasActive = profile.activo;
                  profile.activo = !wasActive;
                  await AppScope.of(context).saveCangurProfile(profile, previouslyActive: wasActive);
                  if (!mounted) return;
                  setState(() {});
                  _flash(ad(lang, profile.activo ? 'activated' : 'deactivated', {'name': profile.nombre}));
                },
                danger: profile.activo,
                restore: !profile.activo,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _action(AdminLook colors, IconData icon, String label, VoidCallback tap, {bool danger = false, bool restore = false}) {
    final tone = danger ? colors.red : (restore ? colors.ok : colors.ink);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: danger ? colors.red.withValues(alpha: 0.06) : (restore ? colors.ok.withValues(alpha: 0.08) : colors.bg),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: tap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: danger ? colors.red.withValues(alpha: 0.3) : (restore ? colors.ok.withValues(alpha: 0.35) : colors.line), width: 1.5)),
            child: Row(
              children: [
                Container(width: 38, height: 38, alignment: Alignment.center, decoration: BoxDecoration(color: danger ? colors.red.withValues(alpha: 0.12) : (restore ? colors.ok.withValues(alpha: 0.14) : colors.menta15), borderRadius: BorderRadius.circular(11)), child: Icon(icon, size: 20, color: tone)),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15, color: tone))),
                Icon(Icons.chevron_right, color: colors.text2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    final colors = AdminLook.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(child: CangurProfileTab(userId: userId, onBack: () => Navigator.pop(context))),
    );
  }
}
