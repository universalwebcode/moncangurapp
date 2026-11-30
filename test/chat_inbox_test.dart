import 'package:cangur_app/l10n/chat_copy.dart';
import 'package:cangur_app/main.dart';
import 'package:cangur_app/models/models.dart';
import 'package:cangur_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unread booking chats sort ahead of older reads', () {
    final read = _booking('read-one', 'Família Llegida');
    final unread = _booking('unread-one', 'Família Nova');
    final previews = {
      'read-one': ChatPreview(
        reservaId: 'read-one',
        chatId: 'read-one',
        ultimoMensaje: 'Gràcies',
        ultimoMensajeFecha: DateTime(2026, 11, 2, 18),
        vistoPor: ['laia', 'familia'],
      ),
      'unread-one': ChatPreview(
        reservaId: 'unread-one',
        chatId: 'unread-one',
        ultimoMensaje: 'Pots venir abans?',
        ultimoMensajeFecha: DateTime(2026, 11, 1, 8),
        vistoPor: ['familia'],
      ),
    };
    final sorted = [read, unread]..sort((a, b) => compareChatBookings(a, b, previews, 'laia'));
    expect(sorted.map((booking) => booking.id), ['unread-one', 'read-one']);
    expect(chatHasText(null), isFalse);
    expect(chatHasText(ChatPreview(reservaId: 'x', chatId: 'x')), isFalse);
  });

  testWidgets('cangur inbox hides empty chats and shows unread first', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    state.user = state.users.firstWhere((user) => user.email == 'cangur@moncangur.ad');
    state.bookings.addAll([
      _booking('read-one', 'Família Llegida'),
      _booking('unread-one', 'Família Nova'),
      _booking('empty-one', 'Família Buida'),
    ]);
    state.chatPreviews['read-one'] = ChatPreview(
      reservaId: 'read-one',
      chatId: 'read-one',
      ultimoMensaje: 'Gràcies',
      ultimoMensajeFecha: DateTime(2026, 11, 2, 18),
      vistoPor: ['laia', 'familia'],
    );
    state.chatPreviews['unread-one'] = ChatPreview(
      reservaId: 'unread-one',
      chatId: 'unread-one',
      ultimoMensaje: 'Pots venir abans?',
      ultimoMensajeFecha: DateTime(2026, 11, 1, 8),
      vistoPor: ['familia'],
    );
    await tester.pumpWidget(CangurApp(state: state));
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/cangur');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-chat-badge')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu-chat-badge')), findsOneWidget);
    await tester.tap(find.text('Xat amb pares'));
    await tester.pumpAndSettle();

    expect(find.text('Família Buida'), findsNothing);
    expect(find.text('Família Nova'), findsOneWidget);
    expect(find.text('Família Llegida'), findsOneWidget);
    expect(find.byKey(const Key('unread-unread-one')), findsOneWidget);
    expect(find.byKey(const Key('unread-read-one')), findsNothing);
    final nova = tester.getTopLeft(find.text('Família Nova'));
    final llegida = tester.getTopLeft(find.text('Família Llegida'));
    expect(nova.dy, lessThan(llegida.dy));
  });
}

Booking _booking(String id, String family) {
  return Booking(
    id: id,
    padreId: 'familia',
    padreNombre: family,
    tipoServicio: 'ocasional',
    fecha: DateTime(2026, 12, 10),
    horaInicio: '16:00',
    horaFin: '19:00',
    numeroNinos: 1,
    direccionServicio: 'Carrer Major',
    canguroId: 'laia',
    canguroNombre: 'Laia Serra',
    estado: 'confirmada',
    estadoPago: 'pagada',
  );
}
