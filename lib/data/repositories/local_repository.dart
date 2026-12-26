import 'dart:convert';
import 'package:cryptography/cryptography.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/errors/app_exception.dart';
import '../../core/utils/clock.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/app_repository.dart';
import '../../domain/usecases/booking_policy.dart';
import '../datasources/demo_seed.dart';
import '../models/codec.dart';

/// SQLite serialise les écritures. Le contrôle métier et l'écriture partagent la même transaction.
class LocalRepository implements AppRepository {
  LocalRepository(this.db, {DateTime Function()? clock})
    : clock = clock ?? nowUtc;
  final Database db;
  final DateTime Function() clock;
  static Future<LocalRepository> open({
    DatabaseFactory? factory,
    String? path,
    DateTime Function()? clock,
  }) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path ?? '${await f.getDatabasesPath()}/idara_rdv.db',
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, v) async {
          await db.execute(
            'CREATE TABLE documents (collection TEXT NOT NULL,id TEXT NOT NULL,payload TEXT NOT NULL,PRIMARY KEY(collection,id))',
          );
        },
      ),
    );
    final r = LocalRepository(db, clock: clock);
    await db.transaction((tx) async {
      final seed = demoSeed(r.clock());
      for (final c in seed.entries) {
        for (final d in c.value.entries) {
          if (await r.read(tx, c.key, d.key) == null) {
            await r.write(tx, c.key, d.key, d.value);
          }
        }
      }
    });
    return r;
  }

  Future<Json?> read(DatabaseExecutor tx, String c, String id) async {
    final rows = await tx.query(
      'documents',
      where: 'collection=? AND id=?',
      whereArgs: [c, id],
    );
    return rows.isEmpty
        ? null
        : jsonDecode(rows.first['payload'] as String) as Json;
  }

  Future<void> write(DatabaseExecutor tx, String c, String id, Json j) async {
    await tx.insert('documents', {
      'collection': c,
      'id': id,
      'payload': jsonEncode(j),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, Json>> all(DatabaseExecutor tx, String c) async {
    final rows = await tx.query(
      'documents',
      where: 'collection=?',
      whereArgs: [c],
    );
    return {
      for (final r in rows)
        r['id'] as String: jsonDecode(r['payload'] as String) as Json,
    };
  }

  @override
  Future<UserProfile?> restoreSession() async {
    final s = await read(db, 'settings', 'session');
    if (s == null) return null;
    final j = await read(db, 'users', s['id']);
    return j == null ? null : Codec.user(s['id'], j);
  }

  Future<UserProfile> session(String id, Json j) async {
    await write(db, 'settings', 'session', {'id': id});
    return Codec.user(id, j);
  }

  @override
  Future<UserProfile> demoSignIn({required bool agent}) async {
    final id = agent ? 'demo-agent' : 'demo-citizen';
    return session(id, (await read(db, 'users', id))!);
  }

  @override
  Future<UserProfile> signIn(String email, String password) async {
    final rows = await all(db, 'users');
    for (final e in rows.entries) {
      if (e.value['email'] == email.trim().toLowerCase()) {
        final salt = e.value['salt'];
        if (salt != null &&
            await hash(password, salt) == e.value['passwordHash']) {
          return session(e.key, e.value);
        }
      }
    }
    throw const AppException('Adresse ou mot de passe incorrect.');
  }

  Future<String> hash(String password, String salt) async {
    final key =
        await Pbkdf2(
          macAlgorithm: Hmac.sha256(),
          iterations: 210000,
          bits: 256,
        ).deriveKey(
          secretKey: SecretKey(utf8.encode(password)),
          nonce: utf8.encode(salt),
        );
    return base64Encode(await key.extractBytes());
  }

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

    email = email.trim().toLowerCase();
    final id = opaqueId(), salt = opaqueId();
    final digest = await hash(password, salt);
    return db.transaction((tx) async {
      if ((await all(tx, 'users')).values.any((u) => u['email'] == email)) {
        throw const AppException('Cette adresse est déjà utilisée.');
      }
      final u = UserProfile(id: id, name: name.trim(), email: email);
      final j = Codec.userMap(u)
        ..addAll({'salt': salt, 'passwordHash': digest});
      await write(tx, 'users', id, j);
      await write(tx, 'settings', 'session', {'id': id});
      return u;
    });
  }

  @override
  Future<void> resetPassword(String email) async {
    throw const AppException(
      'DEMO hors ligne : aucun e-mail envoyé. Utilisez les accès de démonstration ou créez un compte fictif.',
    );
  }

  @override
  Future<void> signOut() async {
    await db.delete(
      'documents',
      where: 'collection=? AND id=?',
      whereArgs: ['settings', 'session'],
    );
  }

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

    final j = (await read(db, 'users', user.id))!;
    j['name'] = name;
    j['phone'] = phone;
    await write(db, 'users', user.id, j);
    return Codec.user(user.id, j);
  }

  @override
  Future<Catalogue> catalogue() async => Catalogue(
    (await all(
      db,
      'administrations',
    )).entries.map((e) => Codec.administration(e.key, e.value)).toList(),
    (await all(
      db,
      'categories',
    )).entries.map((e) => Category(e.key, e.value['name'])).toList(),
    (await all(
      db,
      'services',
    )).entries.map((e) => Codec.service(e.key, e.value)).toList(),
    (await all(
      db,
      'time_slots',
    )).entries.map((e) => Codec.slot(e.key, e.value)).toList(),
  );
  @override
  Future<List<Appointment>> appointments(UserProfile user) async =>
      (await all(db, 'appointments')).entries
          .map((e) => Codec.appointment(e.key, e.value))
          .where(
            (a) => user.isAgent
                ? a.administrationId == user.administrationId
                : a.userId == user.id,
          )
          .toList()
        ..sort((a, b) => b.start.compareTo(a.start));
  @override
  Future<List<InboxNotification>> notifications(UserProfile user) async =>
      (await all(db, 'notifications')).entries
          .map((e) => Codec.notification(e.key, e.value))
          .where((n) => n.userId == user.id)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  Future<void> notify(
    DatabaseExecutor tx,
    String uid,
    String title,
    String body,
  ) async => write(tx, 'notifications', opaqueId(), {
    'userId': uid,
    'title': title,
    'body': body,
    'createdAt': clock().millisecondsSinceEpoch,
  });
  Future<TimeSlot> freshSlot(DatabaseExecutor tx, String id) async {
    final j = await read(tx, 'time_slots', id);
    if (j == null) throw const AppException('Créneau introuvable.');
    return Codec.slot(id, j);
  }

  Future<void> count(DatabaseExecutor tx, TimeSlot slot, int delta) async {
    final j = Codec.slotMap(slot);
    j['bookedCount'] = slot.bookedCount + delta;
    await write(tx, 'time_slots', slot.id, j);
  }

  Future<void> conflict(
    DatabaseExecutor tx,
    String uid,
    TimeSlot slot, {
    String? except,
  }) async {
    final rows = await all(tx, 'appointments');
    if (rows.entries.any(
      (e) =>
          e.key != except &&
          e.value['userId'] == uid &&
          e.value['status'] == 'confirmed' &&
          (Codec.date(
                e.value['start'],
              ).difference(slot.start).inMinutes).abs() <
              30,
    )) {
      throw const AppException(
        'Vous avez déjà un rendez-vous sur cette plage horaire.',
      );
    }
  }

  @override
  Future<Appointment> book(UserProfile user, TimeSlot selected) async {
    BookingPolicy.citizen(user);
    return db.transaction((tx) async {
      final slot = await freshSlot(tx, selected.id);
      BookingPolicy.available(slot, clock());
      await conflict(tx, user.id, slot);
      final s = await read(tx, 'services', slot.serviceId);
      if (s == null || s['active'] != true) {
        throw const AppException('Service fermé.');
      }
      final id = opaqueId(), now = clock();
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
      await write(tx, 'appointments', id, Codec.appointmentMap(a));
      await count(tx, slot, 1);
      await notify(tx, user.id, 'Rendez-vous confirmé', a.reference);
      return a;
    });
  }

  @override
  Future<void> cancel(UserProfile user, Appointment selected) async {
    await db.transaction((tx) async {
      final j = await read(tx, 'appointments', selected.id);
      if (j == null) throw const AppException('Rendez-vous introuvable.');
      final a = Codec.appointment(selected.id, j);
      BookingPolicy.change(user, a, clock());
      j['status'] = 'cancelled';
      j['updatedAt'] = clock().millisecondsSinceEpoch;
      await write(tx, 'appointments', a.id, j);
      await count(tx, await freshSlot(tx, a.slotId), -1);
      await notify(tx, user.id, 'Rendez-vous annulé', a.reference);
    });
  }

  @override
  Future<Appointment> reschedule(
    UserProfile user,
    Appointment selected,
    TimeSlot target,
  ) async => db.transaction((tx) async {
    final j = await read(tx, 'appointments', selected.id);
    if (j == null) throw const AppException('Rendez-vous introuvable.');
    final a = Codec.appointment(selected.id, j);
    BookingPolicy.change(user, a, clock());
    final slot = await freshSlot(tx, target.id);
    if (slot.id == a.slotId || slot.serviceId != a.serviceId) {
      throw const AppException('Choisissez un autre créneau du même service.');
    }
    BookingPolicy.available(slot, clock());
    await conflict(tx, user.id, slot, except: a.id);
    final old = await freshSlot(tx, a.slotId);
    j.addAll({
      'slotId': slot.id,
      'start': slot.start.millisecondsSinceEpoch,
      'updatedAt': clock().millisecondsSinceEpoch,
      'qrRef': opaqueId(),
    });
    await count(tx, old, -1);
    await count(tx, slot, 1);
    await write(tx, 'appointments', a.id, j);
    await notify(tx, user.id, 'Rendez-vous déplacé', a.reference);
    return Codec.appointment(a.id, j);
  });
  @override
  Future<Appointment> verifyQr(
    UserProfile user,
    String qr, {
    bool complete = false,
  }) async => db.transaction((tx) async {
    if (!user.isAgent) throw const AppException('Espace agent requis.');
    final matches = (await all(
      tx,
      'appointments',
    )).entries.where((e) => e.value['qrRef'] == qr.trim());
    if (matches.isEmpty) throw const AppException('QR inconnu ou remplacé.');
    final e = matches.first;
    final a = Codec.appointment(e.key, e.value);
    BookingPolicy.validate(user, a, clock());
    if (!complete) return a;
    final j = e.value
      ..['status'] = 'completed'
      ..['updatedAt'] = clock().millisecondsSinceEpoch;
    await write(tx, 'appointments', a.id, j);
    return Codec.appointment(a.id, j);
  });
  @override
  Future<void> saveSlot(UserProfile agent, TimeSlot slot) async {
    BookingPolicy.agent(agent, slot.administrationId);
    BookingPolicy.slot(slot);
    await db.transaction((tx) async {
      final service = await read(tx, 'services', slot.serviceId);
      if (service == null ||
          service['administrationId'] != agent.administrationId) {
        throw const AppException('Service non attribué.');
      }
      final old = await read(tx, 'time_slots', slot.id);
      if (old != null &&
          (old['serviceId'] != slot.serviceId ||
              old['start'] != slot.start.millisecondsSinceEpoch ||
              old['administrationId'] != slot.administrationId ||
              old['bookedCount'] != slot.bookedCount)) {
        throw const AppException(
          'Un créneau existant conserve sa date, son service et ses réservations. Actualisez.',
        );
      }
      if (!slot.start.isAfter(clock())) {
        throw const AppException('Créneau passé.');
      }
      await write(tx, 'time_slots', slot.id, Codec.slotMap(slot));
    });
  }

  @override
  Future<void> saveService(
    UserProfile agent,
    AdministrativeService service,
  ) async {
    BookingPolicy.agent(agent, service.administrationId);
    final old = await read(db, 'services', service.id);
    if (old == null || old['administrationId'] != agent.administrationId) {
      throw const AppException('Service non attribué.');
    }
    await write(db, 'services', service.id, Codec.serviceMap(service));
  }
}
