import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:integration_test/integration_test.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:idara_rdv/data/repositories/local_repository.dart';
import 'package:idara_rdv/domain/entities/entities.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('SQLite natif : citoyen → réservation → agent → QR → persistance', (
    tester,
  ) async {
    tz.initializeTimeZones();
    var now = DateTime.utc(2026, 12, 3, 7);
    final dbPath =
        '${await getDatabasesPath()}/integration_${DateTime.now().microsecondsSinceEpoch}.db';
    final repo = await LocalRepository.open(path: dbPath, clock: () => now);
    final citizen = await repo.demoSignIn(agent: false);
    final slots =
        (await repo.catalogue()).slots
            .where((s) => s.serviceId == 'service_2' && s.availableAt(now))
            .toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final a = await repo.book(citizen, slots.first);
    await repo.signOut();
    final agent = await repo.demoSignIn(agent: true);
    now = a.start;
    expect(
      (await repo.verifyQr(agent, a.qrRef, complete: true)).status,
      AppointmentStatus.completed,
    );
    await repo.db.close();
    final restored = await LocalRepository.open(path: dbPath, clock: () => now);
    expect(
      (await restored.appointments(
        citizen,
      )).any((b) => b.id == a.id && b.status == AppointmentStatus.completed),
      isTrue,
    );
    await restored.db.close();
    await deleteDatabase(dbPath);
  });
}
