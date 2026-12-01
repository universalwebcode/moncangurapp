import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Client config for the Firebase project `moncangur`.
class RecoveredFirebaseOptions {
  static const apiKey = 'AIzaSyCfoslyNEHX0rnNVhxAzSPZ0TmS3cbqn_U';
  static const appId = '1:922984930491:web:868fcf23a210b30a6f1d9e';
  static const messagingSenderId = '922984930491';
  static const projectId = 'moncangur';
  static const authDomain = 'moncangur.firebaseapp.com';
  static const storageBucket = 'moncangur.firebasestorage.app';
}

FirebaseOptions get firebaseOptions {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return const FirebaseOptions(
      apiKey: 'AIzaSyBFznHM9hYAO4-l2Qb2QpBvTvaI0Bhnwo8',
      appId: '1:922984930491:android:ad4ada6089f3bd9f6f1d9e',
      messagingSenderId: RecoveredFirebaseOptions.messagingSenderId,
      projectId: RecoveredFirebaseOptions.projectId,
      storageBucket: RecoveredFirebaseOptions.storageBucket,
    );
  }
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    return const FirebaseOptions(
      apiKey: 'AIzaSyBvHzOnesr-_7HJxEGZTcYoALE6q_Iyz4s',
      appId: '1:922984930491:ios:0cb62c7f1cc554e66f1d9e',
      messagingSenderId: RecoveredFirebaseOptions.messagingSenderId,
      projectId: RecoveredFirebaseOptions.projectId,
      storageBucket: RecoveredFirebaseOptions.storageBucket,
      iosBundleId: 'ad.moncangur.app',
      iosClientId: '922984930491-5c63hdad9kcqaruailgo0e0llvrs8vto.apps.googleusercontent.com',
    );
  }
  return const FirebaseOptions(
    apiKey: RecoveredFirebaseOptions.apiKey,
    appId: RecoveredFirebaseOptions.appId,
    messagingSenderId: RecoveredFirebaseOptions.messagingSenderId,
    projectId: RecoveredFirebaseOptions.projectId,
    authDomain: RecoveredFirebaseOptions.authDomain,
    storageBucket: RecoveredFirebaseOptions.storageBucket,
  );
}

/// Firestore collections and fields named in the compiled client.
const recoveredCollections = <String, List<String>>{
  'users': [
    'nombre',
    'email',
    'role',
    'telefono',
    'direccion',
    'idiomasCanguro',
    'contactoEmergencia',
  ],
  'servicios': [
    'nombre',
    'descripcion',
    'image',
    'tipoServicio',
    'igi',
    'tarifaBase',
    'tarifaConIGI',
    'tarifasPorNinos',
    'tarifasPorNinosConIGI',
    'gestionTelefonica',
    'requiereAprobacion',
    'requiereFormulario',
  ],
  'perfiles_canguro': [
    'userId',
    'active',
    'disponible',
    'disponibilidad',
    'descripcionPersonal',
    'tarifaPorHora',
    'servicios',
    'certificaciones',
    'idiomas',
  ],
  'perfiles_padre': ['userId', 'idiomasCanguro', 'contactoEmergencia'],
  'reservas': [
    'padreId',
    'canguroId',
    'fechaServicio',
    'horaInicio',
    'horaFin',
    'numeroNinos',
    'direccionServicio',
    'tipoServicio',
    'estado',
    'estadoPago',
    'urlRedsys',
  ],
  'disponibilidad': ['userId', 'franjas', 'disponible'],
  'excepciones_disponibilidad': ['userId', 'fecha', 'disponible', 'franjas'],
  'reviews': [
    'padreId',
    'canguroId',
    'reservaId',
    'rating',
    'comentario',
    'puntualidad',
    'trato',
    'profesionalismo',
  ],
};
