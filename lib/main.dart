import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'app.dart';
import 'core/config/app_config.dart';
import 'core/errors/app_exception.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/local_repository.dart';
import 'data/repositories/firebase_repository.dart';
import 'domain/repositories/app_repository.dart';
import 'presentation/providers/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tz.initializeTimeZones();
  await initializeDateFormatting('fr');
  await initializeDateFormatting('ar');
  try {
    final AppRepository repo;
    if (AppConfig.isDemo) {
      if (kIsWeb) databaseFactory = databaseFactoryFfiWebNoWebWorker;
      repo = await LocalRepository.open(path: kIsWeb ? 'idara_rdv.db' : null);
    } else if (AppConfig.mode == 'FIREBASE') {
      if (AppConfig.apiKey.isEmpty ||
          AppConfig.appId.isEmpty ||
          AppConfig.projectId.isEmpty ||
          AppConfig.senderId.isEmpty) {
        throw const AppException(
          'Mode FIREBASE : configuration absente. Consultez docs/CONFIGURATION_FIREBASE.md. Aucun accès Firebase simulé.',
        );
      }
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: AppConfig.apiKey,
          appId: AppConfig.appId,
          projectId: AppConfig.projectId,
          messagingSenderId: AppConfig.senderId,
        ),
      );
      if (AppConfig.emulator) {
        await FirebaseAuth.instance.useAuthEmulator(
          AppConfig.emulatorHost,
          9099,
        );
        FirebaseFirestore.instance.useFirestoreEmulator(
          AppConfig.emulatorHost,
          8080,
        );
      }
      repo = FirebaseRepository(
        FirebaseAuth.instance,
        FirebaseFirestore.instance,
      );
    } else {
      throw const AppException('APP_MODE doit valoir DEMO ou FIREBASE.');
    }
    final user = await repo.restoreSession(),
        prefs = await SharedPreferences.getInstance();
    runApp(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(repo),
          initialUserProvider.overrideWithValue(user),
          preferencesProvider.overrideWithValue(prefs),
        ],
        child: const IdaraApp(),
      ),
    );
  } catch (e, stack) {
    debugPrintStack(label: e.toString(), stackTrace: stack);
    runApp(
      MaterialApp(
        theme: appTheme(Brightness.light),
        home: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.warning_amber_rounded, size: 54),
                    const SizedBox(height: 20),
                    const Text(
                      'Idara RDV — démarrage impossible',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(errorMessage(e)),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: main,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
