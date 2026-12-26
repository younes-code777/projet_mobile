# Résultats réels — 3 décembre 2026

| Vérification | Résultat observé |
|---|---|
| Lecture du PDF | 8 pages lues intégralement, sujet 35 confirmé |
| flutter doctor -v | Exécuté ; Flutter stable 3.44.0, Dart 3.12.0 ; licences Android partielles, Xcode incomplet et CocoaPods absent |
| flutter pub get | Réussi après résolution des incompatibilités SDK |
| dart format . | Exécuté |
| flutter analyze | Aucune anomalie lors du dernier contrôle disponible |
| flutter test | 24 tests réussis lors de la dernière exécution complète, avec --concurrency=1 |
| flutter build web --release | Réussi ; cible complémentaire de contrôle |
| flutter build apk --release | Échec réel : java.io.IOException: No space left on device pendant le téléchargement Gradle |
| Installation Firebase Emulator Suite | Échecs initiaux ENOSPC, puis installation minimale et démarrage direct Java réussis |
| Tests Firestore | 13 tests réussis sur Firestore Emulator 1.22.0, dont concurrence 6 demandes / 2 places |
| Intégration native | Commande exécutée, refus : aucun appareil Android connecté |
| Caméra et notifications sur téléphone | Aucun appareil connecté ; non vérifiées physiquement |
| Firebase connecté | Aucun projet externe configuré ni déployé |

Les journaux originaux sont dans `docs/preuves/`. Les versions les plus récentes des résultats sont ajoutées après les dernières corrections. Une nouvelle tentative de tests a aussi échoué faute de place ; après retrait de caches générés dans le projet, la dernière exécution complète a réussi. Les premiers échecs ont conduit à corriger les contraintes intl/table_calendar et SQLite, puis les tests ont réellement été relancés.

Le propriétaire du poste a indiqué ne pas pouvoir libérer d’espace supplémentaire. Aucun fichier extérieur au projet n’a été supprimé. Seules des dépendances incomplètes et des caches générés dans ce projet ont été retirés pour préserver les sources et permettre les livrables légers.

## Recette réelle de l’aperçu web

Compilation release réussie. Le parcours a été exécuté dans Chrome à 430 × 932 : onboarding, connexion DEMO citoyen, catalogue, sélection d’Acte de naissance, calendrier du 4 décembre 2026 à 09:00, confirmation et QR. La session a ensuite basculé vers l’agent DEMO ; la référence a été collée, vérifiée, validée puis refusée au second passage. L’horloge pédagogique explicitement signalée a permis le contrôle à l’heure du créneau. Ce test utilise SQLite/WASM et ne remplace pas la caméra physique.

La vidéo fournie dure exactement 240 secondes et présente la capture web réelle accélérée. Le support contient 10 diapositives et des notes, le rapport 20 pages. Les rendus ont été inspectés ; cela n’atteste pas leur ouverture dans PowerPoint ni des essais Android.

## Règles Firestore : dernière exécution

Binaire officiel Firestore 1.22.0, SHA-256 vérifié à partir du manifeste firebase-tools. JDK 21, Firebase JS 13.4.0 et rules-unit-testing 6.0.0. Commande réelle : node --test test/rules.test.mjs depuis firebase/. Résultat : 13 réussis, 0 échec. Les lignes PERMISSION_DENIED du journal correspondent aux refus attendus par assertFails. La compilation a détecté une erreur de syntaxe autour de la division de lockId ; la syntaxe a été corrigée, puis toute la suite a été relancée.
