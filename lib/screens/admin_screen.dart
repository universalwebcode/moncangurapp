import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../l10n/admin_copy.dart';
import '../l10n/bookings_copy.dart';
import '../models/models.dart';
import '../services/file_transfer.dart';
import '../widgets/mc_widgets.dart';
import 'admin_attention_screen.dart';
import 'notifications_screen.dart';
import 'admin_canguros_screen.dart';
import 'admin_families_screen.dart';
import 'admin_look.dart';
import 'admin_supervision_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  String? _toast;
  Timer? _toastTimer;
  var _answeredQuotes = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppScope.of(context);
      state.refreshCanguros();
      state.refreshFamilies();
      state.refreshBookings();
      state.refreshReviews();
      state.listenChatPreviews();
      state.refreshChatPreviews();
      state.listenNotices();
      state.registerPush();
    });
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    super.dispose();
  }

  void _flash(String message) {
    _toastTimer?.cancel();
    setState(() => _toast = message);
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final colors = AdminLook.of(context);
    final pendingQuotes = [for (final booking in state.bookings) if (booking.estado == 'presupuesto') booking];
    final answeredQuotes = [for (final booking in state.bookings) if (booking.estado == 'respondida') booking];
    final quotes = _answeredQuotes ? answeredQuotes : pendingQuotes;
    final buckets = _buckets(state.bookings);
    final pendingChats = state.pendingSupportCount();
    final pendingWork = pendingQuotes.isNotEmpty || buckets.waiting.isNotEmpty || pendingChats > 0;
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ad(lang, 'hello'), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 22, height: 1.1, color: colors.ink)),
                              const SizedBox(height: 3),
                              Text(ad(lang, pendingWork ? 'helloWork' : 'helloClear'), style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: colors.text2)),
                            ],
                          ),
                        ),
                        const AdminPill(),
                        const SizedBox(width: 10),
                        NoticeBell(background: colors.menta15, iconColor: colors.ink),
                        const SizedBox(width: 8),
                        Material(
                          color: colors.menta15,
                          borderRadius: BorderRadius.circular(13),
                          child: InkWell(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _AdminMenu())),
                            borderRadius: BorderRadius.circular(13),
                            child: SizedBox(width: 44, height: 44, child: Icon(Icons.menu, color: colors.ink)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    if (pendingChats > 0) ...[
                      Material(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminAttentionScreen())),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.mentaD, width: 1.5)),
                            child: Row(
                              children: [
                                Container(width: 36, height: 36, alignment: Alignment.center, decoration: BoxDecoration(color: colors.mentaD, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.mark_chat_unread_outlined, color: Colors.white, size: 18)),
                                const SizedBox(width: 12),
                                Expanded(child: Text(ad(lang, 'supportAlert', {'n': '$pendingChats'}), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 14.5, color: colors.ink))),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    Row(
                      children: [
                        Expanded(child: Text(ad(lang, _answeredQuotes ? 'answeredQuotes' : 'quotes'), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15, color: colors.ink))),
                        Container(
                          constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: _answeredQuotes ? colors.mentaD : colors.red, borderRadius: BorderRadius.circular(999)),
                          child: Text('${quotes.length}', style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 11, color: Colors.white)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _quoteTab(colors, lang, ad(lang, 'pendingTab'), pendingQuotes.length, !_answeredQuotes, () => setState(() => _answeredQuotes = false)),
                        const SizedBox(width: 8),
                        _quoteTab(colors, lang, ad(lang, 'answeredTab'), answeredQuotes.length, _answeredQuotes, () => setState(() => _answeredQuotes = true)),
                      ],
                    ),
                    const SizedBox(height: 11),
                    if (quotes.isEmpty)
                      _empty(colors, ad(lang, _answeredQuotes ? 'noAnswered' : 'noQuotes'))
                    else
                      for (final booking in quotes) _quote(colors, lang, booking, answered: _answeredQuotes),
                    const SizedBox(height: 14),
                    Text(ad(lang, 'reserves'), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15, color: colors.ink)),
                    const SizedBox(height: 11),
                    _ReserveTabs(colors: colors, lang: lang, buckets: buckets),
                  ],
                ),
                if (_toast != null)
                  Positioned(left: 24, right: 24, bottom: 16, child: Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), decoration: BoxDecoration(color: colors.ink, borderRadius: BorderRadius.circular(999)), child: Text(_toast!, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 14, color: colors.bg))))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _quoteTab(AdminLook colors, AppLang lang, String label, int count, bool on, VoidCallback tap) {
    return Expanded(
      child: Material(
        color: on ? colors.menta15 : colors.card,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: tap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: on ? colors.mentaD : colors.line, width: 1.5)),
            child: Text('$label ($count)', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 13, color: on ? colors.ink : colors.text2)),
          ),
        ),
      ),
    );
  }

  Widget _quote(AdminLook colors, AppLang lang, Booking booking, {required bool answered}) {
    final zone = booking.direccionServicio.trim();
    final when = ad(lang, 'requested', {'when': _when(lang, booking.fecha)});
    final detail = [booking.padreNombre, when, if (zone.isNotEmpty) zone].where((part) => part.trim().isNotEmpty).join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _openQuote(booking),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.line, width: 1.5),
              boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Container(
              decoration: BoxDecoration(border: Border(left: BorderSide(color: colors.brun, width: 4))),
              padding: const EdgeInsets.only(left: 12),
              child: Row(
                children: [
                  Container(width: 42, height: 42, alignment: Alignment.center, decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(12)), child: Text(bookingEmoji(booking.tipoServicio), style: const TextStyle(fontSize: 21))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(bookingServiceTitle(lang, booking.tipoServicio), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15.5, color: colors.ink)),
                        const SizedBox(height: 2),
                        Text(detail, style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: colors.text2)),
                      ],
                    ),
                  ),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: answered ? colors.menta15 : const Color(0x26C0705F), borderRadius: BorderRadius.circular(999)), child: Text(ad(lang, answered ? 'answeredPill' : 'newPill').toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 10, letterSpacing: 0.3, color: answered ? colors.mentaD : const Color(0xFFC0705F)))),
                  Icon(Icons.chevron_right, color: colors.text2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openQuote(Booking booking) async {
    final colors = AdminLook.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) {
        final state = AppScope.of(sheetContext);
        final lang = state.lang;
        final rows = _summaryRows(lang, booking);
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.9),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              shrinkWrap: true,
              children: [
                Center(child: Container(width: 40, height: 5, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: colors.line, borderRadius: BorderRadius.circular(999)))),
                Row(
                  children: [
                    Container(width: 44, height: 44, alignment: Alignment.center, decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(12)), child: Text(bookingEmoji(booking.tipoServicio), style: const TextStyle(fontSize: 22))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(bookingServiceTitle(lang, booking.tipoServicio), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 18, color: colors.ink)),
                      Text([booking.padreNombre, booking.direccionServicio].where((part) => part.trim().isNotEmpty).join(' · '), style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: colors.text2)),
                    ])),
                  ],
                ),
                const SizedBox(height: 16),
                Text(ad(lang, 'summary').toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.1, color: colors.mentaD)),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line, width: 1.5)),
                  child: Column(children: [for (final row in rows) _summaryRow(colors, row.$1, row.$2)]),
                ),
                const SizedBox(height: 16),
                if (booking.estado == 'presupuesto')
                  _sheetButton(colors, Icons.check_circle_outline, ad(lang, 'markAnswered'), () async {
                    final error = await state.markQuoteAnswered(booking);
                    if (!sheetContext.mounted) return;
                    Navigator.pop(sheetContext);
                    _flash(error == null ? ad(lang, 'markedAnswered') : state.tr(error));
                  }, key: const Key('quote-answered'), fill: colors.mentaD),
                _sheetButton(colors, Icons.download_outlined, ad(lang, 'download'), () async {
                  final saved = await downloadBytes('solicitud-${booking.id}.pdf', _pdf(bookingServiceTitle(lang, booking.tipoServicio), rows), 'application/pdf');
                  if (!sheetContext.mounted || saved == null) return;
                  Navigator.pop(sheetContext);
                  _flash(ad(lang, saved ? 'downloaded' : 'downloadFailed'));
                }, tint: colors.brun),
                _sheetButton(colors, Icons.person_outline, ad(lang, 'viewFamily'), () {
                  Navigator.pop(sheetContext);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => AdminFamilyScreen(userId: booking.padreId)));
                }),
                _sheetButton(colors, Icons.send_outlined, ad(lang, 'sendQuote'), () {
                  Navigator.pop(sheetContext);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => AdminAttentionScreen(familyId: booking.padreId, familyName: booking.padreNombre, quoteId: booking.id, openAttach: true)));
                }, fill: colors.mentaD),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AdminMenu extends StatelessWidget {
  const _AdminMenu();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final colors = AdminLook.of(context);
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Row(
                      children: [
                        AdminBack(colors: colors, onTap: () => Navigator.pop(context)),
                        const SizedBox(width: 13),
                        Expanded(child: Text(state.tr('menu'), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 19, color: colors.ink))),
                        const AdminPill(),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                    children: [
                      _group(context, colors, ad(lang, 'manageGroup'), [
                        _row(colors, Icons.euro_outlined, ad(lang, 'budgets'), () => Navigator.pop(context)),
                        _row(colors, Icons.calendar_month_outlined, ad(lang, 'ourBookings'), () => Navigator.pop(context)),
                      ]),
                      _group(context, colors, ad(lang, 'talkGroup'), [
                        _row(colors, Icons.chat_bubble_outline, ad(lang, 'attention'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminAttentionScreen())), badge: state.pendingSupportCount()),
                        _row(colors, Icons.visibility_outlined, ad(lang, 'supervision'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminSupervisionScreen()))),
                      ]),
                      _group(context, colors, ad(lang, 'peopleGroup'), [
                        _row(colors, Icons.groups_outlined, ad(lang, 'ourCarers'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminCangurosScreen()))),
                        _row(colors, Icons.family_restroom_outlined, ad(lang, 'ourFamilies'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminFamiliesScreen()))),
                      ]),
                      const _LangPills(),
                      const SizedBox(height: 8),
                      AppearanceSwitch(card: colors.card, ink: colors.ink, line: colors.line, iconBg: colors.menta15, iconColor: colors.brun, shadow: colors.shadow),
                      OutlinedButton.icon(
                        onPressed: () {
                          state.signOut();
                          Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
                        },
                        icon: const Icon(Icons.logout, size: 19),
                        label: Text(state.tr('signOut'), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.red,
                          side: BorderSide(color: colors.line, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(ad(lang, 'version'), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: colors.text2)),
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

  Widget _group(BuildContext context, AdminLook colors, String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 9), child: Text(title.toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.4, color: colors.menta))),
        Container(
          margin: const EdgeInsets.only(bottom: 24),
          decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: colors.line, width: 1.5), boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 8, offset: const Offset(0, 2))]),
          child: Column(children: rows),
        ),
      ],
    );
  }

  Widget _row(AdminLook colors, IconData icon, String label, VoidCallback tap, {int badge = 0}) {
    return InkWell(
      onTap: tap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
        child: Row(
          children: [
            Container(width: 38, height: 38, alignment: Alignment.center, decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(11)), child: Icon(icon, size: 20, color: colors.brun)),
            const SizedBox(width: 13),
            Expanded(child: Text(label, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 15, color: colors.ink))),
            if (badge > 0) ...[
              Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.mentaD, borderRadius: BorderRadius.circular(999)),
                child: Text('$badge', style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 11.5, color: Colors.white)),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right, color: colors.text2),
          ],
        ),
      ),
    );
  }
}

