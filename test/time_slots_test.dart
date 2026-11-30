import 'package:cangur_app/domain/time_slots.dart';
import 'package:cangur_app/main.dart';
import 'package:cangur_app/screens/cangur_availability_screen.dart';
import 'package:cangur_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('booking clocks include 15-minute steps through midnight', () {
    expect(serviceSlots.first, '06:00');
    expect(serviceSlots, contains('06:15'));
    expect(serviceSlots, contains('18:30'));
    expect(serviceSlots.last, '24:00');
  });

  test('urgent starts stop at 21:00 on the half hour', () {
    expect(urgentStartSlots.first, '08:00');
    expect(urgentStartSlots, contains('21:00'));
    expect(urgentStartSlots, isNot(contains('21:30')));
    expect(urgentStartSlots, isNot(contains('22:00')));
    expect(urgentStartSlots, isNot(contains('07:30')));
    expect(urgentStartAllowed('21:00'), isTrue);
    expect(urgentStartAllowed('22:00'), isFalse);
  });

  test('each availability shift only lists its own hours', () {
    expect(shiftSlots('mati').first, '06:00');
    expect(shiftSlots('mati').last, '14:00');
    expect(shiftSlots('mati'), isNot(contains('05:45')));
    expect(shiftSlots('mati'), isNot(contains('14:15')));

    expect(shiftSlots('tarda').first, '14:00');
    expect(shiftSlots('tarda').last, '22:00');
    expect(shiftSlots('tarda'), isNot(contains('13:45')));
    expect(shiftSlots('tarda'), isNot(contains('22:15')));

    expect(shiftSlots('nit').first, '22:00');
    expect(shiftSlots('nit'), contains('00:00'));
    expect(shiftSlots('nit'), contains('23:45'));
    expect(shiftSlots('nit').last, '06:00');
    expect(shiftSlots('nit'), isNot(contains('21:45')));
    expect(shiftSlots('nit'), isNot(contains('06:15')));

    expect(shiftOrderOk('mati', '06:00', '14:00'), isTrue);
    expect(shiftOrderOk('mati', '13:00', '06:00'), isFalse);
    expect(shiftOrderOk('tarda', '14:00', '22:00'), isTrue);
    expect(shiftOrderOk('nit', '22:00', '06:00'), isTrue);
    expect(shiftOrderOk('nit', '23:00', '02:00'), isTrue);
    expect(shiftOrderOk('nit', '05:00', '22:00'), isFalse);

    expect(orderedShift('mati', '09:00', '17:00', movedStart: false), ('09:00', '14:00'));
    expect(orderedShift('nit', '23:00', '02:00', movedStart: true), ('23:00', '02:00'));
  });

  testWidgets('the morning menu hides hours outside 06:00–14:00', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    state.user = state.users.firstWhere((user) => user.id == 'laia');
    await tester.pumpWidget(CangurApp(state: state));
    tester.state<NavigatorState>(find.byType(Navigator)).push(MaterialPageRoute(builder: (_) => const CangurAvailabilityScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('09:00'));
    await tester.pumpAndSettle();
    expect(find.text('06:00'), findsWidgets);
    expect(find.text('08:00'), findsWidgets);
    expect(find.text('14:00'), findsWidgets);
    expect(find.text('05:45'), findsNothing);
    expect(find.text('14:15'), findsNothing);
    expect(find.text('16:00'), findsNothing);
  });

  test('duration text keeps the minutes', () {
    expect(formatDuration(120), '2 h');
    expect(formatDuration(150), '2 h 30 min');
    expect(formatDuration(195), '3 h 15 min');
  });
}
