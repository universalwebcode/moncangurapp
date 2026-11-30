import 'package:cangur_app/domain/availability.dart';
import 'package:cangur_app/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

Booking _booking({
  required String id,
  required String carerId,
  required String start,
  required String end,
  String estado = 'confirmada',
  String estadoPago = 'pagada',
  DateTime? date,
}) {
  return Booking(
    id: id,
    padreId: 'familia',
    padreNombre: 'Marta',
    tipoServicio: 'ocasional',
    fecha: date ?? DateTime(2026, 11, 3),
    horaInicio: start,
    horaFin: end,
    numeroNinos: 1,
    direccionServicio: 'Casa',
    canguroId: carerId,
    estado: estado,
    estadoPago: estadoPago,
  );
}

void main() {
  final date = DateTime(2026, 11, 3);

  test('a confirmed booking blocks an overlapping slot', () {
    final taken = cangurBusy(
      cangurId: 'laia',
      date: date,
      start: '16:00',
      end: '19:00',
      bookings: [_booking(id: 'r1', carerId: 'laia', start: '15:00', end: '18:00')],
    );
    expect(taken, isTrue);
  });

  test('a slot that starts when the other ends stays free', () {
    final taken = cangurBusy(
      cangurId: 'laia',
      date: date,
      start: '18:00',
      end: '20:00',
      bookings: [_booking(id: 'r1', carerId: 'laia', start: '15:00', end: '18:00')],
    );
    expect(taken, isFalse);
  });

  test('another day, another carer, or a cancelled booking stays free', () {
    final bookings = [
      _booking(id: 'r1', carerId: 'laia', start: '15:00', end: '18:00', date: DateTime(2026, 11, 4)),
      _booking(id: 'r2', carerId: 'marc', start: '15:00', end: '18:00'),
      _booking(id: 'r3', carerId: 'laia', start: '15:00', end: '18:00', estado: 'cancelada'),
      _booking(id: 'r4', carerId: 'laia', start: '15:00', end: '18:00', estadoPago: 'fallido'),
    ];
    expect(
      cangurBusy(cangurId: 'laia', date: date, start: '16:00', end: '17:00', bookings: bookings),
      isFalse,
    );
  });

  test('paying the same booking does not count as a clash', () {
    final taken = cangurBusy(
      cangurId: 'laia',
      date: date,
      start: '15:00',
      end: '18:00',
      bookings: [_booking(id: 'r1', carerId: 'laia', start: '15:00', end: '18:00')],
      exceptId: 'r1',
    );
    expect(taken, isFalse);
  });
}
