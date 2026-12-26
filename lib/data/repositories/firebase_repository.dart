import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/clock.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/app_repository.dart';
import '../../domain/usecases/booking_policy.dart';
import '../models/codec.dart';

class FirebaseRepository implements AppRepository {
  FirebaseRepository(this.auth, this.store);
  final FirebaseAuth auth;
  final FirebaseFirestore store;
  DocumentReference<Json> doc(String c, String id) =>
      store.collection(c).doc(id);
  Future<UserProfile> profile() async {
    final uid = auth.currentUser?.uid;
    if (uid == null) throw const AppException('Veuillez vous reconnecter.');
    final s = await doc('users', uid).get();
    if (!s.exists) {
      throw const AppException(
        'Profil absent : contactez le responsable du projet.',
      );
    }
    return Codec.user(uid, s.data()!);
  }

  @override
  Future<UserProfile?> restoreSession() async =>
      auth.currentUser == null ? null : profile();
  @override
  Future<UserProfile> signIn(String email, String password) async {
    await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return profile();
  }

  @override
  Future<UserProfile> demoSignIn({required bool agent}) async =>
      throw const AppException(
        'Les accès DEMO sont désactivés en mode FIREBASE.',
      );
  @override
  Future<UserProfile> register(
    String name,
    String email,
    String password,
  ) async {
    if (name.trim().length < 2 ||
        name.trim().length > 100 ||
        !RegExp(r'^[^ @]+@[^ @]+\.[^ @]+$').hasMatch(email.trim()) ||
        password.length < 8) {
      throw const AppException('Nom, adresse e-mail ou mot de passe invalide.');
    }

    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final u = UserProfile(
      id: credential.user!.uid,
      name: name.trim(),
      email: email.trim(),
    );
    await doc('users', u.id).set(Codec.userMap(u));
    return u;
  }

  @override
  Future<void> resetPassword(String email) =>
      auth.sendPasswordResetEmail(email: email.trim());
  @override
  Future<void> signOut() => auth.signOut();
  @override
  Future<UserProfile> updateProfile(
    UserProfile user,
    String name,
    String phone,
  ) async {
    if (name.trim().length < 2 ||
        name.trim().length > 100 ||
        phone.length > 20) {
      throw const AppException(
        'Profil invalide : nom 2–100 caractères, téléphone fictif limité à 20 caractères.',
      );
    }

    await doc('users', user.id).update({'name': name, 'phone': phone});
    return profile();
  }

  @override
  Future<Catalogue> catalogue() async {
    final result = await Future.wait(
      [
        'administrations',
        'categories',
        'services',
        'time_slots',
      ].map((c) => store.collection(c).get()),
    );
    return Catalogue(
      result[0].docs.map((d) => Codec.administration(d.id, d.data())).toList(),
      result[1].docs.map((d) => Category(d.id, d.data()['name'])).toList(),
      result[2].docs.map((d) => Codec.service(d.id, d.data())).toList(),
      result[3].docs.map((d) => Codec.slot(d.id, d.data())).toList(),
    );
  }

  @override
  Future<List<Appointment>> appointments(UserProfile user) async {
    final q = await store
        .collection('appointments')
        .where(
          user.isAgent ? 'administrationId' : 'userId',
          isEqualTo: user.isAgent ? user.administrationId : user.id,
        )
        .orderBy('start', descending: true)
        .get();
    return q.docs.map((d) => Codec.appointment(d.id, d.data())).toList();
  }

  @override
  Future<List<InboxNotification>> notifications(UserProfile user) async {
    final q = await store
        .collection('notifications')
        .where('userId', isEqualTo: user.id)
        .orderBy('createdAt', descending: true)
        .get();
    return q.docs.map((d) => Codec.notification(d.id, d.data())).toList();
  }

  DocumentReference<Json> lock(String uid, String key) =>
      doc('users', uid).collection('occupied').doc(key);
  void notify(Transaction tx, Appointment a, String title) {
    tx.set(store.collection('notifications').doc(), {
      'userId': a.userId,
      'title': title,
      'body': a.reference,
      'createdAt': nowUtc().millisecondsSinceEpoch,
    });
  }

  @override
  Future<Appointment> book(UserProfile user, TimeSlot selected) async {
    BookingPolicy.citizen(user);
    return store.runTransaction((tx) async {
      final snap = await tx.get(doc('time_slots', selected.id));
      if (!snap.exists) throw const AppException('Créneau introuvable.');
      final slot = Codec.slot(snap.id, snap.data()!);
      BookingPolicy.available(slot, nowUtc());
      final service = await tx.get(doc('services', slot.serviceId));
      if (service.data()?['active'] != true) {
        throw const AppException('Service fermé.');
      }
      final locked = await tx.get(lock(user.id, occupancyId(slot.start)));
      if (locked.exists) {
        throw const AppException('Un rendez-vous existe déjà à cette heure.');
      }
      final id = opaqueId(), now = nowUtc();
      final a = Appointment(
        id: id,
        reference: 'IRD-${id.substring(0, 8).toUpperCase()}',
        userId: user.id,
        serviceId: slot.serviceId,
        administrationId: slot.administrationId,
        slotId: slot.id,
        start: slot.start,
        status: AppointmentStatus.confirmed,
        qrRef: opaqueId(),
        createdAt: now,
        updatedAt: now,
      );
      tx.set(doc('appointments', id), Codec.appointmentMap(a));
      tx.set(doc('qr_refs', a.qrRef), {'appointmentId': id});
      tx.update(snap.reference, {
        'bookedCount': slot.bookedCount + 1,
        'lastAppointmentId': id,
      });
      tx.set(locked.reference, {'appointmentId': id});
      notify(tx, a, 'Rendez-vous confirmé');
      return a;
    });
  }