class _ReserveTabs extends StatefulWidget {
  const _ReserveTabs({required this.colors, required this.lang, required this.buckets});

  final AdminLook colors;
  final AppLang lang;
  final _Buckets buckets;

  @override
  State<_ReserveTabs> createState() => _ReserveTabsState();
}

class _ReserveTabsState extends State<_ReserveTabs> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final lang = widget.lang;
    final tabs = [
      (ad(lang, 'today'), widget.buckets.today, ad(lang, 'noneToday')),
      (ad(lang, 'waiting'), widget.buckets.waiting, ad(lang, 'noneWaiting')),
      (ad(lang, 'toDo'), widget.buckets.upcoming, ad(lang, 'noneToDo')),
      (ad(lang, 'done'), widget.buckets.done, ad(lang, 'noneDone')),
    ];
    final current = tabs[_index];
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _index = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(color: _index == i ? colors.card : Colors.transparent, borderRadius: BorderRadius.circular(9), boxShadow: _index == i ? [BoxShadow(color: colors.shadow, blurRadius: 8, offset: const Offset(0, 2))] : null),
                      child: Text('${tabs[i].$1} (${tabs[i].$2.length})', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 12, color: _index == i ? colors.ink : colors.text2)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (current.$2.isEmpty)
          _empty(colors, current.$3)
        else
          for (final item in current.$2) _ReserveCard(colors: colors, lang: lang, item: item),
      ],
    );
  }
}

