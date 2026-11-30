import 'package:cangur_app/main.dart';
import 'package:cangur_app/models/models.dart';
import 'package:cangur_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an opened support chat stays read when the same message reloads', () async {
    final state = AppState();
    state.user = state.users.firstWhere((user) => user.email == 'admin@moncangur.ad');
    final when = DateTime.utc(2026, 11, 2, 15);
    ChatPreview pending(String text, DateTime at) {
      return ChatPreview(
        reservaId: 'atencio-hidden',
        chatId: 'atencio-hidden',
        ultimoMensaje: text,
        ultimoMensajeFecha: at,
        vistoPor: const ['hidden'],
      );
    }

    state.chatPreviews['atencio-hidden'] = pending('Hola', when);
    expect(state.pendingSupportCount(), 1);
    await state.markChatSeen('atencio-hidden');
    expect(state.pendingSupportCount(), 0);

    state.replaceChatPreviews({'atencio-hidden': pending('Hola', when)});
    expect(state.pendingSupportCount(), 0);

    state.replaceChatPreviews({'atencio-hidden': pending('Un altre missatge', when.add(const Duration(minutes: 5)))});
    expect(state.pendingSupportCount(), 1);
  });

  testWidgets('a support chat from outside the family list can be marked read', (tester) async {
    await tester.binding.setSurfaceSize(const Size(500, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final state = AppState();
    state.user = state.users.firstWhere((user) => user.email == 'admin@moncangur.ad');
    final when = DateTime.utc(2026, 11, 2, 15, 30);
    state.chatPreviews['atencio-hidden'] = ChatPreview(
      reservaId: 'atencio-hidden',
      chatId: 'atencio-hidden',
      ultimoMensaje: 'Missatge amagat',
      ultimoMensajeFecha: when,
      vistoPor: const ['hidden'],
    );
    await tester.pumpWidget(CangurApp(state: state));
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/admin');
    await tester.pumpAndSettle();

    expect(find.text('Tens 1 xats pendents de llegir'), findsOneWidget);
    await tester.tap(find.text('Tens 1 xats pendents de llegir'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Família')).dy, lessThan(tester.getTopLeft(find.text('Marta Riba')).dy));
    expect(find.text('Pendent'), findsOneWidget);

    await tester.tap(find.text('Família'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chevron_left).hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Pendent'), findsNothing);

    state.replaceChatPreviews({
      'atencio-hidden': ChatPreview(
        reservaId: 'atencio-hidden',
        chatId: 'atencio-hidden',
        ultimoMensaje: 'Missatge amagat',
        ultimoMensajeFecha: when,
        vistoPor: const ['hidden'],
      ),
    });
    await tester.pump();
    expect(find.text('Pendent'), findsNothing);
    expect(state.pendingSupportCount(), 0);
  });
}
