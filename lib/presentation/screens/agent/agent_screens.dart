import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/clock.dart';
import '../../../domain/entities/entities.dart';
import '../../../l10n/strings.dart';
import '../../providers/providers.dart';
import '../../widgets/components.dart';
import '../citizen/catalogue_screens.dart';

class AgentDashboard extends ConsumerWidget {
  const AgentDashboard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncPanel(
    value: ref.watch(catalogueProvider),
    retry: () => ref.invalidate(catalogueProvider),
    builder: (c) => AsyncPanel(
      value: ref.watch(appointmentsProvider),
      retry: () => ref.invalidate(appointmentsProvider),
      builder: (items) {
        final today =
            items
                .where(
                  (a) => DateUtils.isSameDay(
                    localTime(a.start),
                    localTime(nowUtc()),
                  ),
                )
                .toList()
              ..sort((a, b) => a.start.compareTo(b.start));
        final done = items
            .where((a) => a.status == AppointmentStatus.completed)
            .length;
        return PageBody(
          children: [
            const Section('Tableau de bord'),
            Text(ref.watch(sessionProvider)!.name),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final stat in [
                  ('Aujourd’hui', today.length),
                  (
                    'Confirmé',
                    items
                        .where(
                          (a) =>
                              a.effectiveStatus(nowUtc()) ==
                              AppointmentStatus.confirmed,
                        )
                        .length,
                  ),
                  ('Effectué', done),
                  (
                    'Annulé',
                    items
                        .where((a) => a.status == AppointmentStatus.cancelled)
                        .length,
                  ),
                ])
                  SizedBox(
                    width: 145,
                    child: Surface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${stat.$2}',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: Palette.green,
                            ),
                          ),
                          Label(stat.$1),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const Section('Statistiques'),
            Surface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Présence : ${items.isEmpty ? 0 : (done / items.length * 100).round()} %',
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: items.isEmpty ? 0 : done / items.length,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${items.length} réservations · données de votre administration',
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => context.go('/scanner'),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Label('Scanner QR'),
                ),
                OutlinedButton(
                  onPressed: () => context.push('/agent/services'),
                  child: const Label('Gestion des services'),
                ),
                OutlinedButton(
                  onPressed: () => context.push('/agent/slots'),
                  child: const Label('Gestion des créneaux'),
                ),
                OutlinedButton(
                  onPressed: () => context.go('/appointments'),
                  child: const Label('Historique'),
                ),
              ],
            ),
            const Section('Aujourd’hui'),
            if (today.isEmpty) const EmptyPanel('Aucun rendez-vous'),
            for (final a in today) AppointmentTile(a, c),
            const DemoNotice(),
          ],
        );
      },
    ),
  );
}

class AgentServicesScreen extends ConsumerWidget {
  const AgentServicesScreen({super.key});
  Future<void> edit(
    BuildContext context,
    WidgetRef ref,
    AdministrativeService s,
  ) async {
    final name = TextEditingController(text: s.name),
        description = TextEditingController(text: s.description),
        documents = TextEditingController(text: s.documents.join('\n'));
    final form = GlobalKey<FormState>();
    var active = s.active;
    final result = await showDialog<AdministrativeService>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: const Label('Gestion des services'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(labelText: 'Service'),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Nom requis' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: description,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                      maxLines: 3,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Description requise'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: documents,
                      decoration: const InputDecoration(
                        labelText: 'Documents fictifs (une ligne par document)',
                      ),
                      maxLines: 4,
                    ),
                    SwitchListTile(
                      title: const Label('Actif'),
                      value: active,
                      onChanged: (v) => set(() => active = v),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Label('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  Navigator.pop(
                    ctx,
                    AdministrativeService(
                      id: s.id,
                      name: name.text.trim(),
                      category: s.category,
                      description: description.text.trim(),
                      administrationId: s.administrationId,
                      documents: documents.text
                          .split('\n')
                          .where((s) => s.trim().isNotEmpty)
                          .toList(),
                      duration: 30,
                      icon: s.icon,
                      active: active,
                    ),
                  );
                }
              },
              child: const Label('Enregistrer'),
            ),
          ],
        ),
      ),
    );
    if (result != null && context.mounted) {
      await perform(
        context,
        () => ref
            .read(repositoryProvider)
            .saveService(ref.read(sessionProvider)!, result),
      );
      ref.invalidate(catalogueProvider);
    }
    name.dispose();
    description.dispose();
    documents.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncPanel(
    value: ref.watch(catalogueProvider),
    retry: () => ref.invalidate(catalogueProvider),
    builder: (c) => PageBody(
      children: [
        const Section('Gestion des services'),
        for (final s in c.services.where(
          (s) =>
              s.administrationId ==
              ref.watch(sessionProvider)!.administrationId,
        ))
          Card(
            child: ListTile(
              leading: Icon(serviceIcon(s.icon), color: Palette.green),
              title: Label(s.name),
              subtitle: Label(s.active ? 'Actif' : 'Fermé'),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => edit(context, ref, s),
            ),
          ),
        const DemoNotice(),
      ],
    ),
  );
}