class _ReserveCard extends StatelessWidget {
  const _ReserveCard({required this.colors, required this.lang, required this.item});

  final AdminLook colors;
  final AppLang lang;
  final _Item item;

  @override
  Widget build(BuildContext context) {
    final status = ad(lang, item.status);
    final tone = item.status == 'finished' ? colors.mentaD : (item.status == 'awaiting' ? colors.warn : colors.ok);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(15), border: Border.all(color: colors.line, width: 1.5), boxShadow: [BoxShadow(color: colors.shadow, blurRadius: 8, offset: const Offset(0, 2))]),
      child: Row(
        children: [
          Container(width: 40, height: 40, alignment: Alignment.center, decoration: BoxDecoration(color: Color(item.color), borderRadius: BorderRadius.circular(11)), child: Text(item.initial, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${item.family} · ${bookingEmoji(item.booking.tipoServicio)} ${_short(lang, item.booking.tipoServicio)}', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 14.5, color: colors.ink)),
                const SizedBox(height: 2),
                Text('${_whenLine(lang, item.booking)} · ${ad(lang, 'carerOf', {'name': item.carer.isEmpty ? ad(lang, 'unassigned') : item.carer})}', style: TextStyle(fontFamily: 'Nunito', fontSize: 12.5, color: colors.text2)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3), decoration: BoxDecoration(color: tone.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)), child: Text(status.toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 10.5, letterSpacing: 0.3, color: tone))),
        ],
      ),
    );
  }
}

