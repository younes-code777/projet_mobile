import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/clock.dart';
import '../../../domain/entities/entities.dart';
import '../../../l10n/strings.dart';
import '../../providers/providers.dart';
import '../../widgets/components.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final form = GlobalKey<FormState>();
  late final TextEditingController name, phone;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    final u = ref.read(sessionProvider)!;
    name = TextEditingController(text: u.name);
    phone = TextEditingController(text: u.phone);
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(sessionProvider)!;
    return PageBody(
      children: [
        const Section('Mes informations'),
        const CircleAvatar(
          radius: 38,
          child: Icon(Icons.person_outline, size: 42),
        ),
        Text(u.email, textAlign: TextAlign.center),
        Text(
          u.isAgent ? 'Agent · ${u.administrationId}' : 'Citoyen',
          textAlign: TextAlign.center,
        ),
        Form(
          key: form,
          child: Column(
            children: [
              TextFormField(
                controller: name,
                decoration: InputDecoration(
                  labelText: translate(context, 'Nom fictif'),
                ),
                validator: (s) => s == null || s.trim().length < 2
                    ? 'Nom fictif requis'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: translate(context, 'Téléphone fictif'),
                ),
                validator: (s) =>
                    s != null &&
                        s.isNotEmpty &&
                        !RegExp(r'^[+0-9 ()-]{6,20}$').hasMatch(s)
                    ? 'Format invalide'
                    : null,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        if (!form.currentState!.validate()) return;
                        setState(() => busy = true);
                        final updated = await perform<UserProfile>(
                          context,
                          () => ref
                              .read(repositoryProvider)
                              .updateProfile(
                                u,
                                name.text.trim(),
                                phone.text.trim(),
                              ),
                        );
                        if (updated != null) {
                          ref.read(sessionProvider.notifier).set(updated);
                        }
                        if (mounted) setState(() => busy = false);
                      },
                child: const Label('Enregistrer'),
              ),
            ],
          ),
        ),
        Card(
          child: ListTile(
            title: const Label('Paramètres'),
            leading: const Icon(Icons.settings_outlined),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings'),
          ),
        ),
        OutlinedButton(
          onPressed: () async {
            await perform(
              context,
              () => ref.read(sessionProvider.notifier).signOut(),
            );
          },
          child: const Label('Se déconnecter'),
        ),
        const DemoNotice(),
      ],
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return PageBody(
      children: [
        const Section('Paramètres'),
        Surface(
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: s.language,
                decoration: InputDecoration(
                  labelText: translate(context, 'Langue'),
                ),
                items: const [
                  DropdownMenuItem(value: 'fr', child: Text('Français')),
                  DropdownMenuItem(value: 'ar', child: Text('العربية')),
                ],
                onChanged: (v) =>
                    ref.read(settingsProvider.notifier).language(v!),
              ),
              SwitchListTile(
                title: const Label('Thème sombre'),
                value: s.dark,
                onChanged: (v) => ref.read(settingsProvider.notifier).dark(v),
              ),
              SwitchListTile(
                title: const Label('Rappels locaux'),
                value: s.reminders,
                onChanged: (v) async {
                  await ref.read(settingsProvider.notifier).reminders(v);
                  if (v) {
                    final items = await ref.read(appointmentsProvider.future);
                    for (final a in items.where(
                      (a) =>
                          a.effectiveStatus(nowUtc()) ==
                          AppointmentStatus.confirmed,
                    )) {
                      await ref.read(reminderProvider).schedule(a);
                    }
                  }
                },
              ),
            ],
          ),
        ),
        FilledButton(
          onPressed: () async {
            final allowed = await perform<bool>(
              context,
              () => ref.read(reminderProvider).permission(),
            );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    allowed == true
                        ? 'Notifications locales autorisées.'
                        : 'Notifications non autorisées ou plateforme non prise en charge.',
                  ),
                ),
              );
            }
          },
          child: const Label('Autoriser les notifications'),
        ),
        if (AppConfig.isDemo && demoInstant != null)
          OutlinedButton(
            onPressed: () {
              advanceDemoClock(null);
              refreshData(ref);
            },
            child: const Text('DEMO : rétablir l’heure réelle'),
          ),
        Text('Mode ${AppConfig.mode} · Africa/Casablanca'),
        const Text(
          'Les rappels sont locaux (24 h et 1 h avant), sans service push distant. Android peut retarder une notification selon ses restrictions de batterie.',
        ),
        const DemoNotice(),
      ],
    );
  }
}

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncPanel(
    value: ref.watch(inboxProvider),
    retry: () => ref.invalidate(inboxProvider),
    builder: (items) => PageBody(
      children: [
        const Section('Notifications'),
        if (items.isEmpty) const EmptyPanel('Aucune notification'),
        for (final n in items)
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: Text(n.title),
              subtitle: Text('${n.body}\n${displayDate(n.createdAt)}'),
              isThreeLine: true,
            ),
          ),
      ],
    ),
  );
}
