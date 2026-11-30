import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../data/team_cangurs.dart';
import '../domain/availability.dart';
import '../models/models.dart';

class AccountFailure implements Exception {
  const AccountFailure(this.code);
  final String code;
}

abstract class AccountGateway {
  Future<AppUser> signIn({required String email, required String password});
  Future<void> register({required String email, required String password, required String idioma});
  Future<void> resetPassword(String email);
  Future<void> saveFatherProfile({
    required String uid,
    required String displayName,
    required String telefono,
    required String direccion,
    required String idioma,
    required Map<String, Object?> perfil,
  });
  Future<List<ServiceOffer>> loadServices();
  Future<List<CangurProfile>> loadCanguros();
  Future<List<AppUser>> loadFathers();
  Future<void> ensureTeamCanguros();
  Future<List<Booking>> loadReservas({required String userId, required UserRole role});
  Future<void> saveCangurProfile({
    required String uid,
    required String displayName,
    required bool active,
    required String descripcion,
    required int years,
    required List<String> servicios,
    required List<String> habilidades,
    required List<String> certificaciones,
    required Map<String, DayAvailability> week,
    String rol = '',
    List<String> idiomas = const [],
    String qui = '',
    String trayectoria = '',
    String agrada = '',
    String puntFort = '',
    String? photoUrl,
    List<String> fotos = const [],
    Map<String, BioCopy> bios = const {},
  });
  Future<void> saveAvailability({required String uid, required List<AvailabilityException> days});
  Future<void> saveCangurIntro({
    required String uid,
    required String displayName,
    required String rol,
    required List<String> idiomas,
    required String qui,
    required String trayectoria,
    required String agrada,
    required String puntFort,
    required bool activo,
    String? photoUrl,
  });
  Future<void> markCangurProfileComplete(String uid);
  Future<String> saveReserva({
    required String padreId,
    required String padreNombre,
    required String tipoServicio,
    required DateTime fecha,
    required String horaInicio,
    required String horaFin,
    required int numeroNinos,
    required String direccion,
    required String canguroId,
    required String canguroNombre,
    required double total,
    required String servicioId,
    required double duracionHoras,
    required String notas,
    String estado = 'pendiente',
    List<String> candidatas = const [],
  });
  Future<List<Booking>> loadOpenUrgent(String userId);
  Future<bool> acceptUrgentReserva({required String id, required String canguroId, required String canguroNombre});
  Future<void> declineUrgentReserva({required String id, required String canguroId});
  Future<void> updateReservaEstado({required String id, required String estado});
  Future<void> markReservaPagada({required String id});
  Future<List<Booking>> loadBookingsForCanguros(List<String> canguroIds);
  Future<Map<String, ChatPreview>> loadChatPreviews({required String userId, required UserRole role});
  Stream<Map<String, ChatPreview>> watchChatPreviews({required String userId, required UserRole role});
  Future<void> markChatSeen({required String chatId, required String userId});
  Future<void> savePushToken(String token);
  Future<String> ensureChat({
    required String reservaId,
    required String padreId,
    required String canguroId,
    required String userId,
  });
  Stream<List<ChatMessage>> watchMessages(String chatId);
  Future<String> sendChatMessage({
    required String chatId,
    required String remitenteId,
    required String texto,
    required String imageUrl,
    Uint8List? fileBytes,
    String contentType = '',
    String fileName = '',
  });
  Future<List<Review>> loadReviews({required String userId, bool forCarer = false});
  Future<void> saveReview(Review review);
  Future<List<String>> loadAdminIds();
  Future<void> saveNotices(List<AppNotice> notices);
  Stream<List<AppNotice>> watchNotices(String userId);
  Future<void> markNoticeRead(String id);
  Future<void> closeNotices({required String reservaId, required String tipo});
  Future<void> signOut();
  Future<AppUser?> loadUser(String uid);
}

