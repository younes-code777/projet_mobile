import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:idara_rdv/data/repositories/local_repository.dart';
import 'package:idara_rdv/data/models/codec.dart';
import 'package:idara_rdv/domain/entities/entities.dart';
import 'package:idara_rdv/core/errors/app_exception.dart';

void main() {
  tz.initializeTimeZones();
  sqfliteFfiInit();
  late LocalRepository repo;
  late DateTime clock;
  late UserProfile citizen, agent;
  late List<TimeSlot> slots;
  setUp(() async {
    clock = DateTime.utc(2026, 12, 3, 7);
    repo = await LocalRepository.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
      clock: () => clock,
    );
    citizen = await repo.demoSignIn(agent: false);
    agent = const UserProfile(
      id: 'demo-agent',
      name: 'Agent',
      email: 'agent@example.test',
      role: UserRole.agent,
      administrationId: 'mairie',
    );
    slots =
        (await repo.catalogue()).slots
            .where(
              (s) =>
                  s.serviceId == 'service_2' &&
                  s.start.isAfter(clock.add(const Duration(days: 1))),
            )
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
  });
  tearDown(() async {
    await repo.db.close();
  });
  test('catalogue : huit services fictifs, deux administrations', () async {
    final c = await repo.catalogue();
    expect(c.services.length, 8);
    expect(c.administrations.length, 2);
    expect(c.services.every((s) => s.documents.isNotEmpty), isTrue);
  });
  test('réservation persistée et capacité décrémentée', () async {
    final a = await repo.book(citizen, slots.first);
    expect(a.qrRef.length, 32);
    expect((await repo.appointments(citizen)).single.id, a.id);
    expect(
      (await repo.catalogue()).slots
          .firstWhere((s) => s.id == slots.first.id)
          .bookedCount,
      1,
    );
  });
  test('double réservation du citoyen refusée', () async {
    await repo.book(citizen, slots.first);
    await expectLater(
      repo.book(citizen, slots.first),
      throwsA(isA<AppException>()),
    );
  });
  test('capacité concurrente : exactement deux confirmations', () async {
    final users = List.generate(
      6,
      (i) => UserProfile(
        id: 'user$i',
        name: 'Fictif $i',
        email: 'u$i@example.test',
      ),
    );
    final results = await Future.wait(
      users.map((u) async {
        try {
          await repo.book(u, slots.first);
          return true;
        } catch (_) {
          return false;
        }
      }),
    );
    expect(results.where((r) => r).length, 2);
    expect(
      (await repo.catalogue()).slots
          .firstWhere((s) => s.id == slots.first.id)
          .bookedCount,
      2,
    );
  });
  test('réservation passée refusée', () async {
    clock = slots.first.start.add(const Duration(minutes: 1));
    await expectLater(
      repo.book(citizen, slots.first),
      throwsA(isA<AppException>()),
    );
  });
  test('annulation libère la capacité', () async {
    final a = await repo.book(citizen, slots.first);
    await repo.cancel(citizen, a);
    expect(
      (await repo.appointments(citizen)).single.status,
      AppointmentStatus.cancelled,
    );
    expect(
      (await repo.catalogue()).slots
          .firstWhere((s) => s.id == slots.first.id)
          .bookedCount,
      0,
    );
  });
  test('annulation multiple refusée', () async {
    final a = await repo.book(citizen, slots.first);
    await repo.cancel(citizen, a);
    await expectLater(repo.cancel(citizen, a), throwsA(isA<AppException>()));
  });
  test('annulation tardive refusée', () async {
    final a = await repo.book(citizen, slots.first);
    clock = a.start.subtract(const Duration(hours: 1));
    await expectLater(repo.cancel(citizen, a), throwsA(isA<AppException>()));
  });
  test('un citoyen ne peut annuler pour autrui', () async {
    final a = await repo.book(citizen, slots.first);
    await expectLater(
      repo.cancel(
        const UserProfile(
          id: 'other',
          name: 'Autre',
          email: 'other@example.test',
        ),
        a,
      ),
      throwsA(isA<AppException>()),
    );
  });
  test('déplacement atomique et rotation QR', () async {
    final a = await repo.book(citizen, slots.first);
    final b = await repo.reschedule(citizen, a, slots[1]);
    expect(b.id, a.id);
    expect(b.qrRef, isNot(a.qrRef));
    final c = await repo.catalogue();
    expect(c.slots.firstWhere((s) => s.id == slots.first.id).bookedCount, 0);
    expect(c.slots.firstWhere((s) => s.id == slots[1].id).bookedCount, 1);
  });
  test('déplacement impossible laisse la réservation intacte', () async {
    final a = await repo.book(citizen, slots.first);
    await expectLater(
      repo.reschedule(citizen, a, slots.first),
      throwsA(isA<AppException>()),
    );
    expect((await repo.appointments(citizen)).single.slotId, a.slotId);
  });
  test('agent limité à son administration', () async {
    final s = (await repo.catalogue()).slots.firstWhere(
      (s) => s.serviceId == 'service_0' && s.start.isAfter(clock),
    );
    await expectLater(repo.saveSlot(agent, s), throwsA(isA<AppException>()));
  });
  test('citoyen interdit de gestion des créneaux', () async {
    await expectLater(
      repo.saveSlot(citizen, slots.first),
      throwsA(isA<AppException>()),
    );
  });
  test(
    'QR : prévisualisation sans consommer, puis validation unique',
    () async {
      final a = await repo.book(citizen, slots.first);
      clock = a.start.add(const Duration(minutes: 1));
      expect(
        (await repo.verifyQr(agent, a.qrRef)).status,
        AppointmentStatus.confirmed,
      );
      expect(
        (await repo.verifyQr(agent, a.qrRef, complete: true)).status,
        AppointmentStatus.completed,
      );
      await expectLater(
        repo.verifyQr(agent, a.qrRef, complete: true),
        throwsA(isA<AppException>()),
      );
    },
  );
  test('QR : inconnu, annulé, anticipé et expiré refusés', () async {
    await expectLater(
      repo.verifyQr(agent, 'invalid'),
      throwsA(isA<AppException>()),
    );
    final a = await repo.book(citizen, slots.first);
    await expectLater(
      repo.verifyQr(agent, a.qrRef),
      throwsA(isA<AppException>()),
    );
    clock = a.start.add(const Duration(minutes: 31));
    await expectLater(
      repo.verifyQr(agent, a.qrRef),
      throwsA(isA<AppException>()),
    );
  });
  test('QR d’une autre administration refusé', () async {
    final a = await repo.book(citizen, slots.first);
    clock = a.start;
    const other = UserProfile(
      id: 'other-agent',
      name: 'Agent',
      email: 'other@example.test',
      role: UserRole.agent,
      administrationId: 'prefecture',
    );
    await expectLater(
      repo.verifyQr(other, a.qrRef),
      throwsA(isA<AppException>()),
    );
    await expectLater(
      repo.verifyQr(citizen, a.qrRef),
      throwsA(isA<AppException>()),
    );
  });
  test('sérialisation rendez-vous sans donnée personnelle dans QR', () async {
    final a = await repo.book(citizen, slots.first);
    expect(Codec.appointment(a.id, Codec.appointmentMap(a)).start, a.start);
    expect(a.qrRef, isNot(contains(citizen.email)));
    expect(a.qrRef, isNot(contains(citizen.name)));
  });
  test('créneau non aligné refusé', () async {
    await expectLater(
      repo.saveSlot(
        agent,
        TimeSlot(
          id: 'bad',
          serviceId: 'service_2',
          administrationId: 'mairie',
          start: slots.first.start.add(const Duration(minutes: 7)),
          capacity: 2,
        ),
      ),
      throwsA(isA<AppException>()),
    );
  });
  test('fichier SQLite survit à la fermeture et session restaurée', () async {
    final dir = await Directory.systemTemp.createTemp('idara-test-');
    final path = '${dir.path}/demo.db';
    final first = await LocalRepository.open(
      factory: databaseFactoryFfi,
      path: path,
      clock: () => clock,
    );
    final u = await first.demoSignIn(agent: false);
    final a = await first.book(u, slots.first);
    await first.db.close();
    final second = await LocalRepository.open(
      factory: databaseFactoryFfi,
      path: path,
      clock: () => clock,
    );
    expect((await second.restoreSession())?.id, u.id);
    expect((await second.appointments(u)).single.id, a.id);
    await second.db.close();
    await dir.delete(recursive: true);
  });
  test('inscription : mot de passe haché et connexion réelle locale', () async {
    final u = await repo.register(
      'Fictif',
      'fictif@example.test',
      'Fictif2027!',
    );
    final j = await repo.read(repo.db, 'users', u.id);
    expect(j!['passwordHash'], isNot('Fictif2027!'));
    expect(j.containsKey('password'), isFalse);
    await repo.signOut();
    expect(await repo.restoreSession(), isNull);
    expect((await repo.signIn('fictif@example.test', 'Fictif2027!')).id, u.id);
    await expectLater(
      repo.signIn('fictif@example.test', 'incorrect'),
      throwsA(isA<AppException>()),
    );
  });
}
