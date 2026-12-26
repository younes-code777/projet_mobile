import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/clock.dart';
import '../../../domain/entities/entities.dart';
import '../../../l10n/strings.dart';
import '../../providers/providers.dart';
import '../../widgets/components.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider)!;
    return AsyncPanel(
      value: ref.watch(catalogueProvider),
      retry: () => ref.invalidate(catalogueProvider),
      builder: (c) => PageBody(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Label('Bienvenue', style: TextStyle(fontSize: 14)),
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Chip(
                avatar: Icon(Icons.location_on_outlined, size: 16),
                label: Text('Oujda'),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Palette.navy, Color(0xFF17515B)],
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Label(
                  'Le service public, à votre rythme.',
                  style: TextStyle(
                    fontSize: 29,
                    height: 1.18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                const Label(
                  'Simplifiez vos démarches à Oujda.',
                  style: TextStyle(color: Color(0xFFCBDDDF)),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Palette.navy,
                  ),
                  onPressed: () => context.go('/services'),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Label('Prendre rendez-vous'),
                ),
              ],
            ),
          ),
          const DemoNotice(),
          const Section('Votre prochain rendez-vous'),
          AsyncPanel(
            value: ref.watch(appointmentsProvider),
            retry: () => ref.invalidate(appointmentsProvider),
            builder: (items) {
              final next =
                  items
                      .where(
                        (a) =>
                            a.effectiveStatus(nowUtc()) ==
                            AppointmentStatus.confirmed,
                      )
                      .toList()
                    ..sort((a, b) => a.start.compareTo(b.start));
              return next.isEmpty
                  ? const EmptyPanel(
                      'Aucun rendez-vous',
                      body:
                          'Explorez les services pour réserver votre premier rendez-vous.',
                    )
                  : AppointmentTile(next.first, c);
            },
          ),
          Section(
            'Administrations',
            trailing: TextButton(
              onPressed: () => context.push('/administrations'),
              child: const Label('Voir tout'),
            ),
          ),
          for (final a in c.administrations)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: const Icon(
                  Icons.account_balance_outlined,
                  color: Palette.green,
                ),
                title: Text(
                  a.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(a.address),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => context.push('/services?admin=${a.id}'),
              ),
            ),
          Section(
            'Services',
            trailing: TextButton(
              onPressed: () => context.go('/services'),
              child: const Label('Voir tout'),
            ),
          ),
          for (final s in c.services.where((s) => s.active).take(3))
            ServiceCard(s),
        ],
      ),
    );
  }
}

class AdministrationsScreen extends ConsumerWidget {
  const AdministrationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncPanel(
    value: ref.watch(catalogueProvider),
    retry: () => ref.invalidate(catalogueProvider),
    builder: (c) => PageBody(
      children: [
        const Section('Choisissez votre administration'),
        for (final a in c.administrations)
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Text(a.address),
                Text(a.hours),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.push('/services?admin=${a.id}'),
                  child: const Label('Services'),
                ),
              ],
            ),
          ),
        const DemoNotice(),
      ],
    ),
  );
}

class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key, this.administrationId});
  final String? administrationId;
  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  String query = '', category = 'Toutes';
  String? admin;
  @override
  void initState() {
    super.initState();
    admin = widget.administrationId;
  }

  @override
  Widget build(BuildContext context) => AsyncPanel(
    value: ref.watch(catalogueProvider),
    retry: () => ref.invalidate(catalogueProvider),
    builder: (c) {
      final visible = c.services
          .where(
            (s) =>
                s.active &&
                (admin == null || s.administrationId == admin) &&
                (category == 'Toutes' || s.category == category) &&
                translate(
                  context,
                  s.name,
                ).toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
      return PageBody(
        children: [
          const Section('Tous les services'),
          const Label('Données fictives · aucune procédure officielle'),
          TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText: translate(context, 'Rechercher un service'),
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: admin ?? '',
            decoration: InputDecoration(
              labelText: translate(context, 'Administration'),
            ),
            items: [
              DropdownMenuItem(value: '', child: Label('Toutes')),
              for (final a in c.administrations)
                DropdownMenuItem(value: a.id, child: Text(a.name)),
            ],
            onChanged: (v) => setState(() => admin = v == '' ? null : v),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final v in ['Toutes', ...c.categories.map((e) => e.name)])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Label(v),
                      selected: v == category,
                      onSelected: (_) => setState(() => category = v),
                    ),
                  ),
              ],
            ),
          ),
          if (visible.isEmpty) const EmptyPanel('Aucun résultat'),
          for (final s in visible)
            ServiceCard(
              s,
              subtitle: c.administrations
                  .firstWhere((a) => a.id == s.administrationId)
                  .name,
            ),
        ],
      );
    },
  );
}

class ServiceDetailScreen extends ConsumerWidget {
  const ServiceDetailScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncPanel(
    value: ref.watch(catalogueProvider),
    retry: () => ref.invalidate(catalogueProvider),
    builder: (c) {
      final items = c.services.where((s) => s.id == id);
      if (items.isEmpty) return const EmptyPanel('Aucun résultat');
      final s = items.first,
          a = c.administrations.firstWhere((a) => a.id == s.administrationId);
      return PageBody(
        children: [
          Icon(serviceIcon(s.icon), size: 66, color: Palette.green),
          Label(
            s.name,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Label(s.category)),
              Chip(
                avatar: const Icon(Icons.schedule, size: 16),
                label: Text('${s.duration} min'),
              ),
            ],
          ),
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.name,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(a.address),
                const SizedBox(height: 10),
                Text(a.hours),
              ],
            ),
          ),
          Label(s.description),
          const Section('Documents indicatifs'),
          for (final d in s.documents)
            Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Palette.green,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(child: Label(d)),
              ],
            ),
          const DemoNotice(),
          if (!(ref.watch(sessionProvider)?.isAgent ?? false))
            FilledButton.icon(
              onPressed: s.active
                  ? () => context.push('/booking/${s.id}')
                  : null,
              icon: const Icon(Icons.calendar_month),
              label: const Label('Prendre rendez-vous'),
            ),
        ],
      );
    },
  );
}

class AppointmentTile extends StatelessWidget {
  const AppointmentTile(this.appointment, this.catalogue, {super.key});
  final Appointment appointment;
  final Catalogue catalogue;
  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final s = catalogue.services.where((s) => s.id == a.serviceId).firstOrNull;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => context.push('/appointment/${a.id}'),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Label(
                      s?.name ?? a.serviceId,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  StatusBadge(a.effectiveStatus(nowUtc())),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: Palette.green,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      displayDate(
                        a.start,
                        Localizations.localeOf(context).languageCode,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(a.reference, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
