import 'dart:typed_data';

import 'package:cangur_app/main.dart';
import 'package:cangur_app/models/models.dart';
import 'package:cangur_app/state/app_state.dart';
import 'package:cangur_app/widgets/chat_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sending a quote document keeps the pdf', () async {
    final state = AppState();
    state.user = state.users.firstWhere((user) => user.email == 'admin@moncangur.ad');
    final error = await state.sendChatMessage(
      chatId: 'atencio-familia',
      reservaId: 'atencio-familia',
      texto: 'pressupost.pdf',
      fileBytes: Uint8List.fromList([1, 2, 3, 4]),
      contentType: 'application/pdf',
      fileName: 'pressupost.pdf',
    );
    expect(error, isNull);
    final message = state.messagesFor('atencio-familia').single;
    expect(message.tipo, 'file');
    expect(message.texto, 'pressupost.pdf');
    expect(message.imageUrl.startsWith('data:application/pdf;base64,'), isTrue);
    expect(chatIsFile(message), isTrue);
    expect(chatFileName(message), 'pressupost.pdf');
  });

  testWidgets('a quote request shows its fields and can be marked answered', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    state.user = state.users.firstWhere((user) => user.email == 'admin@moncangur.ad');
    final booking = Booking(
      id: 'q-event',
      padreId: 'familia',
      padreNombre: 'Marta Riba',
      tipoServicio: 'eventos',
      fecha: DateTime(2026, 12, 20),
      horaInicio: '17:00',
      horaFin: '20:00',
      numeroNinos: 1,
      direccionServicio: 'Carrer Major',
      estado: 'presupuesto',
      notas: "Tipus d'esdeveniment: Aniversari infantil\nDes de: 17:00\nOn: Carrer Major",
    );
    state.bookings.add(booking);
    await tester.pumpWidget(CangurApp(state: state));
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/admin');
    await tester.pumpAndSettle();

    expect(find.text('Pendents (1)'), findsOneWidget);
    expect(find.text('Respostes (0)'), findsOneWidget);
    await tester.tap(find.textContaining('Marta Riba'));
    await tester.pumpAndSettle();
    expect(find.text("Tipus d'esdeveniment"), findsOneWidget);
    expect(find.text('Aniversari infantil'), findsOneWidget);
    expect(find.text('Carrer Major'), findsWidgets);
    await tester.tap(find.byKey(const Key('quote-answered')));
    await tester.pumpAndSettle();

    expect(booking.estado, 'respondida');
    expect(find.text('Sol·licitud marcada com a resposta'), findsOneWidget);
    expect(find.text('Pendents (0)'), findsWidgets);
    await tester.tap(find.text('Respostes (1)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Marta Riba'), findsOneWidget);
    expect(find.text('RESPOSTA'), findsOneWidget);
  });
}
