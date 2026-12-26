# Installation

Prérequis : Flutter stable 3.44.0 et Dart 3.12.0 ou versions compatibles avec `pubspec.lock`, Android Studio, JDK 21, SDK Android et licences acceptées par leur utilisateur. Prévoir plusieurs Go libres pour Gradle et les émulateurs. Ne pas partager de secrets.

```sh
flutter doctor -v
flutter pub get
flutter run --dart-define=APP_MODE=DEMO
```

Le mode DEMO est celui par défaut. Utiliser les boutons Démo citoyen et Démo agent, sans identifiant externe. Créer un compte avec un domaine example.test pour tester l’inscription locale. Les réservations restent dans SQLite après redémarrage. Désinstaller l’application efface ses données locales.

```sh
dart format .
flutter analyze
flutter test
flutter test integration_test/booking_flow_test.dart -d IDENTIFIANT_ANDROID
flutter build apk --release
```

L’APK se trouve normalement dans `build/app/outputs/flutter-apk/app-release.apk`. Le prototype utilise la signature debug pour faciliter l’installation universitaire. Une publication Play Store exigerait une clé de signature privée externe et une configuration dédiée.

Pour l’aperçu web, qui complète Android sans remplacer sa recette :

```sh
dart run sqflite_common_ffi_web:setup
flutter run -d chrome --web-port 8265
```

Le stockage web est SQLite/WASM dans IndexedDB. L’aperçu utilise la variante sans worker pour la compatibilité avec le SDK installé ; il doit rester ouvert dans un seul onglet à la fois. Garder le même port pour retrouver les données. Le scan caméra exige une origine localhost ou HTTPS et l’autorisation du navigateur. Les notifications locales natives ne sont pas actives sur le web.

iOS : les sources sont présentes mais nécessitent un Xcode complet, les outils de ligne de commande sélectionnés, CocoaPods ou les dépendances Swift adéquates et la configuration de signature Apple. Aucun binaire iOS n’a été vérifié ici.

Après une erreur ENOSPC, libérer de l’espace puis relancer la commande. Ne pas supprimer des fichiers personnels pour contourner cette erreur. Les journaux réels sont joints dans `docs/preuves/`.
