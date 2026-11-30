import '../models/models.dart';

const _rows = <String, List<String>>{
  'tray': ['Notificacions', 'Notificaciones', 'Notifications', 'Notifications'],
  'empty': ['Encara no tens avisos.', 'Aún no tienes avisos.', 'You have no notifications yet.', 'Tu n’as pas encore de notifications.'],
  'markAll': ['Marcar tot com a llegit', 'Marcar todo como leído', 'Mark all as read', 'Tout marquer comme lu'],
  'finish': ['Finalitzar servei', 'Finalizar servicio', 'Finish service', 'Terminer le service'],
  'extra': ['Hores de més', 'Horas de más', 'Extra hours', 'Heures supplémentaires'],
  'extraHint': ['Minuts de més', 'Minutos de más', 'Extra minutes', 'Minutes en plus'],
  'save': ['Enviar', 'Enviar', 'Send', 'Envoyer'],
  'urgentRequest': ['Nova sol·licitud d\'urgència', 'Nueva solicitud de urgencia', 'New urgent request', 'Nouvelle demande urgente'],
  'urgentAdmin': ['Reserva d\'urgència pendent d\'acceptació', 'Reserva de urgencia pendiente de aceptación', 'Urgent booking waiting to be accepted', 'Réservation urgente en attente d’acceptation'],
  'urgentAcceptedAdmin': ['Urgència acceptada', 'Urgencia aceptada', 'Urgent booking accepted', 'Urgence acceptée'],
  'newBooking': ['Tens una nova reserva', 'Tienes una nueva reserva', 'You have a new booking', 'Tu as une nouvelle réservation'],
  'newBookingAdmin': ['Nova reserva', 'Nueva reserva', 'New booking', 'Nouvelle réservation'],
  'quoteRequest': ['Nova sol·licitud de pressupost', 'Nueva solicitud de presupuesto', 'New quote request', 'Nouvelle demande de devis'],
  'quoteSent': ['Pressupost enviat', 'Presupuesto enviado', 'Quote sent', 'Devis envoyé'],
  'message': ['Nou missatge', 'Nuevo mensaje', 'New message', 'Nouveau message'],
  'carerPending': ['Nova cangur pendent de validació', 'Nueva canguro pendiente de validación', 'New nanny waiting for approval', 'Nouvelle nounou en attente de validation'],
  'carerActive': ['El teu perfil ja està actiu', 'Tu perfil ya está activo', 'Your profile is now active', 'Ton profil est maintenant actif'],
  'rateService': ['Valora com ha anat el servei', 'Valora cómo ha ido el servicio', 'Rate how the service went', 'Évalue comment s’est passé le service'],
  'rateCarer': ['Valora la teva cangur', 'Valora a tu canguro', 'Rate your nanny', 'Évalue ta nounou'],
  'reviewAdmin': ['Nova valoració', 'Nueva valoración', 'New review', 'Nouvel avis'],
  'extraHours': ['Hores de més', 'Horas de más', 'Extra hours', 'Heures supplémentaires'],
};

String nt(AppLang lang, String key, [Map<String, String> vars = const {}]) {
  final row = _rows[key];
  var text = row == null ? key : row[lang.index];
  for (final entry in vars.entries) {
    text = text.replaceAll('{${entry.key}}', entry.value);
  }
  return text;
}

String noticeTitle(AppLang lang, String tipo, Map<String, String> datos) {
  if (tipo == 'urgentAccepted') return _acceptedTitle(lang, datos['name'] ?? '');
  return nt(lang, tipo);
}

String noticeBody(AppLang lang, String tipo, Map<String, String> datos) {
  final name = (datos['name'] ?? '').trim();
  final text = (datos['text'] ?? '').trim();
  switch (tipo) {
    case 'urgentRequest':
      return name.isEmpty ? nt(lang, tipo) : name;
    case 'urgentAdmin':
    case 'urgentAcceptedAdmin':
    case 'newBooking':
    case 'newBookingAdmin':
    case 'quoteRequest':
    case 'carerPending':
      return name;
    case 'quoteSent':
      return text.isEmpty ? nt(lang, tipo) : text;
    case 'message':
      return text.isEmpty ? nt(lang, tipo) : text;
    case 'reviewAdmin':
      final stars = datos['stars'] ?? '';
      return [name, if (stars.isNotEmpty) '$stars ★'].where((part) => part.isNotEmpty).join(' · ');
    case 'extraHours':
      final minutes = datos['minutes'] ?? '';
      return [name, if (minutes.isNotEmpty) '$minutes min'].where((part) => part.isNotEmpty).join(' · ');
    case 'urgentAccepted':
    case 'carerActive':
    case 'rateService':
    case 'rateCarer':
      return name;
    default:
      return text;
  }
}

String _acceptedTitle(AppLang lang, String name) {
  final who = name.trim();
  switch (lang) {
    case AppLang.ca:
      return 'Reserva confirmada: ${_catalanWho(who)} ha acceptat';
    case AppLang.es:
      return 'Reserva confirmada: $who ha aceptado';
    case AppLang.en:
      return 'Booking confirmed: $who has accepted';
    case AppLang.fr:
      return 'Réservation confirmée : $who a accepté';
  }
}

String _catalanWho(String name) {
  if (name.isEmpty) return 'la cangur';
  const vowels = 'aeiouàáèéíïòóúü';
  if (vowels.contains(name[0].toLowerCase())) return "l'$name";
  return name;
}
