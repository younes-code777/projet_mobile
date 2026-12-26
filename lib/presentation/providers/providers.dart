import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/app_repository.dart';
import '../../data/services/reminder_service.dart';

final repositoryProvider = Provider<AppRepository>(
  (ref) => throw UnimplementedError('Repository injecté dans main'),
);
final initialUserProvider = Provider<UserProfile?>((ref) => null);
final preferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Préférences injectées dans main'),
);
final reminderProvider = Provider<ReminderService>((ref) => ReminderService());

class Session extends Notifier<UserProfile?> {
  @override
  UserProfile? build() => ref.read(initialUserProvider);
  void set(UserProfile? u) => state = u;
  Future<void> signOut() async {
    await ref.read(reminderProvider).cancelAll();
    await ref.read(repositoryProvider).signOut();
    state = null;
  }
}

final sessionProvider = NotifierProvider<Session, UserProfile?>(Session.new);

class Settings
    extends Notifier<({String language, bool dark, bool reminders})> {
  @override
  ({String language, bool dark, bool reminders}) build() {
    final p = ref.read(preferencesProvider);
    return (
      language: p.getString('language') ?? 'fr',
      dark: p.getBool('dark') ?? false,
      reminders: p.getBool('reminders') ?? true,
    );
  }

  Future<void> language(String s) async {
    await ref.read(preferencesProvider).setString('language', s);
    state = (language: s, dark: state.dark, reminders: state.reminders);
  }

  Future<void> dark(bool v) async {
    await ref.read(preferencesProvider).setBool('dark', v);
    state = (language: state.language, dark: v, reminders: state.reminders);
  }

  Future<void> reminders(bool v) async {
    await ref.read(preferencesProvider).setBool('reminders', v);
    state = (language: state.language, dark: state.dark, reminders: v);
    if (!v) await ref.read(reminderProvider).cancelAll();
  }
}

final settingsProvider =
    NotifierProvider<Settings, ({String language, bool dark, bool reminders})>(
      Settings.new,
    );
final catalogueProvider = FutureProvider<Catalogue>(
  (ref) => ref.watch(repositoryProvider).catalogue(),
);
final appointmentsProvider = FutureProvider<List<Appointment>>((ref) async {
  final u = ref.watch(sessionProvider);
  return u == null ? [] : ref.watch(repositoryProvider).appointments(u);
});
final inboxProvider = FutureProvider<List<InboxNotification>>((ref) async {
  final u = ref.watch(sessionProvider);
  return u == null ? [] : ref.watch(repositoryProvider).notifications(u);
});
void refreshData(WidgetRef ref) {
  ref.invalidate(catalogueProvider);
  ref.invalidate(appointmentsProvider);
  ref.invalidate(inboxProvider);
}

String errorMessage(Object e) {
  final text = e.toString();
  if (text.contains('permission-denied')) {
    return 'Accès refusé. Vérifiez votre compte et votre administration.';
  }
  if (text.contains('network') || text.contains('unavailable')) {
    return 'Connexion indisponible. Vérifiez le réseau puis réessayez.';
  }
  if (text.contains('invalid-credential') || text.contains('wrong-password')) {
    return 'Adresse ou mot de passe incorrect.';
  }
  if (text.contains('email-already-in-use')) {
    return 'Cette adresse est déjà utilisée.';
  }
  if (text.contains('too-many-requests')) {
    return 'Trop de tentatives. Réessayez plus tard.';
  }
  return text;
}

Future<T?> perform<T>(BuildContext context, Future<T> Function() action) async {
  try {
    return await action();
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
    return null;
  }
}