class _LangPills extends StatelessWidget {
  const _LangPills();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final colors = AdminLook.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(999), border: Border.all(color: colors.line)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final value in AppLang.values)
                GestureDetector(
                  onTap: () => state.setLang(value),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: state.lang == value ? colors.menta : Colors.transparent, borderRadius: BorderRadius.circular(999)),
                    child: Text(value.name.toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontSize: 12, fontWeight: FontWeight.w700, color: state.lang == value ? colors.mentaD : colors.text2)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _empty(AdminLook colors, String text) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
    decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: colors.line, width: 1.5)),
    child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontSize: 13.5, color: colors.text2)),
  );
}

Widget _summaryRow(AdminLook colors, String label, String value) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 4, child: Text(label, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 13, color: colors.text2))),
        const SizedBox(width: 12),
        Expanded(flex: 5, child: Text(value, textAlign: TextAlign.right, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 14, color: colors.ink))),
      ],
    ),
  );
}

Widget _sheetButton(AdminLook colors, IconData icon, String label, VoidCallback tap, {Color? fill, Color? tint, Key? key}) {
  final foreground = fill == null ? (tint ?? colors.ink) : Colors.white;
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: fill ?? (tint == null ? colors.card : tint.withValues(alpha: 0.08)),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: key,
        onTap: tap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: fill ?? tint?.withValues(alpha: 0.4) ?? colors.line, width: 1.5)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 18, color: foreground),
            const SizedBox(width: 9),
            Flexible(child: Text(label, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15, color: foreground))),
          ]),
        ),
      ),
    ),
  );
}

