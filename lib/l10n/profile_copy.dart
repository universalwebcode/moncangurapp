import '../models/models.dart';

const _profile = <String, List<String>>{
  'step': ['Pas {n} de 4', 'Paso {n} de 4', 'Step {n} of 4', 'Étape {n} sur 4'],
  'hello': ['Hola! Comencem 👋', '¡Hola! Empezamos 👋', 'Hi! Let’s start 👋', 'Salut ! On commence 👋'],
  'helloSub': [
    'Necessitem aquestes dades per crear el perfil de la família.',
    'Necesitamos estos datos para crear el perfil de la familia.',
    'We need these details to create the family profile.',
    'Nous avons besoin de ces données pour créer le profil de la famille.',
  ],
  'familyName': ['Cognom de la família', 'Apellido de la familia', 'Family name', 'Nom de famille'],
  'familyHint': [
    'Per al contracte i la factura',
    'Para el contrato y la factura',
    'For the contract and the invoice',
    'Pour le contrat et la facture',
  ],
  'fullName': ['El teu nom complet', 'Tu nombre completo', 'Your full name', 'Ton nom complet'],
  'fullHint': ['Nom i cognoms', 'Nombre y apellidos', 'First and last name', 'Prénom et nom'],
  'relation': [
    'Quin parentiu tens amb el peque?',
    '¿Qué parentesco tienes con el peque?',
    'How are you related to the child?',
    'Quel est ton lien avec l’enfant ?',
  ],
  'relMare': ['Mare', 'Madre', 'Mother', 'Mère'],
  'relPare': ['Pare', 'Padre', 'Father', 'Père'],
  'relTutor': ['Tutor/a legal', 'Tutor/a legal', 'Legal guardian', 'Tuteur/tutrice'],
  'relAvi': ['Avi o àvia', 'Abuelo o abuela', 'Grandparent', 'Grand-parent'],
  'relAltre': ['Altre', 'Otro', 'Other', 'Autre'],
  'phone': ['Telèfon', 'Teléfono', 'Phone', 'Téléphone'],
  'phoneHint': ['+376 ···', '+376 ···', '+376 ···', '+376 ···'],
  'email': ['Correu', 'Correo', 'Email', 'E-mail'],
  'emailFrom': ['· del teu compte', '· de tu cuenta', '· from your account', '· de ton compte'],
  'serviceLang': [
    'En quin idioma preferiu el servei?',
    '¿En qué idioma preferís el servicio?',
    'Which language do you prefer for the service?',
    'Dans quelle langue préférez-vous le service ?',
  ],
  'langCa': ['Català', 'Català', 'Català', 'Català'],
  'langEs': ['Castellà', 'Castellano', 'Spanish', 'Espagnol'],
  'langEn': ['English', 'English', 'English', 'English'],
  'langFr': ['Français', 'Français', 'French', 'Français'],
  'continue': ['Continuar', 'Continuar', 'Continue', 'Continuer'],
  'where': ['On viviu?', '¿Dónde vivís?', 'Where do you live?', 'Où habitez-vous ?'],
  'whereSub': [
    'Ens ajuda a organitzar bé les visites.',
    'Nos ayuda a organizar bien las visitas.',
    'It helps us organise the visits.',
    'Ça nous aide à organiser les visites.',
  ],
  'address': ['Adreça completa', 'Dirección completa', 'Full address', 'Adresse complète'],
  'addressHint': [
    'Carrer, número, escala, pis',
    'Calle, número, escalera, piso',
    'Street, number, stair, floor',
    'Rue, numéro, escalier, étage',
  ],
  'parish': ['Parròquia', 'Parroquia', 'Parish', 'Paroisse'],
  'select': ['Selecciona...', 'Selecciona...', 'Select...', 'Sélectionne...'],
  'pets': ['Teniu animals a casa?', '¿Tenéis animales en casa?', 'Any pets at home?', 'Des animaux à la maison ?'],
  'no': ['No', 'No', 'No', 'Non'],
  'yes': ['Sí', 'Sí', 'Yes', 'Oui'],
  'petsHint': ['Quins? (gos, gat...)', '¿Cuáles? (perro, gato...)', 'Which ones? (dog, cat...)', 'Lesquels ? (chien, chat...)'],
  'kidsTitle': ['Els teus peques 🌱', 'Tus peques 🌱', 'Your little ones 🌱', 'Tes petits 🌱'],
  'kidsSub': [
    'Afegeix un bloc per cada infant. Només el bàsic ara.',
    'Añade un bloque por cada niño. Solo lo básico ahora.',
    'Add a block for each child. Just the basics for now.',
    'Ajoute un bloc par enfant. Seulement l’essentiel pour l’instant.',
  ],
  'kid': ['Infant {n}', 'Infante {n}', 'Child {n}', 'Enfant {n}'],
  'remove': ['Treure', 'Quitar', 'Remove', 'Retirer'],
  'kidName': ['Nom', 'Nombre', 'Name', 'Prénom'],
  'kidHint': ['Nom del peque', 'Nombre del peque', 'Child’s name', 'Prénom de l’enfant'],
  'birth': ['Data de naixement', 'Fecha de nacimiento', 'Date of birth', 'Date de naissance'],
  'day': ['Dia', 'Día', 'Day', 'Jour'],
  'month': ['Mes', 'Mes', 'Month', 'Mois'],
  'year': ['Any', 'Año', 'Year', 'Année'],
  'allergy': [
    'Alguna al·lèrgia o necessitat especial?',
    '¿Alguna alergia o necesidad especial?',
    'Any allergy or special need?',
    'Une allergie ou un besoin particulier ?',
  ],
  'allergyHint': [
    'Al·lèrgies, necessitats, observacions... el que hàgim de saber',
    'Alergias, necesidades, observaciones... lo que debamos saber',
    'Allergies, needs, notes... anything we should know',
    'Allergies, besoins, remarques... ce que nous devons savoir',
  ],
  'addKid': ['+ Afegir un altre infant', '+ Añadir otro niño', '+ Add another child', '+ Ajouter un autre enfant'],
  'almost': ['Gairebé fet ✨', 'Casi listo ✨', 'Almost done ✨', 'Presque fini ✨'],
  'almostSub': [
    'Dos apunts i creem el teu perfil.',
    'Dos apuntes y creamos tu perfil.',
    'Two notes and we create your profile.',
    'Deux précisions et nous créons ton profil.',
  ],
  'consent': [
    "Consentiment d'imatge dels menors",
    'Consentimiento de imagen de los menores',
    'Consent for images of the children',
    'Consentement à l’image des enfants',
  ],
  'consentCorp': [
    'Ús corporatiu sense mostrar la cara',
    'Uso corporativo sin mostrar la cara',
    'Corporate use without showing the face',
    'Usage interne sans montrer le visage',
  ],
  'consentCorpSub': [
    'Podem fer servir imatges sense res que identifiqui el menor.',
    'Podemos usar imágenes sin nada que identifique al menor.',
    'We may use images with nothing that identifies the child.',
    'Nous pouvons utiliser des images sans rien qui identifie l’enfant.',
  ],
  'consentChat': [
    'Només compartir amb mi pel xat',
    'Solo compartir conmigo por el chat',
    'Only share with me in the chat',
    'Partager uniquement avec moi dans le chat',
  ],
  'consentChatSub': [
    "La canguro us envia fotos només a vosaltres, dins l'app.",
    'La canguro os envía fotos solo a vosotros, dentro de la app.',
    'The nanny sends photos only to you, inside the app.',
    'La nounou vous envoie des photos uniquement dans l’app.',
  ],
  'consentNone': ['Cap imatge', 'Ninguna imagen', 'No images', 'Aucune image'],
  'consentNoneSub': [
    'No autoritzo fer ni compartir cap foto ni vídeo.',
    'No autorizo hacer ni compartir ninguna foto ni vídeo.',
    'I do not allow any photo or video to be taken or shared.',
    'Je n’autorise aucune photo ni vidéo.',
  ],
  'source': ['Com ens vau conèixer?', '¿Cómo nos conocisteis?', 'How did you hear about us?', 'Comment nous avez-vous connus ?'],
  'optional': ['· opcional', '· opcional', '· optional', '· facultatif'],
  'srcIg': ['Instagram', 'Instagram', 'Instagram', 'Instagram'],
  'srcRec': ['Recomanació', 'Recomendación', 'Recommendation', 'Recommandation'],
  'srcGoogle': ['Google', 'Google', 'Google', 'Google'],
  'srcKnew': ['Ja us coneixia', 'Ya os conocía', 'I already knew you', 'Je vous connaissais déjà'],
  'idDoc': ["Document d'identitat", 'Documento de identidad', 'Identity document', 'Pièce d’identité'],
  'idFor': ['· per al contracte', '· para el contrato', '· for the contract', '· pour le contrat'],
  'idType': ['Tipus...', 'Tipo...', 'Type...', 'Type...'],
  'passport': ['Passaport', 'Pasaporte', 'Passport', 'Passeport'],
  'dni': ['DNI', 'DNI', 'ID card', 'Carte d’identité'],
  'idNumber': ['Número', 'Número', 'Number', 'Numéro'],
  'nationality': ['Nacionalitat', 'Nacionalidad', 'Nationality', 'Nationalité'],
  'idHint': [
    'El necessitem per facturar. El pots consultar i canviar a Mi perfil.',
    'Lo necesitamos para facturar. Puedes consultarlo y cambiarlo en Mi perfil.',
    'We need it to invoice. You can view and change it in My profile.',
    'Nous en avons besoin pour facturer. Tu peux le consulter et le modifier dans Mon profil.',
  ],
  'create': ['Crear el meu perfil', 'Crear mi perfil', 'Create my profile', 'Créer mon profil'],
  'doneTitle': ['Perfil creat!', '¡Perfil creado!', 'Profile created!', 'Profil créé !'],
  'doneSub': [
    'Ja pots reservar amb el nostre equip. Us donem la benvinguda a Mon Cangur.',
    'Ya puedes reservar con nuestro equipo. Te damos la bienvenida a Mon Cangur.',
    'You can now book with our team. Welcome to Mon Cangur.',
    'Tu peux réserver avec notre équipe. Bienvenue chez Mon Cangur.',
  ],
  'enterApp': ["Entrar a l'app →", 'Entrar en la app →', 'Enter the app →', 'Entrer dans l’app →'],
  'familyData': ['Dades de la família', 'Datos de la familia', 'Family details', 'Données de la famille'],
  'surname': ['Cognom família', 'Apellido familia', 'Family name', 'Nom de famille'],
  'relationLabel': ['Parentiu', 'Parentesco', 'Relation', 'Lien'],
  'yourName': ['El teu nom', 'Tu nombre', 'Your name', 'Ton nom'],
  'preferredLang': ['Idioma preferit', 'Idioma preferido', 'Preferred language', 'Langue préférée'],
  'myKids': ['Els meus infants', 'Mis niños', 'My children', 'Mes enfants'],
  'addInfant': ['+ Afegir infant', '+ Añadir niño', '+ Add child', '+ Ajouter un enfant'],
  'saveChanges': ['Desar canvis', 'Guardar cambios', 'Save changes', 'Enregistrer'],
  'saved': ['Canvis desats ✓', 'Cambios guardados ✓', 'Changes saved ✓', 'Modifications enregistrées ✓'],
  'noAllergy': ['Sense al·lèrgies', 'Sin alergias', 'No allergies', 'Sans allergies'],
  'allergyTag': ['Al·lèrgia', 'Alergia', 'Allergy', 'Allergie'],
  'imageChat': ['Imatge: només xat', 'Imagen: solo chat', 'Image: chat only', 'Image : chat seulement'],
  'imageCorp': ['Imatge: ús corporatiu', 'Imagen: uso corporativo', 'Image: corporate use', 'Image : usage interne'],
  'imageNone': ['Imatge: cap', 'Imagen: ninguna', 'Image: none', 'Image : aucune'],
  'newKid': ['Nou infant', 'Nuevo niño', 'New child', 'Nouvel enfant'],
  'fillKid': ['Completa les dades', 'Completa los datos', 'Fill in the details', 'Complète les données'],
  'oneYear': ['1 any', '1 año', '1 year', '1 an'],
  'manyYears': ['{n} anys', '{n} años', '{n} years', '{n} ans'],
  'editKid': ['Editar infant', 'Editar niño', 'Edit child', 'Modifier l’enfant'],
  'changePhoto': ['Canviar foto', 'Cambiar foto', 'Change photo', 'Changer la photo'],
  'required': [
    'Omple tots els camps obligatoris per continuar.',
    'Rellena todos los campos obligatorios para continuar.',
    'Fill in every required field to continue.',
    'Remplis tous les champs obligatoires pour continuer.',
  ],
  'missing': [
    'Per continuar, omple: {fields}.',
    'Para continuar, rellena: {fields}.',
    'To continue, fill in: {fields}.',
    'Pour continuer, remplis : {fields}.',
  ],
};

