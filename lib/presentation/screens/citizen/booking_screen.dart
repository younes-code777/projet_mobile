import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/clock.dart';
import '../../../domain/entities/entities.dart';
import '../../../l10n/strings.dart';
import '../../providers/providers.dart';
import '../../widgets/components.dart';

class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen(this.serviceId, {super.key, this.moveId});
  final String serviceId;
  final String? moveId;
  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  DateTime selected = localTime(nowUtc()), focused = localTime(nowUtc());
  TimeSlot? slot;
  bool busy = false;
  Future<void> confirm(Catalogue c) async {
    if (slot == null || busy) return;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Label('Récapitulatif'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Label(c.services.firstWhere((s) => s.id == widget.serviceId).name),
            const SizedBox(height: 12),
            Text(
              displayDate(
                slot!.start,
                Localizations.localeOf(context).languageCode,
              ),
            ),
            const SizedBox(height: 12),
            const Label('Heure de Casablanca'),
            const SizedBox(height: 12),
            const Label('Annulation et déplacement jusqu’à 2 h avant.'),
            const SizedBox(height: 12),
            const DemoNotice(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Label('Retour'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Label('Confirmer la réservation'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    setState(() => busy = true);
    final a = await perform<Appointment>(context, () async {
      final repo = ref.read(repositoryProvider),
          user = ref.read(sessionProvider)!;
      final Appointment result;
      if (widget.moveId == null) {
        result = await repo.book(user, slot!);
      } else {
        final list = await repo.appointments(user);
        result = await repo.reschedule(
          user,
          list.firstWhere((a) => a.id == widget.moveId),
          slot!,
        );
      }
      return result;
    });
    if (a != null) {
      if (ref.read(settingsProvider).reminders) {
        try {
          final allowed = await ref.read(reminderProvider).permission();
          if (allowed) {
            await ref
                .read(reminderProvider)
                .schedule(
                  a,
                  title: widget.moveId == null
                      ? 'Rendez-vous confirmé'
                      : 'Rendez-vous déplacé',
                );
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Réservation enregistrée. Notifications locales non autorisées sur cet appareil.',
                  ),
                ),
              );
            }
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Réservation enregistrée. Rappels indisponibles : ${errorMessage(e)}',
                ),
              ),
            );
          }
        }
      }
      refreshData(ref);
      if (mounted) context.go('/appointment/${a.id}?confirmed=true');
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => AsyncPanel(
    value: ref.watch(catalogueProvider),
    retry: () => ref.invalidate(catalogueProvider),
    builder: (c) {
      final slots =
          c.slots
              .where(
                (s) =>
                    s.serviceId == widget.serviceId && s.availableAt(nowUtc()),
              )
              .toList()
            ..sort((a, b) => a.start.compareTo(b.start));
      final daySlots = slots
          .where((s) => isSameDay(localTime(s.start), selected))
          .toList();
      return PageBody(
        children: [
          const Section('Choisir un créneau'),
          Label(c.services.firstWhere((s) => s.id == widget.serviceId).name),
          Surface(
            child: TableCalendar<void>(
              locale: Localizations.localeOf(context).languageCode,
              firstDay: DateTime(
                localTime(nowUtc()).year,
                localTime(nowUtc()).month,
                localTime(nowUtc()).day,
              ),
              lastDay: localTime(nowUtc()).add(const Duration(days: 120)),
              focusedDay: focused,
              selectedDayPredicate: (d) => isSameDay(d, selected),
              enabledDayPredicate: (d) =>
                  slots.any((s) => isSameDay(localTime(s.start), d)),
              availableCalendarFormats: const {CalendarFormat.month: 'Mois'},
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
              ),
              calendarStyle: const CalendarStyle(
                selectedDecoration: BoxDecoration(
                  color: Palette.green,
                  shape: BoxShape.circle,
                ),
                todayDecoration: BoxDecoration(
                  color: Palette.navy,
                  shape: BoxShape.circle,
                ),
              ),
              onDaySelected: (d, f) => setState(() {
                selected = d;
                focused = f;
                slot = null;
              }),
              onPageChanged: (f) => focused = f,
            ),
          ),
          const Section('Créneaux disponibles'),
          const Label('Heure de Casablanca'),
          if (daySlots.isEmpty)
            const EmptyPanel('Aucun créneau disponible ce jour.'),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final s in daySlots)
                ChoiceChip(
                  label: Text(
                    '${DateFormat.Hm().format(localTime(s.start))} · ${s.capacity - s.bookedCount}',
                  ),
                  selected: s.id == slot?.id,
                  onSelected: (_) => setState(() => slot = s),
                ),
            ],
          ),
          FilledButton(
            onPressed: slot == null || busy ? null : () => confirm(c),
            child: busy
                ? const CircularProgressIndicator()
                : const Label('Continuer'),
          ),
          const DemoNotice(),
        ],
      );
    },
  );
}
