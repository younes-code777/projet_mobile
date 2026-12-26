import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/utils/clock.dart';
import '../../../core/config/app_config.dart';
import '../../../domain/entities/entities.dart';
import '../../../l10n/strings.dart';
import '../../providers/providers.dart';
import '../../widgets/components.dart';
import 'catalogue_screens.dart';

class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({super.key});
  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen> {
  AppointmentStatus? status;
  DateTime? date;
  @override
  Widget build(BuildContext context) => AsyncPanel(
    value: ref.watch(catalogueProvider),
    retry: () => ref.invalidate(catalogueProvider),
    builder: (c) => AsyncPanel(
      value: ref.watch(appointmentsProvider),
      retry: () => ref.invalidate(appointmentsProvider),
      builder: (items) {
        final filtered = items
            .where(
              (a) =>
                  (status == null || a.effectiveStatus(nowUtc()) == status) &&
                  (date == null ||
                      DateUtils.isSameDay(localTime(a.start), date)),
            )
            .toList();
        return PageBody(
          children: [
            Section(
              ref.watch(sessionProvider)!.isAgent
                  ? 'Historique'
                  : 'Mes rendez-vous',
            ),
            DropdownButtonFormField<String>(
              initialValue: 'all',
              decoration: InputDecoration(
                labelText: translate(context, 'Statut'),
              ),
              items: [
                const DropdownMenuItem(
                  value: 'all',
                  child: Label('Tous les statuts'),
                ),
                for (final s in AppointmentStatus.values)
                  DropdownMenuItem(value: s.name, child: Label(statusName(s))),
              ],
              onChanged: (v) => setState(
                () => status = v == 'all'
                    ? null
                    : AppointmentStatus.values.byName(v!),
              ),
            ),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      initialDate: date ?? localTime(nowUtc()),
                    );
                    if (d != null) setState(() => date = d);
                  },
                  icon: const Icon(Icons.date_range),
                  label: date == null
                      ? const Label('Date')
                      : Text('${date!.day}/${date!.month}/${date!.year}'),
                ),
                if (date != null)
                  TextButton(
                    onPressed: () => setState(() => date = null),
                    child: const Label('Supprimer le filtre'),
                  ),
              ],
            ),
            if (filtered.isEmpty) const EmptyPanel('Aucun rendez-vous'),
            for (final a in filtered) AppointmentTile(a, c),
          ],
        );
      },
    ),
  );
}

class AppointmentDetailScreen extends ConsumerStatefulWidget {
  const AppointmentDetailScreen(this.id, {super.key, this.confirmed = false});
  final String id;
  final bool confirmed;
  @override
  ConsumerState<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState
    extends ConsumerState<AppointmentDetailScreen> {
  bool busy = false;
  Future<void> cancel(Appointment a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Label('Annuler'),
        content: Text('Annuler ${a.reference} ? Le créneau sera libéré.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Label('Retour'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Label('Annuler'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => busy = true);
    try {
      await ref.read(repositoryProvider).cancel(ref.read(sessionProvider)!, a);
      refreshData(ref);
      await ref.read(reminderProvider).changed(a, 'Rendez-vous annulé');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AsyncPanel(
    value: ref.watch(catalogueProvider),
    retry: () => ref.invalidate(catalogueProvider),
    builder: (c) => AsyncPanel(
      value: ref.watch(appointmentsProvider),
      retry: () => ref.invalidate(appointmentsProvider),
      builder: (list) {
        final matches = list.where((a) => a.id == widget.id);
        if (matches.isEmpty) return const EmptyPanel('Aucun résultat');
        final a = matches.first;
        final status = a.effectiveStatus(nowUtc()),
            user = ref.watch(sessionProvider)!;
        final change =
            !user.isAgent &&
            status == AppointmentStatus.confirmed &&
            a.start.isAfter(nowUtc().add(const Duration(hours: 2)));
        return PageBody(
          children: [
            if (widget.confirmed)
              const Label(
                'Votre rendez-vous est réservé',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
              ),
            Section('Confirmation', trailing: StatusBadge(status)),
            Surface(
              child: Column(
                children: [
                  Label(
                    c.services.firstWhere((s) => s.id == a.serviceId).name,
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    displayDate(
                      a.start,
                      Localizations.localeOf(context).languageCode,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    c.administrations
                        .firstWhere((s) => s.id == a.administrationId)
                        .name,
                  ),
                  const SizedBox(height: 24),
                  if (status == AppointmentStatus.confirmed)
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(14),
                      child: QrImageView(
                        data: a.qrRef,
                        size: 210,
                        backgroundColor: Colors.white,
                        semanticsLabel:
                            'QR de réservation sans donnée personnelle',
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    a.reference,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Label(
                    'Présentez ce QR à l’agent pendant votre créneau.',
                    textAlign: TextAlign.center,
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: a.qrRef));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Référence QR copiée.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Label('Copier la référence'),
                  ),
                ],
              ),
            ),
            if (AppConfig.isDemo && status == AppointmentStatus.confirmed)
              OutlinedButton.icon(
                onPressed: () {
                  advanceDemoClock(a.start);
                  refreshData(ref);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'DEMO : heure simulée au début du créneau. Connectez-vous comme agent pour valider ce QR.',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.science_outlined),
                label: const Text('Démo : avancer à l’heure du rendez-vous'),
              ),
            const Label('Annulation et déplacement jusqu’à 2 h avant.'),
            if (change)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy ? null : () => cancel(a),
                      child: const Label('Annuler'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: busy
                          ? null
                          : () => context.push(
                              '/booking/${a.serviceId}?move=${a.id}',
                            ),
                      child: const Label('Déplacer'),
                    ),
                  ),
                ],
              ),
            const DemoNotice(),
          ],
        );
      },
    ),
  );
}
