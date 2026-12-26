import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/config/app_config.dart';
import '../../core/utils/clock.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/strings.dart';
import '../providers/providers.dart';

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.padding = 24});
  final List<Widget> children;
  final double padding;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1000),
      child: ListView(
        padding: EdgeInsets.all(padding),
        children: [
          for (final w in children) ...[w, const SizedBox(height: 18)],
        ],
      ),
    ),
  );
}

class Section extends StatelessWidget {
  const Section(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Label(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      ?trailing,
    ],
  );
}

class Surface extends StatelessWidget {
  const Surface({super.key, required this.child, this.color});
  final Widget child;
  final Color? color;
  @override
  Widget build(BuildContext context) => Card(
    semanticContainer: false,
    color: color,
    child: Padding(padding: const EdgeInsets.all(20), child: child),
  );
}

class DemoNotice extends StatelessWidget {
  const DemoNotice({super.key});
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.info_outline, size: 16),
      const SizedBox(width: 8),
      Expanded(
        child: Label(
          'Données fictives · aucune procédure officielle',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    ],
  );
}

class AsyncPanel<T> extends StatelessWidget {
  const AsyncPanel({
    super.key,
    required this.value,
    required this.builder,
    required this.retry,
  });
  final AsyncValue<T> value;
  final Widget Function(T) builder;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => value.when(
    data: builder,
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (e, s) => Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 42),
            const SizedBox(height: 16),
            Text(errorMessage(e)),
            const SizedBox(height: 16),
            FilledButton(onPressed: retry, child: const Label('Réessayer')),
          ],
        ),
      ),
    ),
  );
}

class EmptyPanel extends StatelessWidget {
  const EmptyPanel(this.title, {super.key, this.body});
  final String title;
  final String? body;
  @override
  Widget build(BuildContext context) => Surface(
    child: Column(
      children: [
        const Icon(Icons.event_note_outlined, size: 48, color: Palette.green),
        const SizedBox(height: 16),
        Label(title, style: Theme.of(context).textTheme.titleMedium),
        if (body != null) ...[
          const SizedBox(height: 8),
          Label(body!, textAlign: TextAlign.center),
        ],
      ],
    ),
  );
}

IconData serviceIcon(String icon) => switch (icon) {
  'badge' => Icons.badge_outlined,
  'travel' => Icons.public,
  'birth' => Icons.child_care_outlined,
  'home' => Icons.home_work_outlined,
  'signature' => Icons.draw_outlined,
  'family' => Icons.family_restroom,
  'car' => Icons.directions_car_outlined,
  _ => Icons.description_outlined,
};
String statusName(AppointmentStatus s) => switch (s) {
  AppointmentStatus.confirmed => 'Confirmé',
  AppointmentStatus.cancelled => 'Annulé',
  AppointmentStatus.completed => 'Effectué',
  AppointmentStatus.expired => 'Expiré',
};

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final AppointmentStatus status;
  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      AppointmentStatus.confirmed => Palette.green,
      AppointmentStatus.completed => Colors.blue,
      AppointmentStatus.cancelled => Colors.red,
      AppointmentStatus.expired => Colors.grey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Label(
        statusName(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  const ServiceCard(this.service, {super.key, this.subtitle});
  final AdministrativeService service;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => context.push('/service/${service.id}'),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Palette.green.withValues(alpha: .08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(serviceIcon(service.icon), color: Palette.green),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Label(
                    service.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Label(
                    subtitle ?? service.category,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 20),
          ],
        ),
      ),
    ),
  );
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child, required this.location});
  final Widget child;
  final String location;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(sessionProvider);
    final agent = u?.isAgent ?? false;
    final paths = agent
        ? ['/agent', '/appointments', '/scanner', '/profile']
        : ['/home', '/services', '/appointments', '/profile'];
    var index = paths.indexWhere((p) => location == p);
    if (index < 0) index = 0;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.account_balance, color: Palette.green),
            const SizedBox(width: 10),
            const Text(
              'Idara RDV',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: Palette.gold.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                demoInstant != null ? 'DEMO ⏱' : AppConfig.mode,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: translate(context, 'Actualiser'),
            onPressed: () => refreshData(ref),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: translate(context, 'Notifications'),
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: SafeArea(child: child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(paths[i]),
        destinations: agent
            ? [
                NavigationDestination(
                  icon: const Icon(Icons.space_dashboard_outlined),
                  label: translate(context, 'Accueil'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: translate(context, 'Rendez-vous'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.qr_code_scanner),
                  label: translate(context, 'Scanner QR'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline),
                  label: translate(context, 'Profil'),
                ),
              ]
            : [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  label: translate(context, 'Accueil'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.grid_view_outlined),
                  label: translate(context, 'Services'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: translate(context, 'Rendez-vous'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline),
                  label: translate(context, 'Profil'),
                ),
              ],
      ),
    );
  }
}