class _Buckets {
  const _Buckets({required this.today, required this.waiting, required this.upcoming, required this.done});
  final List<_Item> today;
  final List<_Item> waiting;
  final List<_Item> upcoming;
  final List<_Item> done;
}

class _Item {
  const _Item({required this.booking, required this.family, required this.carer, required this.initial, required this.color, required this.status});
  final Booking booking;
  final String family;
  final String carer;
  final String initial;
  final int color;
  final String status;
}

_Buckets _buckets(List<Booking> bookings) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final todayItems = <_Item>[];
  final waiting = <_Item>[];
  final upcoming = <_Item>[];
  final done = <_Item>[];
  final sorted = [...bookings]..sort((a, b) {
    final byDay = a.fecha.compareTo(b.fecha);
    return byDay != 0 ? byDay : a.horaInicio.compareTo(b.horaInicio);
  });
  for (final booking in sorted) {
    if (booking.estado == 'presupuesto' || booking.estado == 'respondida' || booking.estado == 'denegada') continue;
    final day = DateTime(booking.fecha.year, booking.fecha.month, booking.fecha.day);
    final past = day.isBefore(today) || booking.estado == 'completada';
    final item = _item(booking, now);
    if (past) {
      done.add(item);
    } else if (_sameDay(day, today)) {
      todayItems.add(item);
    } else if (booking.estado == 'confirmada') {
      upcoming.add(item);
    } else {
      waiting.add(item);
    }
  }
  done.sort((a, b) => b.booking.fecha.compareTo(a.booking.fecha));
  return _Buckets(today: todayItems, waiting: waiting, upcoming: upcoming, done: done);
}

_Item _item(Booking booking, DateTime now) {
  final family = booking.padreNombre.trim().isEmpty ? '—' : booking.padreNombre.trim();
  final carer = (booking.canguroNombre ?? '').trim();
  final shown = carer.isEmpty ? family : carer;
  final day = DateTime(booking.fecha.year, booking.fecha.month, booking.fecha.day);
  final today = DateTime(now.year, now.month, now.day);
  String status;
  if (day.isBefore(today) || booking.estado == 'completada') {
    status = 'finished';
  } else if (booking.estado == 'confirmada' && _sameDay(day, today) && _inProgress(booking, now)) {
    status = 'inProgress';
  } else if (booking.estado == 'confirmada') {
    status = 'confirmed';
  } else {
    status = 'awaiting';
  }
  const palette = [0xFF6E82A6, 0xFF8CA598, 0xFFA98E7B, 0xFF9487B3, 0xFFC08457];
  return _Item(booking: booking, family: family, carer: carer, initial: shown[0].toUpperCase(), color: palette[shown.codeUnits.fold<int>(0, (sum, unit) => sum + unit) % palette.length], status: status);
}

bool _inProgress(Booking booking, DateTime now) {
  final start = _minutes(booking.horaInicio);
  final end = _minutes(booking.horaFin);
  if (start == null || end == null) return false;
  final minute = now.hour * 60 + now.minute;
  return minute >= start && minute <= end;
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

String _when(AppLang lang, DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) return ad(lang, 'todayWord');
  if (diff == 1) return ad(lang, 'yesterday');
  return ad(lang, 'daysAgo', {'n': '$diff'});
}

