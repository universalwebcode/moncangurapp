import 'package:cangur_app/main.dart';
import 'package:cangur_app/models/models.dart';
import 'package:cangur_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CangurProfile carer(String id, String name) {
    return CangurProfile(
      userId: id,
      nombre: name,
      email: '',
      descripcionPersonal: '',
      tarifaPorHora: 0,
      servicios: const [],
      certificaciones: const [],
      idiomas: const [],
      week: const {},
    );
  }

  test('bookings, quotes, chats and reviews leave a notice for each role', () async {
    final state = AppState();
    final father = state.users.firstWhere((user) => user.id == 'familia');
    final anna = state.users.firstWhere((user) => user.id == 'anna');
    final laia = state.users.firstWhere((user) => user.id == 'laia');
    final admin = state.users.firstWhere((user) => user.role == UserRole.admin);
    state.user = father;
    final urgent = state.services.firstWhere((item) => item.tipoServicio == 'emergencia');
    final occasional = state.services.firstWhere((item) => item.tipoServicio == 'ocasional');

    final request = await state.placeUrgentReserva(
      service: urgent,
      date: DateTime(2026, 12, 2),
      start: '18:00',
      end: '20:00',
      children: 1,
      address: 'Encamp',
      carers: [carer('laia', 'Laia Serra'), carer('anna', 'Anna Costa')],
      total: 48,
    );
    expect(request, isNotNull);
    expect(state.notices.where((notice) => notice.userId == 'laia' && notice.tipo == 'urgentRequest').single.titulo, "Nova sol·licitud d'urgència");
    expect(state.notices.where((notice) => notice.userId == 'anna' && notice.tipo == 'urgentRequest'), hasLength(1));
    expect(state.notices.where((notice) => notice.userId == 'admin' && notice.tipo == 'urgentAdmin').single.titulo, "Reserva d'urgència pendent d'acceptació");

    state.user = anna;
    expect(await state.respondToBooking(request!, accept: true), isNull);
    expect(state.notices.where((notice) => notice.tipo == 'urgentRequest' && !notice.cerrada), isEmpty);
    state.user = father;
    expect(state.noticesForCurrent().single.titulo, "Reserva confirmada: l'Anna ha acceptat");
    state.user = admin;
    expect(state.noticesForCurrent().any((notice) => notice.tipo == 'urgentAcceptedAdmin'), isTrue);

    state.user = father;
    final booking = await state.placeReserva(
      service: occasional,
      date: DateTime(2026, 12, 4),
      start: '09:00',
      end: '13:00',
      children: 1,
      address: 'Andorra la Vella',
      cangur: carer('laia', 'Laia Serra'),
    );
    expect(booking, isNotNull);
    expect(state.notices.where((notice) => notice.tipo == 'newBooking' || notice.tipo == 'newBookingAdmin'), isEmpty);
    state.user = laia;
    expect(state.bookingsForCurrent().where((item) => item.id == booking!.id), isEmpty);
    state.user = father;
    expect(await state.confirmPaid(booking!.id), isNull);
    expect(state.notices.where((notice) => notice.userId == 'laia' && notice.tipo == 'newBooking').single.titulo, 'Tens una nova reserva');
    expect(state.notices.where((notice) => notice.userId == 'admin' && notice.tipo == 'newBookingAdmin'), isNotEmpty);
    state.user = laia;
    expect(state.bookingsForCurrent().where((item) => item.id == booking.id), isNotEmpty);
    state.user = father;

    expect(await state.submitFixRequest(service: state.services.firstWhere((item) => item.tipoServicio == 'fijo'), startDate: DateTime(2026, 12, 8), start: '16:00', end: '19:00', children: 1, resumen: 'Fix'), isTrue);
    expect(state.notices.where((notice) => notice.userId == 'admin' && notice.tipo == 'quoteRequest').single.titulo, 'Nova sol·licitud de pressupost');

    state.user = laia;
    await state.sendChatMessage(chatId: booking!.id, reservaId: booking.id, texto: 'Hola');
    state.user = father;
    expect(state.noticesForCurrent().any((notice) => notice.tipo == 'message' && notice.cuerpo == 'Hola'), isTrue);
    await state.sendChatMessage(chatId: 'atencio-familia', reservaId: 'atencio-familia', texto: 'Necessito ajuda');
    expect(state.notices.where((notice) => notice.userId == 'admin' && notice.tipo == 'message' && notice.cuerpo == 'Necessito ajuda'), hasLength(1));

    await state.finishService(booking);
    expect(state.notices.where((notice) => notice.userId == 'laia' && notice.tipo == 'rateService').single.titulo, 'Valora com ha anat el servei');
    expect(state.notices.where((notice) => notice.userId == 'familia' && notice.tipo == 'rateCarer').single.titulo, 'Valora la teva cangur');
    expect(await state.addReview(booking: booking, stars: 5, comentario: 'Genial', compartir: false), isNull);
    expect(state.notices.where((notice) => notice.userId == 'admin' && notice.tipo == 'reviewAdmin'), isNotEmpty);

    state.user = laia;
    expect(await state.reportExtraHours(booking, 30), isNull);
    expect(state.notices.where((notice) => notice.userId == 'admin' && notice.tipo == 'extraHours').single.cuerpo, contains('30 min'));

    state.user = anna;
    expect(await state.completeCangurIntro(nombre: 'Anna Costa', rol: 'Cangur', idiomas: const ['Català'], qui: 'Història', trayectoria: '', agrada: '', puntFort: ''), isNull);
    expect(state.notices.where((notice) => notice.userId == 'admin' && notice.tipo == 'carerPending').single.titulo, 'Nova cangur pendent de validació');

    state.user = admin;
    final profile = state.profileFor('anna')!;
    expect(await state.saveCangurProfile(profile..activo = false, previouslyActive: true), isNull);
    expect(await state.saveCangurProfile(profile..activo = true, previouslyActive: false), isNull);
    expect(state.notices.where((notice) => notice.userId == 'anna' && notice.tipo == 'carerActive').single.titulo, 'El teu perfil ja està actiu');
  });

  testWidgets('the bell opens the tray', (tester) async {
    final state = AppState();
    state.user = state.users.firstWhere((user) => user.id == 'familia');
    final urgent = state.services.firstWhere((item) => item.tipoServicio == 'emergencia');
    await state.placeUrgentReserva(
      service: urgent,
      date: DateTime(2026, 12, 2),
      start: '18:00',
      end: '20:00',
      children: 1,
      address: 'Encamp',
      carers: [
        CangurProfile(userId: 'laia', nombre: 'Laia Serra', email: '', descripcionPersonal: '', tarifaPorHora: 0, servicios: const [], certificaciones: const [], idiomas: const [], week: const {}),
      ],
      total: 48,
    );
    state.user = state.users.firstWhere((user) => user.id == 'laia');
    await tester.pumpWidget(CangurApp(state: state));
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/cangur');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('notice-badge')), findsOneWidget);
    await tester.tap(find.byKey(const Key('notice-bell')));
    await tester.pumpAndSettle();
    expect(find.text("Nova sol·licitud d'urgència"), findsOneWidget);
  });
}