class FirebaseAccountGateway implements AccountGateway {
  @override
  Future<AppUser> signIn({required String email, required String password}) async {
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
      final uid = cred.user?.uid;
      if (uid == null) throw const AccountFailure('wrongCredentials');
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = snap.data();
      if (!snap.exists || data == null) {
        await FirebaseAuth.instance.signOut();
        throw const AccountFailure('profileMissing');
      }
      if (data['activo'] == false) {
        await FirebaseAuth.instance.signOut();
        throw const AccountFailure('accountInactive');
      }
      return appUserFromFirestore(uid, data, email);
    } on AccountFailure {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw AccountFailure(authFailureCode(error.code));
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> register({required String email, required String password, required String idioma}) async {
    UserCredential cred;
    try {
      cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (error) {
      throw AccountFailure(authFailureCode(error.code));
    }
    final uid = cred.user?.uid;
    if (uid == null) throw const AccountFailure('networkError');
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'activo': true,
        'created_time': FieldValue.serverTimestamp(),
        'email': email,
        'idiomaPreferido': idioma,
        'notificacionesActivas': true,
        'perfilCompleto': false,
        'photo_url': '',
        'role': 'father',
        'uid': uid,
      });
    } on FirebaseException catch (error) {
      await cred.user?.delete();
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
    await FirebaseAuth.instance.signOut();
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      throw AccountFailure(authFailureCode(error.code));
    }
  }

  @override
  Future<void> saveFatherProfile({
    required String uid,
    required String displayName,
    required String telefono,
    required String direccion,
    required String idioma,
    required Map<String, Object?> perfil,
  }) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'perfilCompleto': true,
        'display_name': displayName,
        'telefono': telefono,
        'direccion': direccion,
        'idiomaPreferido': idioma,
        'perfil': _withoutNulls(perfil),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<String> saveReserva({
    required String padreId,
    required String padreNombre,
    required String tipoServicio,
    required DateTime fecha,
    required String horaInicio,
    required String horaFin,
    required int numeroNinos,
    required String direccion,
    required String canguroId,
    required String canguroNombre,
    required double total,
    required String servicioId,
    required double duracionHoras,
    required String notas,
    String estado = 'pendiente',
    List<String> candidatas = const [],
  }) async {
    try {
      final ref = FirebaseFirestore.instance.collection('reservas').doc();
      final day = DateTime(fecha.year, fecha.month, fecha.day);
      final data = <String, Object?>{
        'id': ref.id,
        'padreId': padreId,
        'padreNombre': padreNombre,
        'canguroId': canguroId,
        'canguroNombre': canguroNombre,
        'servicioId': servicioId,
        'tipoServicio': tipoServicio,
        'numeroNinos': numeroNinos,
        'duracionHoras': duracionHoras,
        'estado': estado,
        'estadoPago': 'pendiente',
        'fechaCreacion': FieldValue.serverTimestamp(),
        'fechaServicio': Timestamp.fromDate(day),
        'horaInicio': horaInicio,
        'horaFin': horaFin,
        'direccionServicio': direccion,
        'total': total,
        'totalPagado': total,
        'notas': notas,
        'created_time': FieldValue.serverTimestamp(),
      };
      if (candidatas.isNotEmpty) data['candidatas'] = candidatas;
      await ref.set(data);
      return ref.id;
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<List<Booking>> loadOpenUrgent(String userId) async {
    if (userId.isEmpty) return const [];
    try {
      final snap = await FirebaseFirestore.instance.collection('reservas').where('candidatas', arrayContains: userId).get();
      return [
        for (final doc in snap.docs)
          if (_openUrgent(doc.data(), userId)) _bookingFromFirestore(doc.id, doc.data()),
      ];
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<bool> acceptUrgentReserva({required String id, required String canguroId, required String canguroNombre}) async {
    try {
      final ref = FirebaseFirestore.instance.collection('reservas').doc(id);
      return await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final data = snap.data();
        if (!snap.exists || data == null || !_openUrgent(data, canguroId)) return false;
        tx.update(ref, {
          'estado': 'confirmada',
          'canguroId': canguroId,
          'canguroNombre': canguroNombre,
        });
        return true;
      });
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> declineUrgentReserva({required String id, required String canguroId}) async {
    try {
      await FirebaseFirestore.instance.collection('reservas').doc(id).update({
        'candidatas': FieldValue.arrayRemove([canguroId]),
      });
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> updateReservaEstado({required String id, required String estado}) async {
    try {
      await FirebaseFirestore.instance.collection('reservas').doc(id).set({'estado': estado}, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> markReservaPagada({required String id}) async {
    try {
      await FirebaseFirestore.instance.collection('reservas').doc(id).set({
        'estadoPago': 'pagada',
        'estado': 'confirmada',
        'updated_time': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<List<Booking>> loadBookingsForCanguros(List<String> canguroIds) async {
    final ids = canguroIds.where((id) => id.isNotEmpty).toSet().toList();
    if (ids.isEmpty) return [];
    try {
      final bookings = <Booking>[];
      for (var start = 0; start < ids.length; start += 10) {
        final end = start + 10 < ids.length ? start + 10 : ids.length;
        final snap = await FirebaseFirestore.instance.collection('reservas').where('canguroId', whereIn: ids.sublist(start, end)).get();
        bookings.addAll(snap.docs.map((doc) => _bookingFromFirestore(doc.id, doc.data())));
      }
      return bookings;
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<List<Booking>> loadReservas({required String userId, required UserRole role}) async {
    try {
      final collection = FirebaseFirestore.instance.collection('reservas');
      final Query<Map<String, dynamic>> query = switch (role) {
        UserRole.father => collection.where('padreId', isEqualTo: userId),
        UserRole.cangur => collection.where('canguroId', isEqualTo: userId),
        UserRole.admin => collection,
      };
      final snap = await query.get();
      final bookings = [for (final doc in snap.docs) _bookingFromFirestore(doc.id, doc.data())];
      bookings.sort((a, b) => b.fecha.compareTo(a.fecha));
      return bookings;
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<Map<String, ChatPreview>> loadChatPreviews({required String userId, required UserRole role}) async {
    try {
      final collection = FirebaseFirestore.instance.collection('chats');
      final Query<Map<String, dynamic>> query = switch (role) {
        UserRole.father => collection.where('padreId', isEqualTo: userId),
        UserRole.cangur => collection.where('canguroId', isEqualTo: userId),
        UserRole.admin => collection,
      };
      final snap = await query.get();
      return _previewsFromDocs(snap.docs);
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Stream<Map<String, ChatPreview>> watchChatPreviews({required String userId, required UserRole role}) {
    final collection = FirebaseFirestore.instance.collection('chats');
    final Query<Map<String, dynamic>> query = switch (role) {
      UserRole.father => collection.where('padreId', isEqualTo: userId),
      UserRole.cangur => collection.where('canguroId', isEqualTo: userId),
      UserRole.admin => collection,
    };
    return query.snapshots().map((snap) => _previewsFromDocs(snap.docs));
  }

  @override
  Future<void> markChatSeen({required String chatId, required String userId}) async {
    if (chatId.isEmpty || userId.isEmpty) return;
    try {
      await FirebaseFirestore.instance.collection('chats').doc(chatId).set({
        'ultimoMensajeVistoPor': FieldValue.arrayUnion([userId]),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> savePushToken(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || token.isEmpty) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'fcmToken': token,
        'fcmTokens': FieldValue.arrayUnion([token]),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<String> ensureChat({
    required String reservaId,
    required String padreId,
    required String canguroId,
    required String userId,
  }) async {
    try {
      final ref = FirebaseFirestore.instance.collection('chats').doc(reservaId);
      final members = [padreId, canguroId, userId].where((id) => id.isNotEmpty).toSet().toList();
      await ref.set({
        'activo': true,
        'canguroId': canguroId,
        'padreId': padreId,
        'reservaId': reservaId,
        'participantes': members,
        'ultimoMensajeVistoPor': FieldValue.arrayUnion([userId]),
      }, SetOptions(merge: true));
      return ref.id;
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId) {
    return FirebaseFirestore.instance.collection('chats').doc(chatId).collection('mensajes').snapshots().map((snap) {
      final messages = [
        for (final doc in snap.docs) _messageFromFirestore(doc.id, doc.data()),
      ];
      messages.sort((a, b) => a.fecha.compareTo(b.fecha));
      return messages;
    });
  }

  @override
  Future<String> sendChatMessage({
    required String chatId,
    required String remitenteId,
    required String texto,
    required String imageUrl,
    Uint8List? fileBytes,
    String contentType = '',
    String fileName = '',
  }) async {
    try {
      final chat = FirebaseFirestore.instance.collection('chats').doc(chatId);
      final message = chat.collection('mensajes').doc();
      var photo = imageUrl.trim();
      final text = texto.trim();
      var tipo = photo.isNotEmpty ? 'image' : 'text';
      final bytes = fileBytes;
      if (bytes != null && bytes.isNotEmpty) {
        final pdf = contentType == 'application/pdf' || fileName.toLowerCase().endsWith('.pdf');
        final ext = pdf ? 'pdf' : 'jpg';
        final storedType = pdf ? 'application/pdf' : 'image/jpeg';
        final ref = FirebaseStorage.instance.ref().child('chats').child(chatId).child('${message.id}.$ext');
        await ref.putData(bytes, SettableMetadata(contentType: storedType));
        photo = await ref.getDownloadURL();
        tipo = pdf ? 'file' : 'image';
      }
      await message.set({
        'fechaCreacion': FieldValue.serverTimestamp(),
        'imageUrl': photo,
        'remitenteId': remitenteId,
        'texto': text,
        'tipo': tipo,
        'vistoPor': [remitenteId],
      });
      await chat.set({
        'ultimoMensaje': text.isNotEmpty ? text : (tipo == 'file' ? fileName : '📷'),
        'ultimoMensajeFecha': FieldValue.serverTimestamp(),
        'ultimoMensajeVistoPor': [remitenteId],
      }, SetOptions(merge: true));
      return photo;
    } on FirebaseException catch (error) {
      final denied = error.code == 'permission-denied' || error.code == 'unauthorized';
      throw AccountFailure(denied ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<List<Review>> loadReviews({required String userId, bool forCarer = false}) async {
    try {
      final snap = await FirebaseFirestore.instance.collection('reviews').where(forCarer ? 'canguroId' : 'padreId', isEqualTo: userId).get();
      return [for (final doc in snap.docs) _reviewFromFirestore(doc.id, doc.data())];
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> saveReview(Review review) async {
    try {
      await FirebaseFirestore.instance.collection('reviews').doc(review.id).set({
        'padreId': review.padreId,
        'canguroId': review.canguroId,
        'reservaId': review.reservaId,
        'rating': review.rating,
        'comentario': review.comentario,
        'puntualidad': review.puntualidad,
        'trato': review.trato,
        'profesionalismo': review.profesionalismo,
        'compartir': review.compartir,
        'fechaCreacion': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<List<ServiceOffer>> loadServices() async {
    try {
      final snap = await FirebaseFirestore.instance.collection('servicios').get();
      final offers = <ServiceOffer>[];
      for (final doc in snap.docs) {
        final data = doc.data();
        if (data['activo'] == false) continue;
        offers.add(serviceFromMap(doc.id, data));
      }
      return offers;
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<List<CangurProfile>> loadCanguros() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final profiles = await firestore.collection('perfiles_canguro').get();
      final exceptions = await _exceptionDocs(firestore);
      final byUser = <String, List<AvailabilityException>>{};
      for (final doc in exceptions) {
        final parsed = _exceptionFromMap(doc.data());
        if (parsed == null) continue;
        byUser.putIfAbsent(parsed.$1, () => []).add(parsed.$2);
      }

      final usersSnap = await firestore.collection('users').get();
      final users = <String, Map<String, dynamic>>{
        for (final doc in usersSnap.docs) doc.id: doc.data(),
      };

      final carers = <CangurProfile>[];
      final seen = <String>{};
      for (final doc in profiles.docs) {
        final data = doc.data();
        final linked = _linkedCarer(doc.id, data, users);
        seen.add(doc.id);
        seen.add(linked.uid);
        carers.add(_cangurFromFirestore(linked.uid, data, linked.user, byUser[linked.uid] ?? const []));
      }
      for (final entry in users.entries) {
        if (seen.contains(entry.key) || !_isCarerRole(entry.value['role'])) continue;
        final data = <String, dynamic>{};
        if (entry.value['activo'] == false || entry.value['active'] == false) data['activo'] = false;
        carers.add(_cangurFromFirestore(entry.key, data, entry.value, byUser[entry.key] ?? const []));
      }
      carers.sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
      return carers;
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<List<AppUser>> loadFathers() async {
    try {
      final firestore = FirebaseFirestore.instance;
      final usersSnap = await firestore.collection('users').get();
      final profiles = await firestore.collection('perfiles_padre').get();
      final extraByUser = <String, Map<String, dynamic>>{};
      for (final doc in profiles.docs) {
        final data = doc.data();
        final stored = data['userId'];
        final id = stored is String && stored.trim().isNotEmpty ? stored.trim() : doc.id;
        extraByUser[id] = data;
      }
      final fathers = <AppUser>[];
      for (final doc in usersSnap.docs) {
        final data = doc.data();
        if (!_isFatherRole(data['role'])) continue;
        final email = data['email'];
        final account = appUserFromFirestore(doc.id, data, email is String ? email : '');
        _mergeFatherProfile(account, data);
        _mergeFatherProfile(account, extraByUser[doc.id]);
        fathers.add(account);
      }
      return fathers;
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> saveCangurProfile({
    required String uid,
    required String displayName,
    required bool active,
    required String descripcion,
    required int years,
    required List<String> servicios,
    required List<String> habilidades,
    required List<String> certificaciones,
    required Map<String, DayAvailability> week,
    String rol = '',
    List<String> idiomas = const [],
    String qui = '',
    String trayectoria = '',
    String agrada = '',
    String puntFort = '',
    String? photoUrl,
    List<String> fotos = const [],
    Map<String, BioCopy> bios = const {},
  }) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final user = <String, Object?>{
        'display_name': displayName,
        'role': 'cangur',
        'uid': uid,
      };
      if (photoUrl != null && photoUrl.isNotEmpty) user['photo_url'] = photoUrl;
      await firestore.collection('users').doc(uid).set(user, SetOptions(merge: true));
      await firestore.collection('perfiles_canguro').doc(uid).set({
        'userId': uid,
        'active': active,
        'activo': active,
        'rol': rol,
        'idiomas': idiomas,
        'qui': qui,
        'trayectoria': trayectoria,
        'agrada': agrada,
        'puntFort': puntFort,
        'galeria': fotos,
        'descripcionPersonal': descripcion,
        'bio': {
          for (final entry in bios.entries)
            if (!entry.value.isEmpty) entry.key: entry.value.toMap(),
        },
        'experienciaAnos': years,
        'servicios': servicios,
        'habilidades': habilidades,
        'certificaciones': certificaciones,
        'disponibilidad': {
          for (final entry in week.entries)
            entry.key: {
              'disponible': entry.value.disponible,
              'franjas': [
                for (final band in entry.value.franjas) {'inicio': band.inicio, 'fin': band.fin},
              ],
            },
        },
        'fechaActualizacion': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> saveAvailability({required String uid, required List<AvailabilityException> days}) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final existing = await firestore.collection('excepciones_disponibilidad').where('userId', isEqualTo: uid).get();
      final deletes = existing.docs.map((doc) => doc.reference).toList();
      await _commit(firestore, deletes.length, (batch, index) => batch.delete(deletes[index]));
      await _commit(firestore, days.length, (batch, index) {
        final day = days[index];
        final ref = firestore.collection('excepciones_disponibilidad').doc('${uid}_${day.fecha}');
        batch.set(ref, {
          'userId': uid,
          'fecha': day.fecha,
          'disponible': day.disponible,
          'franjas': [
            for (final band in day.franjas)
              {
                'inicio': band.inicio,
                'fin': band.fin,
                if (band.torn != null) 'torn': band.torn,
              },
          ],
        });
      });
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> saveCangurIntro({
    required String uid,
    required String displayName,
    required String rol,
    required List<String> idiomas,
    required String qui,
    required String trayectoria,
    required String agrada,
    required String puntFort,
    required bool activo,
    String? photoUrl,
  }) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final user = <String, Object?>{
        'display_name': displayName,
        'role': 'cangur',
        'uid': uid,
        'perfilCompleto': true,
      };
      if (photoUrl != null && photoUrl.isNotEmpty) user['photo_url'] = photoUrl;
      await firestore.collection('users').doc(uid).set(user, SetOptions(merge: true));
      await firestore.collection('perfiles_canguro').doc(uid).set({
        'userId': uid,
        'rol': rol,
        'idiomas': idiomas,
        'qui': qui,
        'trayectoria': trayectoria,
        'agrada': agrada,
        'puntFort': puntFort,
        'descripcionPersonal': qui,
        'activo': activo,
        'active': activo,
        'fechaActualizacion': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> markCangurProfileComplete(String uid) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'perfilCompleto': true,
        'role': 'cangur',
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> ensureTeamCanguros() => _ensureTeamCanguros();

  @override
  Future<List<String>> loadAdminIds() async {
    try {
      final ids = <String>{};
      for (final field in ['role', 'rol']) {
        for (final value in ['admin', 'administrador']) {
          final snap = await FirebaseFirestore.instance.collection('users').where(field, isEqualTo: value).get();
          ids.addAll(snap.docs.map((doc) => doc.id));
        }
      }
      return ids.toList();
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> saveNotices(List<AppNotice> notices) async {
    if (notices.isEmpty) return;
    try {
      final batch = FirebaseFirestore.instance.batch();
      for (final notice in notices) {
        batch.set(FirebaseFirestore.instance.collection('notificaciones').doc(notice.id), {
          'userId': notice.userId,
          'tipo': notice.tipo,
          'titulo': notice.titulo,
          'cuerpo': notice.cuerpo,
          'createdAt': Timestamp.fromDate(notice.createdAt),
          'leida': false,
          'cerrada': false,
          'reservaId': notice.reservaId,
          'chatId': notice.chatId,
          'datos': notice.datos,
        });
      }
      await batch.commit();
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Stream<List<AppNotice>> watchNotices(String userId) {
    return FirebaseFirestore.instance.collection('notificaciones').where('userId', isEqualTo: userId).snapshots().map((snap) {
      final items = [for (final doc in snap.docs) _noticeFromDoc(doc)];
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    });
  }

  @override
  Future<void> markNoticeRead(String id) async {
    try {
      await FirebaseFirestore.instance.collection('notificaciones').doc(id).update({'leida': true});
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> closeNotices({required String reservaId, required String tipo}) async {
    try {
      final snap = await FirebaseFirestore.instance.collection('notificaciones').where('reservaId', isEqualTo: reservaId).get();
      final batch = FirebaseFirestore.instance.batch();
      var count = 0;
      for (final doc in snap.docs) {
        final data = doc.data();
        if (data['tipo'] != tipo || data['cerrada'] == true) continue;
        batch.update(doc.reference, {'cerrada': true});
        count++;
      }
      if (count > 0) await batch.commit();
    } on FirebaseException catch (error) {
      throw AccountFailure(error.code == 'permission-denied' ? 'rulesDenied' : 'networkError');
    }
  }

  @override
  Future<void> signOut() => FirebaseAuth.instance.signOut();

  @override
  Future<AppUser?> loadUser(String uid) async {
    if (uid.isEmpty) return null;
    try {
      final snap = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      final data = snap.data();
      if (!snap.exists || data == null) return null;
      final email = data['email'];
      return appUserFromFirestore(uid, data, email is String ? email : '');
    } on FirebaseException {
      return null;
    }
  }
}

Future<void> _commit(FirebaseFirestore firestore, int count, void Function(WriteBatch batch, int index) write) async {
  var start = 0;
  while (start < count) {
    final batch = firestore.batch();
    final end = start + 400 < count ? start + 400 : count;
    for (var index = start; index < end; index++) {
      write(batch, index);
    }
    await batch.commit();
    start = end;
  }
}

Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _exceptionDocs(FirebaseFirestore firestore) async {
  try {
    final snap = await firestore.collection('excepciones_disponibilidad').get();
    return snap.docs;
  } on FirebaseException {
    return const [];
  }
}

Future<Map<String, Map<String, dynamic>>> _usersById(FirebaseFirestore firestore, List<String> ids) async {
  final unique = ids.toSet();
  final out = <String, Map<String, dynamic>>{};
  await Future.wait(unique.map((id) async {
    try {
      final snap = await firestore.collection('users').doc(id).get();
      final data = snap.data();
      if (data != null) out[id] = data;
    } on FirebaseException {
      return;
    }
  }));
  return out;
}

({String uid, Map<String, dynamic>? user}) _linkedCarer(String docId, Map<String, dynamic> data, Map<String, Map<String, dynamic>> users) {
  final exact = users[docId];
  if (exact != null) return (uid: docId, user: exact);
  final folded = docId.toLowerCase();
  String? foldedId;
  Map<String, dynamic>? foldedUser;
  for (final entry in users.entries) {
    if (entry.key.toLowerCase() != folded) continue;
    if (foldedId != null) {
      foldedId = null;
      foldedUser = null;
      break;
    }
    foldedId = entry.key;
    foldedUser = entry.value;
  }
  if (foldedId != null && foldedUser != null) return (uid: foldedId, user: foldedUser);
  final stored = data['userId'];
  if (stored is String && stored.trim().isNotEmpty) {
    final id = stored.trim();
    final linked = users[id];
    if (linked != null && id == docId) return (uid: id, user: linked);
    if (linked != null && !_isAdminRole(linked['role'])) return (uid: id, user: linked);
  }
  return (uid: docId, user: null);
}

bool _isAdminRole(Object? value) {
  switch (value?.toString().toLowerCase()) {
    case 'admin':
    case 'administrador':
    case '0':
      return true;
    default:
      return false;
  }
}

bool _isCarerRole(Object? value) {
  switch (value?.toString().toLowerCase()) {
    case 'cangur':
    case 'canguro':
    case '1':
      return true;
    default:
      return false;
  }
}

bool _isFatherRole(Object? value) {
  switch (value?.toString().toLowerCase()) {
    case 'father':
    case 'padre':
    case 'familia':
    case 'family':
    case '2':
      return true;
    default:
      return false;
  }
}

void _mergeFatherProfile(AppUser account, Map<String, dynamic>? extra) {
  if (extra == null) return;
  final nested = extra['perfil'];
  if (nested is Map) {
    for (final entry in nested.entries) {
      account.perfil.putIfAbsent(entry.key, () => entry.value);
    }
  }
  for (final key in ['apellidoFamilia', 'nombreCompleto', 'parentiu', 'parroquia', 'infants', 'animales', 'animalesDetalle', 'consentimentImatge']) {
    final value = extra[key];
    if (value != null) account.perfil.putIfAbsent(key, () => value);
  }
}

String _profileUserId(String docId, Map<String, dynamic> data) {
  final stored = data['userId'];
  if (stored is String && stored.trim().isNotEmpty) return stored.trim();
  return docId;
}

List<String> _stringList(Object? raw) {
  if (raw is! List) return [];
  return [for (final item in raw) if (item is String && item.trim().isNotEmpty) item.trim()];
}

List<TimeBand> _bands(Object? raw) {
  if (raw is! List) return [];
  final bands = <TimeBand>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final start = item['inicio'];
    final end = item['fin'];
    if (start is String && end is String && start.isNotEmpty && end.isNotEmpty) {
      final torn = item['torn'];
      bands.add(TimeBand(start, end, torn: torn is String && torn.isNotEmpty ? torn : null));
    }
  }
  return bands;
}

Map<String, DayAvailability> _weekFrom(Object? raw) {
  final source = raw is Map ? raw : const {};
  return {
    for (final day in weekDays)
      day: DayAvailability(
        disponible: source[day] is Map && source[day]['disponible'] == true,
        franjas: source[day] is Map ? _bands(source[day]['franjas']) : const [],
      ),
  };
}

(String, AvailabilityException)? _exceptionFromMap(Map<String, dynamic> data) {
  final uid = data['userId'];
  if (uid is! String || uid.isEmpty) return null;
  final fecha = data['fecha'];
  String? iso;
  if (fecha is Timestamp) {
    iso = isoDate(fecha.toDate());
  } else if (fecha is String && fecha.length >= 10) {
    iso = fecha.substring(0, 10);
  }
  if (iso == null) return null;
  return (uid, AvailabilityException(fecha: iso, disponible: data['disponible'] == true, franjas: _bands(data['franjas'])));
}

Map<String, BioCopy> _bioMap(Object? value) {
  if (value is! Map) return {};
  return {
    for (final entry in value.entries)
      if (entry.key is String && entry.value != null) entry.key as String: BioCopy.from(entry.value),
  };
}

CangurProfile _cangurFromFirestore(
  String uid,
  Map<String, dynamic> data,
  Map<String, dynamic>? user,
  List<AvailabilityException> exceptions,
) {
  final display = user?['display_name'] ?? user?['nombre'];
  final description = data['descripcionPersonal'];
  final email = user?['email'];
  final photo = user?['photo_url'] ?? user?['photoUrl'];
  final languages = _stringList(data['idiomas']);
  final skills = _stringList(data['habilidades']);
  final years = data['experienciaAnos'] ?? data['aniosExperiencia'];
  final rate = data['tarifaPorHora'];
  return CangurProfile(
    userId: uid,
    nombre: display is String && display.trim().isNotEmpty
        ? display.trim()
        : (description is String && description.trim().isNotEmpty ? description.trim() : 'Cangur'),
    email: email is String ? email.trim() : '',
    descripcionPersonal: data['descripcionPersonal'] is String ? data['descripcionPersonal'] as String : '',
    tarifaPorHora: rate is num ? rate.toDouble() : double.tryParse('$rate') ?? 0,
    servicios: _stringList(data['servicios']),
    certificaciones: _stringList(data['certificaciones']),
    idiomas: languages.isEmpty ? skills : languages,
    habilidades: skills,
    week: _weekFrom(data['disponibilidad']),
    activo: data['active'] != false && data['activo'] != false,
    aniosExperiencia: years is num ? years.toInt() : int.tryParse('$years') ?? 0,
    photoUrl: photo is String && photo.trim().isNotEmpty ? photo.trim() : null,
    slug: data['slug'] is String ? (data['slug'] as String).trim() : '',
    rol: data['rol'] is String ? data['rol'] as String : '',
    badge: data['badge'] is String ? data['badge'] as String : '',
    color: _colorOf(data['color']),
    qui: data['qui'] is String ? data['qui'] as String : '',
    trayectoria: data['trayectoria'] is String ? data['trayectoria'] as String : '',
    agrada: data['agrada'] is String ? data['agrada'] as String : '',
    puntFort: data['puntFort'] is String ? data['puntFort'] as String : '',
    bios: _bioMap(data['bio']),
    fotos: _stringList(data['galeria'] ?? data['fotos']),
    exceptions: exceptions,
  );
}

int _colorOf(Object? raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return 0xFF8CA598;
}

bool _openUrgent(Map<String, dynamic> data, String userId) {
  final tipo = data['tipoServicio'];
  final estado = data['estado'];
  final carer = data['canguroId'];
  final offered = data['candidatas'];
  return tipo == 'emergencia' &&
      estado == 'pendiente' &&
      (carer == null || carer == '') &&
      offered is List &&
      offered.contains(userId);
}

Booking _bookingFromFirestore(String docId, Map<String, dynamic> data) {
  final storedId = data['id'];
  final carerId = data['canguroId'];
  final carerName = data['canguroNombre'];
  final total = data['total'] ?? data['totalPagado'];
  final children = data['numeroNinos'];
  final service = data['tipoServicio'] ?? data['servicioId'];
  return Booking(
    id: storedId is String && storedId.isNotEmpty ? storedId : docId,
    padreId: data['padreId'] is String ? data['padreId'] as String : '',
    padreNombre: data['padreNombre'] is String ? data['padreNombre'] as String : '',
    tipoServicio: service is String && service.isNotEmpty ? service : 'ocasional',
    fecha: _dateFrom(data['fechaServicio'] ?? data['fechaCreacion'] ?? data['created_time']),
    horaInicio: data['horaInicio'] is String ? data['horaInicio'] as String : '',
    horaFin: data['horaFin'] is String ? data['horaFin'] as String : '',
    numeroNinos: children is num ? children.toInt() : int.tryParse('$children') ?? 0,
    direccionServicio: data['direccionServicio'] is String ? data['direccionServicio'] as String : '',
    canguroId: carerId is String && carerId.isNotEmpty ? carerId : null,
    canguroNombre: carerName is String && carerName.isNotEmpty ? carerName : null,
    estado: data['estado'] is String ? data['estado'] as String : 'pendiente',
    estadoPago: data['estadoPago'] is String ? data['estadoPago'] as String : 'pendiente',
    notas: data['notas'] is String ? data['notas'] as String : '',
    total: total is num ? total.toDouble() : double.tryParse('$total'),
    candidatas: _stringList(data['candidatas']),
  );
}

DateTime _dateFrom(Object? raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
  return DateTime.now();
}

DateTime? _optionalDate(Object? raw) {
  if (raw == null) return null;
  return _dateFrom(raw);
}

Map<String, ChatPreview> _previewsFromDocs(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
  final previews = <String, ChatPreview>{};
  for (final doc in docs) {
    final data = doc.data();
    if (data['activo'] == false) continue;
    final reserva = data['reservaId'];
    final reservaId = reserva is String && reserva.isNotEmpty ? reserva : doc.id;
    final last = data['ultimoMensaje'];
    final seen = <String>[];
    final rawSeen = data['ultimoMensajeVistoPor'];
    if (rawSeen is List) {
      for (final item in rawSeen) {
        if (item is String && item.isNotEmpty) seen.add(item);
      }
    }
    previews[reservaId] = ChatPreview(
      reservaId: reservaId,
      chatId: doc.id,
      ultimoMensaje: last is String ? last : '',
      ultimoMensajeFecha: _optionalDate(data['ultimoMensajeFecha']),
      vistoPor: seen,
    );
  }
  return previews;
}

Review _reviewFromFirestore(String docId, Map<String, dynamic> data) {
  int score(Object? raw, int fallback) {
    if (raw is num) return raw.round();
    return fallback;
  }

  final rating = data['rating'];
  final fallback = rating is num ? rating.round() : 0;
  return Review(
    id: docId,
    padreId: data['padreId'] is String ? data['padreId'] as String : '',
    canguroId: data['canguroId'] is String ? data['canguroId'] as String : '',
    reservaId: data['reservaId'] is String ? data['reservaId'] as String : '',
    puntualidad: score(data['puntualidad'], fallback),
    trato: score(data['trato'], fallback),
    profesionalismo: score(data['profesionalismo'], fallback),
    comentario: data['comentario'] is String ? data['comentario'] as String : '',
    compartir: data['compartir'] == true,
  );
}

ChatMessage _messageFromFirestore(String docId, Map<String, dynamic> data) {
  final seen = <String>[];
  final rawSeen = data['vistoPor'];
  if (rawSeen is List) {
    for (final item in rawSeen) {
      if (item is String && item.isNotEmpty) seen.add(item);
    }
  }
  final image = data['imageUrl'];
  final text = data['texto'];
  final tipo = data['tipo'];
  return ChatMessage(
    id: docId,
    remitenteId: data['remitenteId'] is String ? data['remitenteId'] as String : '',
    fecha: _dateFrom(data['fechaCreacion']),
    texto: text is String ? text : '',
    imageUrl: image is String ? image : '',
    tipo: tipo is String && tipo.isNotEmpty ? tipo : 'text',
    vistoPor: seen,
  );
}

Future<void> _ensureTeamCanguros() async {
  try {
    final firestore = FirebaseFirestore.instance;
    final profiles = await firestore.collection('perfiles_canguro').get();
    final ids = [for (final doc in profiles.docs) _profileUserId(doc.id, doc.data())];
    final users = await _usersById(firestore, ids);
    final canMatchNames = users.isNotEmpty || profiles.docs.isEmpty;
    for (final story in teamStories) {
      QueryDocumentSnapshot<Map<String, dynamic>>? match;
      for (final doc in profiles.docs) {
        final data = doc.data();
        final uid = _profileUserId(doc.id, data);
        final user = users[uid];
        final storedName = user?['display_name'] ?? user?['nombre'];
        final slug = data['slug'];
        final linked = slug == story.slug || (storedName is String && samePerson(storedName, story));
        if (linked) {
          match = doc;
          break;
        }
      }
      try {
        if (match != null) {
          final data = match.data();
          final qui = data['qui'];
          if (qui is String && qui.trim().isNotEmpty) {
            if (!_hasTranslatedBio(data['bio'])) {
              await firestore.collection('perfiles_canguro').doc(match.id).set({'bio': _bioPayload(story)}, SetOptions(merge: true));
            }
            continue;
          }
          await firestore.collection('perfiles_canguro').doc(match.id).set(_teamBio(story), SetOptions(merge: true));
          continue;
        }
        if (!canMatchNames) continue;
        final id = 'team_${story.slug}';
        await firestore.collection('users').doc(id).set({
          'display_name': story.nombre,
          'role': 'cangur',
          'uid': id,
          'created_time': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        await firestore.collection('perfiles_canguro').doc(id).set({
          ..._teamBio(story),
          'userId': id,
          'active': true,
          'activo': true,
          'descripcionPersonal': story.qui,
          'experienciaAnos': story.experienciaAnos,
          'servicios': ['ocasional', 'repaso', 'emergencia', 'fijo', 'eventos'],
          'certificaciones': <String>[],
          'tarifaPorHora': 0,
          'numeroReviews': 0,
          'ratingPromedio': 0,
          'disponibilidad': {
            for (final day in weekDays)
              day: {
                'disponible': true,
                'franjas': [
                  {'inicio': '08:00', 'fin': '23:00'},
                ],
              },
          },
        });
      } on FirebaseException {
        continue;
      }
    }
  } on FirebaseException {
    return;
  }
}

bool _hasTranslatedBio(Object? bio) {
  if (bio is! Map) return false;
  final spanish = bio['es'];
  if (spanish is String) return spanish.trim().isNotEmpty;
  if (spanish is Map) {
    final qui = spanish['qui'] ?? spanish['bio'];
    return qui is String && qui.trim().isNotEmpty;
  }
  return false;
}

Map<String, Object?> _bioPayload(TeamStory story) {
  return {
    for (final code in const ['ca', 'es', 'en', 'fr'])
      if (story.hasLanguage(code)) code: story.text(code).toMap(),
  };
}

Map<String, Object?> _teamBio(TeamStory story) {
  return {
    'slug': story.slug,
    'rol': story.rol,
    'badge': story.badge,
    'color': story.color,
    'qui': story.qui,
    'trayectoria': story.trayectoria,
    'agrada': story.agrada,
    'puntFort': story.puntFort,
    'idiomas': story.idiomas,
    'bio': _bioPayload(story),
  };
}

String authFailureCode(String code) {
  switch (code) {
    case 'invalid-email':
      return 'invalidEmail';
    case 'email-already-in-use':
      return 'emailTaken';
    case 'weak-password':
      return 'weakPassword';
    case 'user-disabled':
      return 'accountInactive';
    case 'operation-not-allowed':
      return 'authDisabled';
    case 'network-request-failed':
      return 'networkError';
    case 'too-many-requests':
      return 'tooManyAttempts';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'wrongCredentials';
    default:
      return 'wrongCredentials';
  }
}

AppUser appUserFromFirestore(String uid, Map<String, dynamic> data, String email) {
  final storedEmail = data['email'];
  final resolvedEmail = storedEmail is String && storedEmail.contains('@') ? storedEmail.trim().toLowerCase() : email;
  final nombre = data['display_name'] ?? data['nombre'];
  final display = nombre is String && nombre.trim().isNotEmpty ? nombre.trim() : _localPart(resolvedEmail);
  return AppUser(
    id: uid,
    nombre: display,
    email: resolvedEmail,
    password: '',
    role: roleFromValue(data['role']),
    telefono: data['telefono'] is String ? data['telefono'] as String : '',
    direccion: data['direccion'] is String ? data['direccion'] as String : '',
    contactoEmergenciaNombre: _contactName(data),
    contactoEmergenciaTelefono: _contactPhone(data),
    perfilCompleto: data['perfilCompleto'] == true,
    perfil: data['perfil'] is Map ? Map<String, dynamic>.from(data['perfil'] as Map) : null,
  );
}

Map<String, Object?> _withoutNulls(Map<String, Object?> source) {
  final cleaned = <String, Object?>{};
  for (final entry in source.entries) {
    final value = entry.value;
    if (value == null) continue;
    if (value is Map<String, Object?>) {
      cleaned[entry.key] = _withoutNulls(value);
    } else if (value is List) {
      cleaned[entry.key] = [
        for (final item in value)
          if (item is Map<String, Object?>) _withoutNulls(item) else item,
      ];
    } else {
      cleaned[entry.key] = value;
    }
  }
  return cleaned;
}

String _contactName(Map<String, dynamic> data) {
  final direct = data['contactoEmergenciaNombre'];
  if (direct is String && direct.trim().isNotEmpty) return direct.trim();
  final contact = data['contactoEmergencia'];
  if (contact is Map && contact['nombre'] is String) return (contact['nombre'] as String).trim();
  return '';
}

String _contactPhone(Map<String, dynamic> data) {
  final direct = data['contactoEmergenciaTelefono'];
  if (direct is String && direct.trim().isNotEmpty) return direct.trim();
  final contact = data['contactoEmergencia'];
  if (contact is Map && contact['telefono'] is String) return (contact['telefono'] as String).trim();
  return '';
}

AppNotice _noticeFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data();
  final created = data['createdAt'];
  final raw = data['datos'];
  final datos = <String, String>{};
  if (raw is Map) {
    for (final entry in raw.entries) {
      datos['${entry.key}'] = '${entry.value}';
    }
  }
  return AppNotice(
    id: doc.id,
    userId: data['userId'] is String ? data['userId'] as String : '',
    tipo: data['tipo'] is String ? data['tipo'] as String : '',
    titulo: data['titulo'] is String ? data['titulo'] as String : '',
    cuerpo: data['cuerpo'] is String ? data['cuerpo'] as String : '',
    createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
    leida: data['leida'] == true,
    cerrada: data['cerrada'] == true,
    reservaId: data['reservaId'] is String ? data['reservaId'] as String : '',
    chatId: data['chatId'] is String ? data['chatId'] as String : '',
    datos: datos,
  );
}

String _localPart(String email) {
  final at = email.indexOf('@');
  return at > 0 ? email.substring(0, at) : email;
}

UserRole roleFromValue(Object? value) {
  if (value is num) return roleFromIndex(value.toInt());
  switch (value?.toString().toLowerCase()) {
    case 'admin':
    case '0':
      return UserRole.admin;
    case 'cangur':
    case 'canguro':
    case '1':
      return UserRole.cangur;
    default:
      return UserRole.father;
  }
}
