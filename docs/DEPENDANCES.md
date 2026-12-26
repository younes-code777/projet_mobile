# Vérification des dépendances — 3 décembre 2026

Les pages pub.dev, les contraintes SDK et les résolutions réelles ont été consultées. Les versions du lockfile sont conservées pour reproduire les vérifications.

| Package | Version résolue | Source |
|---|---|---|
| firebase_core | 5.2.0 | [pub.dev](https://pub.dev/packages/firebase_core) |
| firebase_auth | 7.1.0 | [pub.dev](https://pub.dev/packages/firebase_auth) |
| cloud_firestore | 7.2.0 | [pub.dev](https://pub.dev/packages/cloud_firestore) |
| flutter_riverpod | 3.5.0 | [pub.dev](https://pub.dev/packages/flutter_riverpod) |
| go_router | 18.1.5 | [pub.dev](https://pub.dev/packages/go_router) |
| qr_flutter | 4.1.0 | [pub.dev](https://pub.dev/packages/qr_flutter) |
| mobile_scanner | 7.5.0 | [pub.dev](https://pub.dev/packages/mobile_scanner) |
| table_calendar | 3.2.0 | [pub.dev](https://pub.dev/packages/table_calendar) |
| flutter_local_notifications | 22.3.3 | [pub.dev](https://pub.dev/packages/flutter_local_notifications) |
| intl | 0.20.2 | [pub.dev](https://pub.dev/packages/intl) |
| sqflite | 2.4.6 | [pub.dev](https://pub.dev/packages/sqflite) |
| sqflite_common_ffi_web | 1.0.1+2 | [pub.dev](https://pub.dev/packages/sqflite_common_ffi_web) |
| sqflite_common_ffi | 2.3.6 | [pub.dev](https://pub.dev/packages/sqflite_common_ffi) |
| sqlite3 | 2.9.3 | [pub.dev](https://pub.dev/packages/sqlite3) |
| timezone | 0.11.2 | [pub.dev](https://pub.dev/packages/timezone) |
| cryptography | 2.9.0 | [pub.dev](https://pub.dev/packages/cryptography) |
| shared_preferences | 2.5.6 | [pub.dev](https://pub.dev/packages/shared_preferences) |
| path | 1.9.1 | [pub.dev](https://pub.dev/packages/path) |

## Décisions de compatibilité

Flutter 3.44.0 verrouille intl 0.20.2. table_calendar 3.3.0 demandait intl 0.20.3 : la version 3.2.0 est retenue. Les contraintes récentes des packages FFI dépassaient celles de meta du SDK ; sqflite_common_ffi 2.3.6, SQLite 2.9.3 et FFI web 1.0.1+2 ont été testés ensemble.

flutter_local_notifications 22.3.3, publiée le 25 octobre 2026, est retenue plutôt que 23.0.4 : la branche 22 annonce compileSdk 35 minimum et AGP 8.11.1 minimum, compatibles avec le SDK 36 et AGP 9.0.1 du projet. La branche 23 demande compileSdk 37 et AGP 9.1.1, ce qui imposerait des installations supplémentaires sur ce poste saturé. La configuration conserve le desugaring 2.1.4 et Java 17 dans le module Android.

qr_flutter 4.1.0 a une publication ancienne (mai 2023). Le package n’est pas indiqué comme discontinued dans l’API pub.dev, mais cela ne garantit pas une maintenance active. Il est conservé parce que le cahier des charges le demande explicitement et que le QR est effectivement rendu dans l’application compilée. Le rapport ne prétend pas qu’il a reçu une mise à jour récente.

Les autres packages principaux avaient des publications récentes lors de la vérification initiale. Le journal pub-get indique les versions plus récentes non compatibles avec les contraintes retenues ; aucun dependency_overrides ne force une incompatibilité. La compilation Android reste non vérifiée au-delà de son échec de téléchargement Gradle, et les tests natifs doivent confirmer ces choix.
