import '../models/models.dart';

const _rows = <String, List<String>>{
  'empty': [
    'Encara no hi ha cap conversa',
    'Todavía no hay ninguna conversación',
    'There is no conversation yet',
    'Il n’y a pas encore de conversation',
  ],
  'chatLocked': [
    'El xat s\'obre quan el servei està confirmat i pagat.',
    'El chat se abre cuando el servicio está confirmado y pagado.',
    'The chat opens once the service is confirmed and paid.',
    'Le chat s’ouvre quand le service est confirmé et payé.',
  ],
  'emptySub': [
    'La conversa apareix aquí quan tu o la cangur envieu el primer missatge des de Les meves reserves.',
    'La conversación aparece aquí cuando tú o la canguro enviáis el primer mensaje desde Mis reservas.',
    'The conversation shows up here after you or the nanny send the first message from My bookings.',
    'La discussion apparaît ici quand toi ou la nounou envoyez le premier message depuis Mes réservations.',
  ],
  'emptySubCarer': [
    'La conversa apareix aquí quan tu o la família envieu el primer missatge des de Les meves reserves.',
    'La conversación aparece aquí cuando tú o la familia enviáis el primer mensaje desde Mis reservas.',
    'The conversation shows up here after you or the family send the first message from My bookings.',
    'La discussion apparaît ici quand toi ou la famille envoyez le premier message depuis Mes réservations.',
  ],
  'privCarer': [
    'Conversa amb **la família** d’aquesta reserva. Per seguretat i qualitat del servei, l’equip de Mon Cangur també hi pot accedir.',
    'Conversación con **la familia** de esta reserva. Por seguridad y calidad del servicio, el equipo de Mon Cangur también puede acceder.',
    'Conversation with **the family** for this booking. For safety and service quality, the Mon Cangur team can also access it.',
    'Conversation avec **la famille** de cette réservation. Pour la sécurité et la qualité du service, l’équipe de Mon Cangur peut aussi y accéder.',
  ],
  'theFamily': ['La família', 'La familia', 'The family', 'La famille'],
  'xat': ['Xat', 'Chat', 'Chat', 'Discussion'],
  'openThread': ['Xat família i cangur', 'Chat familia y canguro', 'Family and nanny chat', 'Discussion famille et nounou'],
  'conversations': ['Converses', 'Conversaciones', 'Conversations', 'Discussions'],
  'inboxNote': [
    'Les converses amb les famílies són per a cada reserva. Per seguretat, l\'equip de Mon Cangur també hi pot accedir.',
    'Las conversaciones con las familias son para cada reserva. Por seguridad, el equipo de Mon Cangur también puede acceder.',
    'Conversations with families are for each booking. For safety, the Mon Cangur team can also access them.',
    'Les discussions avec les familles sont pour chaque réservation. Pour la sécurité, l’équipe de Mon Cangur peut aussi y accéder.',
  ],
  'team': ['Mon Cangur', 'Mon Cangur', 'Mon Cangur', 'Mon Cangur'],
  'equip': ['Equip', 'Equipo', 'Team', 'Équipe'],
  'teamStatus': [
    'Equip · atenció a la cangur',
    'Equipo · atención a la canguro',
    'Team · nanny support',
    'Équipe · aide à la nounou',
  ],
  'privTeam': [
    'Conversa **amb l\'equip** de Mon Cangur. Les famílies no hi tenen accés.',
    'Conversación **con el equipo** de Mon Cangur. Las familias no tienen acceso.',
    'Conversation **with the Mon Cangur team**. Families cannot access it.',
    'Conversation **avec l’équipe** de Mon Cangur. Les familles n’y ont pas accès.',
  ],
  'reservaStatus': ['Reserva {when}', 'Reserva {when}', 'Booking {when}', 'Réservation {when}'],
  'start': [
    'Comença la conversa',
    'Empieza la conversación',
    'Start the conversation',
    'Commencer la discussion',
  ],
  'yourCangur': ['La teva cangur', 'Tu canguro', 'Your nanny', 'Ta nounou'],
  'priv': [
    'Conversa entre tu i **la teva cangur** per a la reserva activa. Per seguretat i qualitat del servei, l’equip de Mon Cangur també hi pot accedir.',
    'Conversación entre tú y **tu canguro** para la reserva activa. Por seguridad y calidad del servicio, el equipo de Mon Cangur también puede acceder.',
    'Conversation between you and **your nanny** for the active booking. For safety and service quality, the Mon Cangur team can also access it.',
    'Conversation entre toi et **ta nounou** pour la réservation active. Pour la sécurité et la qualité du service, l’équipe de Mon Cangur peut aussi y accéder.',
  ],
  'today': ['Avui', 'Hoy', 'Today', 'Aujourd’hui'],
  'placeholder': ['Escriu un missatge...', 'Escribe un mensaje...', 'Write a message...', 'Écris un message...'],
  'permGreenH': [
    'Fotos permeses · liberades',
    'Fotos permitidas · liberadas',
    'Photos allowed · released',
    'Photos autorisées · libérées',
  ],
  'permGreenD': [
    'Podeu compartir fotos en aquest xat. La família autoritza que Mon Cangur les faci servir per a comunicació i màrqueting, sempre sense identificar l’infant.',
    'Podéis compartir fotos en este chat. La familia autoriza que Mon Cangur las use para comunicación y marketing, siempre sin identificar al niño.',
    'You can share photos in this chat. The family allows Mon Cangur to use them for communication and marketing, always without identifying the child.',
    'Vous pouvez partager des photos dans cette discussion. La famille autorise Mon Cangur à les utiliser pour la communication et le marketing, toujours sans identifier l’enfant.',
  ],
  'permYellowH': [
    'Fotos només per a la família',
    'Fotos solo para la familia',
    'Photos for the family only',
    'Photos uniquement pour la famille',
  ],
  'permYellowD': [
    'Podeu compartir fotos en aquest xat, però només per a la família. Mon Cangur no les farà servir per a res més.',
    'Podéis compartir fotos en este chat, pero solo para la familia. Mon Cangur no las usará para nada más.',
    'You can share photos in this chat, but only for the family. Mon Cangur will not use them for anything else.',
    'Vous pouvez partager des photos dans cette discussion, mais seulement pour la famille. Mon Cangur ne les utilisera pour rien d’autre.',
  ],
  'permRedH': ['Sense fotos', 'Sin fotos', 'No photos', 'Sans photos'],
  'permRedD': [
    'En aquest xat no es poden fer ni compartir fotos de l’infant.',
    'En este chat no se pueden hacer ni compartir fotos del niño.',
    'Photos of the child cannot be taken or shared in this chat.',
    'Dans cette discussion, aucune photo de l’enfant ne peut être prise ni partagée.',
  ],
  'photoKids': [
    'Fotos dels infants: {text}',
    'Fotos de los niños: {text}',
    'Photos of the children: {text}',
    'Photos des enfants : {text}',
  ],
  'photoChat': [
    'Només al xat amb la família',
    'Solo en el chat con la familia',
    'Only in the chat with the family',
    'Uniquement dans le chat avec la famille',
  ],
  'photoCorp': [
    'Ús corporatiu sense mostrar la cara',
    'Uso corporativo sin mostrar la cara',
    'Corporate use without showing the face',
    'Usage corporate sans montrer le visage',
  ],
  'photoNone': [
    'No autoritza fotos dels infants',
    'No autoriza fotos de los niños',
    'Does not allow photos of the children',
    'N’autorise pas de photos des enfants',
  ],
  'sendFailed': [
    'No s\'ha pogut enviar. Torna-ho a provar.',
    'No se ha podido enviar. Inténtalo de nuevo.',
    'Could not send. Try again.',
    'Envoi impossible. Réessaie.',
  ],
  'camera': ['Càmera', 'Cámara', 'Camera', 'Appareil photo'],
  'gallery': ['Galeria', 'Galería', 'Gallery', 'Galerie'],
  'photoBig': [
    'La foto és massa gran per enviar-la.',
    'La foto es demasiado grande para enviarla.',
    'The photo is too large to send.',
    'La photo est trop grande pour être envoyée.',
  ],
  'fileBig': [
    'El document és massa gran per enviar-lo.',
    'El documento es demasiado grande para enviarlo.',
    'The document is too large to send.',
    'Le document est trop grand pour être envoyé.',
  ],
};

String cx(AppLang lang, String key) {
  final row = _rows[key];
  if (row == null || row.length != 4) return key;
  return row[lang.index];
}

bool serviceChatOpen(Booking booking) {
  final paid = booking.estadoPago == 'pagada' || booking.estadoPago == 'pagado';
  return booking.estado == 'confirmada' && paid;
}

bool chatHasText(ChatPreview? preview) {
  return preview != null && preview.ultimoMensaje.trim().isNotEmpty;
}

/// Unread conversations first, then the latest message.
int compareChatBookings(Booking a, Booking b, Map<String, ChatPreview> previews, String userId) {
  final left = previews[a.id];
  final right = previews[b.id];
  final unreadA = left?.pendingFor(userId) ?? false;
  final unreadB = right?.pendingFor(userId) ?? false;
  if (unreadA != unreadB) return unreadA ? -1 : 1;
  final atA = left?.ultimoMensajeFecha ?? DateTime.fromMillisecondsSinceEpoch(0);
  final atB = right?.ultimoMensajeFecha ?? DateTime.fromMillisecondsSinceEpoch(0);
  final byTime = atB.compareTo(atA);
  if (byTime != 0) return byTime;
  return a.id.compareTo(b.id);
}