  @override
  Future<void> cancel(UserProfile user, Appointment a) async {
    await mutate(user, a, null);
  }

  @override
  Future<Appointment> reschedule(
    UserProfile user,
    Appointment a,
    TimeSlot slot,
  ) => mutate(user, a, slot);
  Future<Appointment> mutate(
    UserProfile user,
    Appointment selected,
    TimeSlot? target,
  ) => store.runTransaction((tx) async {
    final snap = await tx.get(doc('appointments', selected.id));
    if (!snap.exists) throw const AppException('Rendez-vous introuvable.');
    final a = Codec.appointment(snap.id, snap.data()!);
    BookingPolicy.change(user, a, nowUtc());
    final old = await tx.get(doc('time_slots', a.slotId));
    DocumentSnapshot<Json>? next, locked;
    if (target != null) {
      next = await tx.get(doc('time_slots', target.id));
      if (!next.exists) throw const AppException('Créneau introuvable.');
      final s = Codec.slot(next.id, next.data()!);
      if (s.serviceId != a.serviceId || s.id == a.slotId) {
        throw const AppException(
          'Choisissez un autre créneau du même service.',
        );
      }
      BookingPolicy.available(s, nowUtc());
      final service = await tx.get(doc('services', s.serviceId));
      if (service.data()?['active'] != true) {
        throw const AppException('Service fermé.');
      }
      locked = await tx.get(lock(user.id, occupancyId(s.start)));
      if (locked.exists) {
        throw const AppException('Un rendez-vous existe déjà à cette heure.');
      }
    }
    final j = snap.data()!;
    j['updatedAt'] = nowUtc().millisecondsSinceEpoch;
    tx.update(old.reference, {
      'bookedCount': old.data()!['bookedCount'] - 1,
      'lastAppointmentId': a.id,
    });
    tx.delete(lock(user.id, occupancyId(a.start)));
    if (next == null) {
      j['status'] = 'cancelled';
    } else {
      final s = Codec.slot(next.id, next.data()!);
      j.addAll({
        'slotId': s.id,
        'start': s.start.millisecondsSinceEpoch,
        'lockId': occupancyId(s.start),
        'qrRef': opaqueId(),
      });
      tx.update(next.reference, {
        'bookedCount': s.bookedCount + 1,
        'lastAppointmentId': a.id,
      });
      tx.set(locked!.reference, {'appointmentId': a.id});
    }
    if (target != null) {
      tx.delete(doc('qr_refs', a.qrRef));
      tx.set(doc('qr_refs', j['qrRef']), {'appointmentId': a.id});
    }
    tx.set(snap.reference, j);
    final result = Codec.appointment(a.id, j);
    notify(
      tx,
      result,
      target == null ? 'Rendez-vous annulé' : 'Rendez-vous déplacé',
    );
    return result;
  });
  @override
  Future<Appointment> verifyQr(
    UserProfile user,
    String qr, {
    bool complete = false,
  }) async {
    if (!user.isAgent) throw const AppException('Espace agent requis.');
    final q = await store
        .collection('appointments')
        .where('administrationId', isEqualTo: user.administrationId)
        .where('qrRef', isEqualTo: qr.trim())
        .limit(1)
        .get();
    if (q.docs.isEmpty) {
      throw const AppException(
        'QR inconnu, remplacé ou rattaché à une autre administration.',
      );
    }
    return store.runTransaction((tx) async {
      final snap = await tx.get(q.docs.first.reference);
      final a = Codec.appointment(snap.id, snap.data()!);
      if (a.qrRef != qr.trim()) throw const AppException('QR remplacé.');
      BookingPolicy.validate(user, a, nowUtc());
      if (!complete) return a;
      final j = snap.data()!
        ..['status'] = 'completed'
        ..['updatedAt'] = nowUtc().millisecondsSinceEpoch;
      tx.update(snap.reference, {
        'status': 'completed',
        'updatedAt': j['updatedAt'],
      });
      return Codec.appointment(a.id, j);
    });
  }

  @override
  Future<void> saveSlot(UserProfile agent, TimeSlot slot) async {
    BookingPolicy.agent(agent, slot.administrationId);
    BookingPolicy.slot(slot);
    final ref = doc('time_slots', slot.id);
    await store.runTransaction((tx) async {
      final old = await tx.get(ref);
      if (old.exists) {
        tx.update(ref, {'capacity': slot.capacity, 'active': slot.active});
      } else {
        tx.set(ref, Codec.slotMap(slot));
      }
    });
  }

  @override
  Future<void> saveService(
    UserProfile agent,
    AdministrativeService service,
  ) async {
    BookingPolicy.agent(agent, service.administrationId);
    await doc('services', service.id).update(Codec.serviceMap(service));
  }
}
