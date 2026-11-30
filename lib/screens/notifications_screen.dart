import 'package:flutter/material.dart';

import '../l10n/notice_copy.dart';
import '../models/models.dart';
import '../widgets/mc_widgets.dart';
import 'booking_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final items = state.noticesForCurrent();
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Material(
                        color: const Color(0x26B3CFC4),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(12),
                          child: const SizedBox(width: 40, height: 40, child: Icon(Icons.chevron_left, color: Color(0xFF1A1A1A))),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(nt(lang, 'tray'), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 20, color: Color(0xFF1A1A1A)))),
                    ],
                  ),
                ),
                if (items.any((notice) => !notice.leida))
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: state.markAllNoticesRead,
                      child: Text(nt(lang, 'markAll'), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, color: Color(0xFF8CA598))),
                    ),
                  ),
                Expanded(
                  child: items.isEmpty
                      ? Center(child: Text(nt(lang, 'empty'), style: const TextStyle(fontFamily: 'Nunito', fontSize: 15, color: Color(0xFF6B6560))))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) => _NoticeTile(notice: items[index], lang: lang),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class NoticeBell extends StatelessWidget {
  const NoticeBell({required this.background, required this.iconColor, super.key});

  final Color background;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final count = AppScope.of(context).unreadNoticeCount();
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        key: const Key('notice-bell'),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
        borderRadius: BorderRadius.circular(13),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Center(child: Icon(Icons.notifications_outlined, color: iconColor)),
              if (count > 0) Positioned(right: 0, top: 0, child: UnreadCount(count, badgeKey: const Key('notice-badge'))),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({required this.notice, required this.lang});

  final AppNotice notice;
  final AppLang lang;

  @override
  Widget build(BuildContext context) {
    final title = noticeTitle(lang, notice.tipo, notice.datos);
    final body = noticeBody(lang, notice.tipo, notice.datos);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          final state = AppScope.of(context);
          state.markNoticeRead(notice);
          Booking? booking;
          for (final item in state.bookings) {
            if (item.id == notice.reservaId) booking = item;
          }
          if (booking == null) return;
          Navigator.push(context, MaterialPageRoute(builder: (_) => BookingDetailScreen(booking: booking!)));
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: notice.leida ? const Color(0xFFE7E1D8) : const Color(0xFFB3CFC4), width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(color: notice.leida ? const Color(0xFFE7E1D8) : const Color(0xFF8CA598), shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF1A1A1A))),
                    if (body.isNotEmpty && body != title) ...[
                      const SizedBox(height: 3),
                      Text(body, style: const TextStyle(fontFamily: 'Nunito', fontSize: 13.5, height: 1.35, color: Color(0xFF6B6560))),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
