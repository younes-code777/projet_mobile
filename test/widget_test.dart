import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:intl/date_symbol_data_local.dart';
import 'package:idara_rdv/app.dart';
import 'package:idara_rdv/data/repositories/local_repository.dart';
import 'package:idara_rdv/presentation/providers/providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LocalRepository repo;
  late SharedPreferences prefs;
  setUp(() async {
    tz.initializeTimeZones();
    await initializeDateFormatting('fr');
    await initializeDateFormatting('ar');
    sqfliteFfiInit();
    repo = await LocalRepository.open(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    SharedPreferences.setMockInitialValues({'onboarded': true});
    prefs = await SharedPreferences.getInstance();
  });
  tearDown(() async {
    await repo.db.close();
  });
  Future<void> start(WidgetTester t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(repo),
          preferencesProvider.overrideWithValue(prefs),
        ],
        child: const IdaraApp(),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('formulaire refuse adresse et mot de passe invalides', (t) async {
    await start(t);
    await t.tap(find.text('Se connecter'));
    await t.pumpAndSettle();
    expect(find.text('Adresse e-mail invalide.'), findsOneWidget);
    expect(find.text('Utilisez au moins 8 caractères.'), findsOneWidget);
  });
  testWidgets('navigation DEMO citoyen et catalogue', (t) async {
    await start(t);
    await t.scrollUntilVisible(
      find.text('Démo citoyen'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.text('Démo citoyen'));
    await t.pumpAndSettle();
    expect(find.text('Salma Démonstration'), findsOneWidget);
    await t.tap(find.byIcon(Icons.grid_view_outlined));
    await t.pumpAndSettle();
    expect(find.text('Tous les services'), findsOneWidget);
    expect(find.text('Carte nationale d’identité'), findsOneWidget);
  });
  testWidgets('navigation agent et statistiques calculées', (t) async {
    await start(t);
    await t.scrollUntilVisible(
      find.text('Démo agent'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await t.tap(find.text('Démo agent'));
    await t.pumpAndSettle();
    expect(find.text('Tableau de bord'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(4));
  });
  testWidgets('français/arabe et RTL réels', (t) async {
    await prefs.setString('language', 'ar');
    await start(t);
    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(Directionality.of(t.element(find.byType(Form))), TextDirection.rtl);
  });
}
