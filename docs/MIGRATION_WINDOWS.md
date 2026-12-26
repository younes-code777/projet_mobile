# Audit de migration Windows — livraison de Younes Shoul

Cette préparation ne change ni les repositories métier ni les écrans. Elle ne relance aucune compilation APK sur le Mac, ne libère aucun espace disque et ne génère aucun rapport PDF.

## Versions retenues

| Élément | Configuration | Vérification effectuée |
|---|---|---|
| Flutter / Dart | 3.44.0 stable / 3.12.0 | Versions des résultats existants et contraintes du lockfile |
| Hôte / cible | Windows x64 / Android | Scripts limités à Windows et sélection d’appareil Android |
| AGP / Gradle | 9.0.1 / 9.1.0 | Matrice officielle Android et fichiers du projet |
| Java | JDK 21 ; cible bytecode 17 | Cohérence de la configuration ; JDK testé historiquement |
| SDK Android | compile/target 36 ; min 24 | Valeurs de Flutter 3.44.0 et manifeste de module |
| Build-Tools / NDK | 36.0.0 / 28.2.13676358 | Versions requises documentées et contrôlées par les scripts |
| SQLite Android | sqflite 2.4.6 | Support Android du package ; base dans le répertoire applicatif |
| SQLite tests Windows | FFI 2.3.6 / sqlite3 2.9.3 | Documentation et DLL de développement incluse dans le package |
| Firebase | Auth et Firestore séparés de DEMO | Contrôle du démarrage et des paramètres de compilation |

La distribution Gradle `all` a été remplacée par `bin`, à version identique, pour éviter un téléchargement de documentation inutile. La heap Gradle est limitée à 4 Go et la metaspace à 1 Go. Les chemins SDK/JDK sont détectés sur le PC et ne sont pas fournis depuis le poste d’origine. La compilation Android reste à effectuer pour vérifier l’intégration native effective.

## Contrôles de portabilité

Le code Dart ne contient pas de chemin absolu du Mac. Les outils documentaires ont été adaptés : les chemins des runtimes optionnels se transmettent par variables d’environnement ; les fontes du générateur de rapport ne sont plus liées à une installation macOS. Ce générateur de rapport n’a pas été exécuté pour la migration.

Les scripts PowerShell utilisent PSScriptRoot, Join-Path et les variables Windows. Ils vérifient Git, Flutter, JDK, SDK, appareil Android et codes de sortie. Ils n’acceptent pas les licences automatiquement et n’annoncent aucun APK si la compilation échoue.

La syntaxe des quatre scripts PowerShell, helper compris, a été reconnue sans erreur par Tree-sitter PowerShell sur macOS. Cela n’est ni un test du moteur Microsoft PowerShell, ni une exécution Windows. Aucun résultat Windows n’est revendiqué.

L’archive conserve pubspec.lock, les sources, assets, tests et configurations de plateforme. Elle exclut build, .dart_tool, caches, configurations d’éditeur locales, fichiers local.properties, secrets, bases SQLite personnelles et SDK installés. Aucun fichier réel .env ni compte de service n’est fourni.

L’historique authentique est fourni par un bundle Git autonome, vérifiable par Git et restaurable sur Windows. Le bundle conserve les anciennes révisions sans réécrire les auteurs, dates ou contenus. Des mentions du poste initial peuvent subsister dans ces révisions historiques ; elles ne servent pas de dépendances aux sources actuelles. Les journaux copiés dans la livraison masquent les chemins du poste, sans modifier les résultats.

## Preuves et limites

Les journaux d’origine existants montrent 24 tests Flutter et 13 tests Firestore réussis. La concurrence de six demandes pour deux places est incluse dans les tests Firestore. Ces suites n’ont pas été relancées sous Windows pendant la préparation.

La nouvelle présentation contient 15 diapositives, les captures réelles existantes, les schémas éditables et des notes chronométrées. Le nom Younes Shoul identifie l’étudiant destinataire ; les commits restent ceux de leurs auteurs réels et l’aide Codex est déclarée.

L’APK, la caméra, les notifications et la recette Firebase mobile devront être vérifiés par Younes sur Windows et Android. Aucun rapport PDF supplémentaire ni publication GitHub n’a été produit.