String _whenLine(AppLang lang, Booking booking) {
  final date = _sameDay(booking.fecha, DateTime.now()) ? ad(lang, 'todayWord') : bookingDate(lang, booking.fecha);
  if (booking.horaInicio.isEmpty) return date;
  final end = booking.horaFin.isEmpty ? '' : '–${booking.horaFin}';
  return '$date · ${booking.horaInicio}$end';
}

String _short(AppLang lang, String tipo) {
  switch (tipo) {
    case 'ocasional':
      return ad(lang, 'shortOccasional');
    case 'emergencia':
      return ad(lang, 'shortUrgent');
    case 'eventos':
      return ad(lang, 'shortEvent');
    case 'repaso':
      return ad(lang, 'shortExtra');
    case 'fijo':
      return ad(lang, 'shortFix');
    default:
      return bookingServiceTitle(lang, tipo);
  }
}

List<(String, String)> _summaryRows(AppLang lang, Booking booking) {
  final notes = booking.notas.trim();
  if (notes.isNotEmpty) {
    return [
      for (final line in notes.split('\n'))
        if (line.trim().isNotEmpty)
          line.contains(':')
              ? (line.split(':').first.trim(), line.split(':').skip(1).join(':').trim())
              : (ad(lang, 'detail'), line.trim()),
    ];
  }
  return [
    (bk(lang, 'date'), bookingDate(lang, booking.fecha)),
    if (booking.horaInicio.isNotEmpty) (bk(lang, 'schedule'), '${booking.horaInicio}${booking.horaFin.isEmpty ? '' : '–${booking.horaFin}'}'),
    (ad(lang, 'kids'), '${booking.numeroNinos}'),
    if (booking.direccionServicio.trim().isNotEmpty) (ad(lang, 'address'), booking.direccionServicio.trim()),
  ];
}

int? _minutes(String value) {
  final parts = value.split(':');
  if (parts.length < 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  return hour * 60 + minute;
}

Uint8List _pdf(String title, List<(String, String)> rows) {
  final commands = StringBuffer('BT /F1 11 Tf 48 800 Td (${_pdfText(title)}) Tj ');
  for (final row in rows.take(36)) {
    commands.write('0 -16 Td (${_pdfText('${row.$1}: ${row.$2}')}) Tj ');
  }
  commands.write('ET');
  final stream = commands.toString();
  final objects = <String>[
    '1 0 obj<< /Type /Catalog /Pages 2 0 R >>endobj\n',
    '2 0 obj<< /Type /Pages /Kids [3 0 R] /Count 1 >>endobj\n',
    '3 0 obj<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 4 0 R /Resources<< /Font<< /F1 5 0 R >> >> >>endobj\n',
    '4 0 obj<< /Length ${stream.length} >>stream\n$stream\nendstream\nendobj\n',
    '5 0 obj<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>endobj\n',
  ];
  final buffer = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[0];
  for (final object in objects) {
    offsets.add(buffer.length);
    buffer.write(object);
  }
  final xref = buffer.length;
  buffer.write('xref\n0 ${objects.length + 1}\n');
  buffer.write('0000000000 65535 f \n');
  for (final offset in offsets.skip(1)) {
    buffer.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  buffer.write('trailer<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF');
  return Uint8List.fromList(buffer.toString().codeUnits);
}

String _pdfText(String value) {
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    if (rune == 0x5C || rune == 0x28 || rune == 0x29) {
      buffer.write('\\${String.fromCharCode(rune)}');
    } else if (rune == 10 || rune == 13) {
      buffer.write(' ');
    } else if (rune <= 255) {
      buffer.writeCharCode(rune);
    } else {
      buffer.write('?');
    }
  }
  return buffer.toString();
}
