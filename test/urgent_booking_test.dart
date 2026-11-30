import 'package:cangur_app/domain/availability.dart';
import 'package:cangur_app/main.dart';
import 'package:cangur_app/models/models.dart';
import 'package:cangur_app/screens/reserva_screen.dart';
import 'package:cangur_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the first carer to accept an urgent request locks it', () async {
    final state = AppState();
    final father = state.users.firstWhere((user) => user.role == UserRole.father);
    final laia = state.users.firstWhere((user) => user.id == 'laia');
    final anna = state.users.firstWhere((user) => user.id == 'anna');
    state.user = father;
    final service = state.services.firstWhere((item) => item.tipoServicio == 'emergencia');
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

    final booking = await state.placeUrgentReserva(
      service: service,
      date: DateTime(2026, 11, 3),
      start: '18:00',
      end: '20:30',
      children: 1,
      address: 'Encamp',
      carers: [carer('laia', 'Laia Serra'), carer('anna', 'Anna Costa')],
      total: 70,
    );
    expect(booking, isNotNull);
    expect(booking!.canguroId, isNull);
    expect(booking.estado, 'pendiente');

    state.user = laia;
    expect(state.bookingsForCurrent(), contains(booking));
    expect(await state.respondToBooking(booking, accept: true), isNull);
    expect(booking.estado, 'confirmada');
    expect(booking.canguroId, 'laia');

    state.user = anna;
    expect(state.bookingsForCurrent().where((item) => item.id == booking.id), isEmpty);
    expect(await state.respondToBooking(booking, accept: true), 'alreadyTaken');
  });

  test('urgent requests include carers who have no availability marked', () {
    final state = AppState();
    for (final profile in state.canguros) {
      profile.servicios = [];
      profile.week = {};
      profile.exceptions = [];
    }
    final offered = urgentRecipients(state.canguros);
    expect(offered.map((profile) => profile.userId), containsAll(['laia', 'marc', 'anna']));
  });

  testWidgets('urgent booking asks for a start up to 21:00 and a 30-minute duration', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    for (final profile in state.canguros) {
      profile.servicios = [];
      profile.week = {};
      profile.exceptions = [];
    }
    state.user = state.users.firstWhere((user) => user.email == 'familia@moncangur.ad');
    await tester.pumpWidget(CangurApp(state: state));
    tester.state<NavigatorState>(find.byType(Navigator)).push(MaterialPageRoute(builder: (_) => ReservaScreen(initialServiceId: 'emergencia')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continuar →'));
    await tester.pumpAndSettle();
    expect(find.text('Quantes criatures?'), findsOneWidget);
    await tester.tap(find.text('Continuar →'));
    await tester.pumpAndSettle();

    final today = DateUtils.dateOnly(DateTime.now());
    var day = today;
    bool open(DateTime date) {
      final current = DateUtils.dateOnly(date);
      return !current.isBefore(today) && current.difference(today).inDays <= 1;
    }

    if (!open(day)) day = today.add(const Duration(days: 1));
    expect(open(day), isTrue);
    await tester.tap(find.text('${day.day}'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar →'));
    await tester.pumpAndSettle();

    expect(find.textContaining('21:00'), findsWidgets);
    expect(find.textContaining('22:00'), findsWidgets);
    await tester.tap(find.text("Tria l'hora d'inici"));
    await tester.pumpAndSettle();
    expect(find.text('22:00'), findsNothing);
    expect(find.text('21:30'), findsNothing);
    await tester.tap(find.text('09:00'));
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar →'));
    await tester.pumpAndSettle();

    expect(find.text('2 h'), findsOneWidget);
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    expect(find.text('2 h 30 min'), findsOneWidget);
    await tester.tap(find.text('−'));
    await tester.pumpAndSettle();
    expect(find.text('2 h'), findsOneWidget);
    await tester.tap(find.text('−'));
    await tester.pumpAndSettle();
    expect(find.text('1 h'), findsNothing);
    expect(find.text('2 h'), findsOneWidget);

    await tester.tap(find.text('Continuar →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar →'));
    await tester.pumpAndSettle();
    expect(find.text('Todas las cangurs (3)'), findsNothing);
    expect(find.text('Totes les cangurs (3)'), findsOneWidget);
    await tester.tap(find.text('Enviar sol·licitud'));
    await tester.pumpAndSettle();

    expect(find.text('Sol·licitud enviada'), findsOneWidget);
    final sent = state.bookings.first;
    expect(sent.estado, 'pendiente');
    expect(sent.canguroId, isNull);
    expect(sent.candidatas, containsAll(['laia', 'marc', 'anna']));
    state.user = state.users.firstWhere((user) => user.id == 'marc');
    expect(state.bookingsForCurrent(), contains(sent));
  });
}