const profileParishes = [
  'Canillo (AD100)',
  'Encamp (AD200)',
  'Ordino (AD300)',
  'La Massana (AD400)',
  'Andorra la Vella (AD500)',
  'Sant Julià de Lòria (AD600)',
  'Escaldes-Engordany (AD700)',
];

String pt(AppLang lang, String key) {
  final row = _profile[key];
  if (row == null || row.length != 4) return key;
  return row[lang.index];
}

String ptStep(AppLang lang, int step) => pt(lang, 'step').replaceAll('{n}', '$step');

String ptKid(AppLang lang, int index) => pt(lang, 'kid').replaceAll('{n}', '$index');

/// A child birth date needs a real day, month and year, not in the future.
bool profileBirthComplete(int? day, int? month, int? year) {
  if (day == null || month == null || year == null) return false;
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return false;
  final today = DateTime.now();
  return !date.isAfter(DateTime(today.year, today.month, today.day));
}

List<String> profileMonths(AppLang lang) {
  const months = <List<String>>[
    ['Gener', 'Enero', 'January', 'Janvier'],
    ['Febrer', 'Febrero', 'February', 'Février'],
    ['Març', 'Marzo', 'March', 'Mars'],
    ['Abril', 'Abril', 'April', 'Avril'],
    ['Maig', 'Mayo', 'May', 'Mai'],
    ['Juny', 'Junio', 'June', 'Juin'],
    ['Juliol', 'Julio', 'July', 'Juillet'],
    ['Agost', 'Agosto', 'August', 'Août'],
    ['Setembre', 'Septiembre', 'September', 'Septembre'],
    ['Octubre', 'Octubre', 'October', 'Octobre'],
    ['Novembre', 'Noviembre', 'November', 'Novembre'],
    ['Desembre', 'Diciembre', 'December', 'Décembre'],
  ];
  return [for (final month in months) month[lang.index]];
}
