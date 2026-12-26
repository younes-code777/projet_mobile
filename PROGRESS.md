# Idara RDV — suivi réel

Dernière mise à jour : 3 décembre 2026. Prototype universitaire indépendant ; toutes les données métier sont fictives. Développement assisté par Codex, déclaré dans les sources et le rapport.

## Phase 1 — Analyse officielle et environnement

- [x] PDF fourni ensuite par chemin local : huit pages lues intégralement ; sujet 35 confirmé page 6.
- [x] Exigences, barème, jalons, dépôt du 01/01/2027 à 00h00 et déclaration IA relevés.
- [x] Flutter stable 3.44.0 / Dart 3.12.0 vérifiés avec `flutter doctor -v`.
- [x] Vérification des packages sur pub.dev, contraintes SDK et résolution de dépendances réelle.
- [!] Licences Android partielles ; Xcode incomplet ; CocoaPods absent ; aucun téléphone Android connecté.

## Phase 2 — Conception

- [x] Cahier des charges, besoins, user stories, backlog et descriptions des cas d’utilisation.
- [x] Sources Mermaid : cas d’utilisation, classes, séquence de réservation et validation QR.
- [x] Schéma de données, architecture et décisions documentés.

## Phases 3 et 4 — Structure et Design System

- [x] Projet Android/iOS/web ; couches data/domain/presentation et injection Riverpod.
- [x] Design System Material 3, palettes claire/sombre, champs, cartes, états et badges.
- [x] Identité et icône propres au projet ; captures réelles d’aperçu web.

## Phase 5 — Comptes et rôles

- [x] Inscription citoyenne, connexion, session persistante, profil et déconnexion.
- [x] Comptes locaux fictifs avec PBKDF2 salé ; accès DEMO explicites.
- [x] Firebase Auth implémenté ; réinitialisation réelle prévue en FIREBASE et refus explicite en DEMO hors ligne.
- [x] Aucun choix de rôle agent à l’inscription ; script d’attribution Admin séparé.

## Phase 6 — Données

- [x] SQLite persistant et Firebase séparés ; aucun basculement silencieux.
- [x] Deux administrations, quatre catégories et huit services fictifs.
- [x] Modèles sérialisables, catalogue et outils de peuplement.
- [x] Règles et index Firestore fournis ; 13 tests sur émulateur ont réussi.

## Phase 7 — Réservations

- [x] Recherche et filtres, calendrier, créneaux, récapitulatif, confirmation et historique.
- [x] Capacité, conflit personnel, dates passées et contrôle des permissions.
- [x] Annulation et déplacement atomique, limite de deux heures et rotation QR.
- [x] Transactions SQLite vérifiées ; transactions Firestore implémentées avec verrou personnel et index QR unique.

## Phases 8 et 9 — QR et agent

- [x] QR opaque sans donnée personnelle, scanner caméra mobile et saisie de référence.
- [x] Vérification sans consommation, présence validée une fois et refus du second usage.
- [x] Administration et fenêtre horaire contrôlées ; horloge pédagogique DEMO explicite.
- [x] Tableau agent, statistiques calculées, planning et filtres.
- [x] Gestion des services et des créneaux attribués.
- [x] Recette réelle web : citoyen → réservation → déconnexion → agent → vérification → validation → refus du second usage.

## Phase 10 — Notifications et paramètres

- [x] Notifications locales de confirmation, programmation 24 h et 1 h, annulation/reprogrammation et permissions Android.
- [x] Configuration Android pour redémarrage ; notifications distinctes de tout push distant.
- [x] Français/arabe RTL, thème sombre et préférences persistantes.
- [!] Livraison réelle des notifications et caméra physique non testées sans téléphone connecté.

## Phase 11 — Qualité

- [x] `flutter pub get` exécuté et réussi après correction des conflits de versions.
- [x] `dart format .` exécuté.
- [x] Dernier `flutter analyze` : aucune anomalie.
- [x] Dernier `flutter test --concurrency=1` : 24 tests réussis.
- [x] Tests : capacité concurrente, réservation, conflit, annulation, déplacement, permissions, QR, persistance, hachage, formulaires, navigation et RTL.
- [x] `flutter test integration_test/booking_flow_test.dart -d android` réellement lancé : aucun appareil compatible connecté.
- [x] Tests Firestore : 13 réussis sur le binaire officiel 1.22.0, dont concurrence de six demandes pour deux places.

## Phase 12 — Livrables

- [x] README avec captures réelles et guides universitaires.
- [x] Rapport PDF de 20 pages avec sources, déclaration IA et limites réelles.
- [x] Présentation de 10 diapositives avec notes pour 10 minutes ; validation structurelle et import effectués.
- [x] Scénario vidéo de 4 minutes et capture réelle de l’aperçu web montée en MP4 de 4 minutes, accélérée et explicitement légendée.
- [x] Compilation web release réussie pour contrôle complémentaire.
- [!] `flutter build apk --release` exécuté mais échoué : No space left on device pendant Gradle. Aucun APK fictif fourni.
- [ ] Recette Android sur appareil, recette Firebase connectée et publication GitHub sur autorisation.
- [ ] Contributions réelles du binôme et partage avec l’enseignant à réaliser ; aucun historique humain fabriqué.

## Problèmes rencontrés et corrections

Le SDK verrouille intl 0.20.2 : table_calendar 3.2.0 a été choisi. Les versions SQLite FFI récentes exigeaient des dépendances incompatibles avec le SDK. sqlite3 2.9.3 a résolu le chargement des tests. L’aperçu web utilise SQLite/WASM sans worker pour éviter un résultat de protocole incompatible, et doit rester dans un seul onglet.

Certaines relances de tests ont également échoué faute d’espace, avant une dernière relance complète réussie après retrait de caches générés dans le projet. Les journaux finaux sont dans docs/preuves. Le propriétaire a indiqué ne pas pouvoir libérer plus de disque ; aucun fichier extérieur au projet n’a été supprimé.

Le projet n’est pas déclaré entièrement validé : l’APK, les tests caméra/notifications matériels et la recette Firebase mobile connectée restent des critères finaux ouverts.

Le contrôle final des prérequis natifs a conduit à retenir flutter_local_notifications 22.3.3, compatible avec le SDK Android installé. Voir docs/DEPENDANCES.md.

Dernières preuves : 24 tests Flutter et 13 tests Firestore réussis, soit 37 tests automatiques.

## Nouvelle livraison — Windows / Younes Shoul

- Destinataire : Younes Shoul, Faculté des Sciences d’Oujda ; aucune attribution de commits humains inventée.
- Préparation Windows sans modification des fonctions applicatives, sans nouvelle compilation APK sur Mac et sans génération de rapport PDF.
- Guide Windows détaillé, trois scripts de préparation/lancement/compilation et helper commun ; syntaxe contrôlée, exécution Windows non réalisée.
- Gradle 9.1.0 conservé avec distribution bin et paramètres mémoire raisonnables ; JDK 21 et API Android 36 documentés.
- 24 tests Flutter et 13 tests Firestore confirmés à partir des journaux existants, sans les présenter comme des tests Windows.
- Présentation éditable de 15 diapositives pour Younes, notes chronométrées et guide de 30 questions-réponses.
- Livraison filtrée avec sources, lockfile, assets, tests, paramètres nécessaires et bundle de l’historique Git réel.
- Restent à effectuer sur le PC Windows : installation complète, nouvelle exécution des tests, APK et essais sur téléphone Android.
