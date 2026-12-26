import 'package:timezone/timezone.dart' as tz;
import '../../core/utils/clock.dart';
import '../../domain/entities/entities.dart';
import '../models/codec.dart';

Map<String, Map<String, Json>> demoSeed(DateTime now) {
  final data = <String, Map<String, Json>>{};
  void add(String c, String id, Json j) =>
      data.putIfAbsent(c, () => {})[id] = j;
  add('administrations', 'mairie', {
    'name': 'Maison citoyenne Al Amal',
    'address': '12 avenue des Oliviers, Oujda — adresse fictive',
    'hours': 'Lun–ven · 08:30–16:30 (démo)',
  });
  add('administrations', 'prefecture', {
    'name': 'Centre administratif Nour',
    'address': '45 boulevard de la Paix, Oujda — adresse fictive',
    'hours': 'Lun–ven · 09:00–16:00 (démo)',
  });
  final names = [
    'Carte nationale d’identité',
    'Passeport',
    'Acte de naissance',
    'Certificat de résidence',
    'Légalisation de signature',
    'Certificat administratif',
    'État civil',
    'Permis de conduire',
  ];
  final cats = [
    'Identité',
    'Identité',
    'État civil',
    'Vie citoyenne',
    'Vie citoyenne',
    'Vie citoyenne',
    'État civil',
    'Mobilité',
  ];
  for (final c in cats.toSet()) {
    add('categories', c, {'name': c});
  }
  for (var i = 0; i < names.length; i++) {
    final admin = i < 2 || i == 7 ? 'prefecture' : 'mairie';
    final s = AdministrativeService(
      id: 'service_$i',
      name: names[i],
      category: cats[i],
      description:
          'Accueil et accompagnement pour ${names[i].toLowerCase()}. Exemple pédagogique : ceci ne décrit aucune procédure officielle.',
      administrationId: admin,
      documents: [
        'Pièce d’identité fictive',
        'Formulaire de démonstration',
        'Justificatif fictif selon la demande',
      ],
      duration: 30,
      icon: [
        'badge',
        'travel',
        'birth',
        'home',
        'signature',
        'document',
        'family',
        'car',
      ][i],
    );
    add('services', s.id, Codec.serviceMap(s));
    final today = localTime(now);
    for (var day = 0; day < 21; day++) {
      final date = tz.TZDateTime(
        oujda,
        today.year,
        today.month,
        today.day + day,
      );
      if (date.weekday > 5) continue;
      for (var half = 17; half < 32; half++) {
        final start = tz.TZDateTime(
          oujda,
          date.year,
          date.month,
          date.day,
          half ~/ 2,
          (half % 2) * 30,
        ).toUtc();
        final slot = TimeSlot(
          id: 's${i}_${start.millisecondsSinceEpoch}',
          serviceId: s.id,
          administrationId: admin,
          start: start,
          capacity: 2,
        );
        add('time_slots', slot.id, Codec.slotMap(slot));
      }
    }
  }
  for (final u in [
    const UserProfile(
      id: 'demo-citizen',
      name: 'Salma Démonstration',
      email: 'citoyen@example.test',
    ),
    const UserProfile(
      id: 'demo-agent',
      name: 'Amine Démonstration',
      email: 'agent@example.test',
      role: UserRole.agent,
      administrationId: 'mairie',
    ),
    const UserProfile(
      id: 'demo-agent-nour',
      name: 'Nour Démonstration',
      email: 'agent.nour@example.test',
      role: UserRole.agent,
      administrationId: 'prefecture',
    ),
  ]) {
    add('users', u.id, Codec.userMap(u));
  }
  return data;
}