class AgentSlotsScreen extends ConsumerStatefulWidget {
  const AgentSlotsScreen({super.key});
  @override
  ConsumerState<AgentSlotsScreen> createState() => _AgentSlotsScreenState();
}

class _AgentSlotsScreenState extends ConsumerState<AgentSlotsScreen> {
  String? serviceId;
  DateTime day = localTime(nowUtc());
  Future<void> edit(Catalogue c, {TimeSlot? existing}) async {
    final services = c.services
        .where(
          (s) =>
              s.administrationId == ref.read(sessionProvider)!.administrationId,
        )
        .toList();
    if (services.isEmpty) return;
    var service = existing?.serviceId ?? serviceId ?? services.first.id;
    var date = existing == null ? day : localTime(existing.start),
        time = existing == null
            ? const TimeOfDay(hour: 9, minute: 0)
            : TimeOfDay.fromDateTime(localTime(existing.start));
    var active = existing?.active ?? true;
    final capacity = TextEditingController(text: '${existing?.capacity ?? 2}');
    final form = GlobalKey<FormState>();
    final result = await showDialog<TimeSlot>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Label(
            existing == null ? 'Créer un créneau' : 'Gestion des créneaux',
          ),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: service,
                      isExpanded: true,
                      items: [
                        for (final s in services)
                          DropdownMenuItem(value: s.id, child: Label(s.name)),
                      ],
                      onChanged: existing != null
                          ? null
                          : (v) => set(() => service = v!),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      title: Text('${date.day}/${date.month}/${date.year}'),
                      trailing: const Icon(Icons.date_range),
                      onTap: existing != null
                          ? null
                          : () async {
                              final d = await showDatePicker(
                                context: ctx,
                                firstDate: localTime(nowUtc()),
                                lastDate: localTime(
                                  nowUtc(),
                                ).add(const Duration(days: 120)),
                                initialDate: date,
                              );
                              if (d != null) set(() => date = d);
                            },
                    ),
                    ListTile(
                      title: Text(time.format(ctx)),
                      trailing: const Icon(Icons.schedule),
                      onTap: existing != null
                          ? null
                          : () async {
                              final t = await showTimePicker(
                                context: ctx,
                                initialTime: time,
                              );
                              if (t != null) set(() => time = t);
                            },
                    ),
                    TextFormField(
                      controller: capacity,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: translate(ctx, 'Capacité'),
                      ),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return n == null ||
                                n < 1 ||
                                n > 50 ||
                                n < (existing?.bookedCount ?? 0)
                            ? 'Capacité 1–50, au moins ${existing?.bookedCount ?? 0}.'
                            : null;
                      },
                    ),
                    SwitchListTile(
                      title: const Label('Actif'),
                      value: active,
                      onChanged: (v) => set(() => active = v),
                    ),
                    const Text('Créneaux de 30 min : début à :00 ou :30.'),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Label('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) {
                  final start = tz.TZDateTime(
                    oujda,
                    date.year,
                    date.month,
                    date.day,
                    time.hour,
                    time.minute,
                  ).toUtc();
                  Navigator.pop(
                    ctx,
                    TimeSlot(
                      id:
                          existing?.id ??
                          '${service}_${start.millisecondsSinceEpoch}',
                      serviceId: service,
                      administrationId: ref
                          .read(sessionProvider)!
                          .administrationId!,
                      start: start,
                      capacity: int.parse(capacity.text),
                      bookedCount: existing?.bookedCount ?? 0,
                      active: active,
                    ),
                  );
                }
              },
              child: const Label('Enregistrer'),
            ),
          ],
        ),
      ),
    );
    if (result != null && mounted) {
      await perform(
        context,
        () => ref
            .read(repositoryProvider)
            .saveSlot(ref.read(sessionProvider)!, result),
      );
      ref.invalidate(catalogueProvider);
    }
    capacity.dispose();
  }

  @override
  Widget build(BuildContext context) => AsyncPanel(
    value: ref.watch(catalogueProvider),
    retry: () => ref.invalidate(catalogueProvider),
    builder: (c) {
      final services = c.services
          .where(
            (s) =>
                s.administrationId ==
                ref.watch(sessionProvider)!.administrationId,
          )
          .toList();
      final slots =
          c.slots
              .where(
                (s) =>
                    s.administrationId ==
                        ref.watch(sessionProvider)!.administrationId &&
                    (serviceId == null || s.serviceId == serviceId) &&
                    DateUtils.isSameDay(localTime(s.start), day),
              )
              .toList()
            ..sort((a, b) => a.start.compareTo(b.start));
      return PageBody(
        children: [
          const Section('Gestion des créneaux'),
          FilledButton.icon(
            onPressed: () => edit(c),
            icon: const Icon(Icons.add),
            label: const Label('Créer un créneau'),
          ),
          DropdownButtonFormField<String>(
            initialValue: '',
            items: [
              const DropdownMenuItem(
                value: '',
                child: Label('Tous les services'),
              ),
              for (final s in services)
                DropdownMenuItem(value: s.id, child: Label(s.name)),
            ],
            onChanged: (v) => setState(() => serviceId = v == '' ? null : v),
          ),
          OutlinedButton(
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                initialDate: day,
              );
              if (d != null) setState(() => day = d);
            },
            child: Text('${day.day}/${day.month}/${day.year}'),
          ),
          if (slots.isEmpty) const EmptyPanel('Aucun résultat'),
          for (final s in slots)
            Card(
              child: ListTile(
                title: Text(displayDate(s.start)),
                subtitle: Text(
                  '${c.services.firstWhere((e) => e.id == s.serviceId).name} · ${s.bookedCount}/${s.capacity} · ${s.active ? 'ouvert' : 'fermé'}',
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => edit(c, existing: s),
              ),
            ),
        ],
      );
    },
  );
}

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});
  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final text = TextEditingController();
  bool camera = false, busy = false;
  Appointment? result;
  String? error;
  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> verify(String qr, {bool complete = false}) async {
    if (busy || qr.trim().isEmpty) return;
    setState(() {
      busy = true;
      camera = false;
      error = null;
    });
    try {
      final a = await ref
          .read(repositoryProvider)
          .verifyQr(ref.read(sessionProvider)!, qr.trim(), complete: complete);
      if (mounted) setState(() => result = a);
      if (complete) refreshData(ref);
    } catch (e) {
      if (mounted) {
        setState(() {
          error = errorMessage(e);
          result = null;
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      const Section('Scanner QR'),
      const Label('Présentez ce QR à l’agent pendant votre créneau.'),
      if (camera)
        SizedBox(
          height: 300,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: MobileScanner(
              onDetect: (capture) {
                final qr = capture.barcodes.firstOrNull?.rawValue;
                if (qr != null) verify(qr);
              },
              errorBuilder: (ctx, e) => Center(
                child: Text(
                  'Caméra indisponible : ${e.errorCode.name}. Autorisez la caméra dans les paramètres du téléphone.',
                ),
              ),
            ),
          ),
        ),
      OutlinedButton.icon(
        onPressed: busy ? null : () => setState(() => camera = !camera),
        icon: const Icon(Icons.camera_alt_outlined),
        label: Label(camera ? 'Fermer' : 'Ouvrir la caméra'),
      ),
      TextField(
        controller: text,
        decoration: InputDecoration(
          labelText: translate(context, 'Référence QR'),
          prefixIcon: const Icon(Icons.qr_code),
        ),
      ),
      FilledButton(
        onPressed: busy ? null : () => verify(text.text),
        child: busy
            ? const CircularProgressIndicator()
            : const Label('Vérifier'),
      ),
      if (error != null)
        Surface(
          color: Theme.of(context).colorScheme.errorContainer,
          child: Row(
            children: [
              const Icon(Icons.error_outline),
              const SizedBox(width: 12),
              Expanded(child: Text(error!)),
            ],
          ),
        ),
      if (result != null)
        Surface(
          child: Column(
            children: [
              const Icon(
                Icons.verified_outlined,
                color: Palette.green,
                size: 52,
              ),
              const SizedBox(height: 12),
              const Label('Vérification réussie'),
              Text(result!.reference),
              Text(displayDate(result!.start)),
              const SizedBox(height: 12),
              StatusBadge(result!.status),
              if (result!.status == AppointmentStatus.confirmed) ...[
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () => verify(result!.qrRef, complete: true),
                  child: const Label('Valider la présence'),
                ),
              ],
            ],
          ),
        ),
      const DemoNotice(),
    ],
  );
}
