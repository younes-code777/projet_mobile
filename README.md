# Idara RDV — livraison de Younes Shoul

Projet universitaire, sujet 35 « Prise de rendez-vous administratif » — Université Mohammed Premier, Faculté des Sciences d’Oujda, module Développement Mobile Flutter/Dart, Pr. Aissa KERKOUR EL MIAD, 2026–2027.

Prototype indépendant : administrations, personnes, adresses et procédures de démonstration sont fictives. Le destinataire étudiant est **Younes Shoul**. Le code existant a été développé avec l’assistance Codex ; ses auteurs Git ne sont pas réattribués à l’étudiant.

## Commencer sur Windows

Lire [le guide Windows en français](INSTALLATION/INSTALLATION_WINDOWS.md). Installer Git, **Flutter 3.44.0 avec Dart 3.12.0**, Android Studio et **JDK 21**. Windows sert de poste de développement ; **Android est la cible**.

Depuis le dossier `INSTALLATION` de la livraison :

```powershell
.\INSTALL_WINDOWS.ps1
.\RUN_DEMO.ps1
.\BUILD_APK.ps1 -InstallOnDevice
```

Les scripts recherchent le projet relativement à leur emplacement. Git, Flutter et Android Studio doivent d’abord être installés selon le guide. L’installation du projet restaure le vrai historique Git fourni, installe les dépendances, puis exécute analyse et tests sur le PC. Le lancement sélectionne exclusivement un appareil Android. La compilation arrête la procédure en cas d’échec et copie l’APK produit vers `dist/Idara_RDV_DEMO.apk`.

**Les scripts ont été inspectés et leur syntaxe contrôlée sur macOS ; ils n’ont pas été exécutés sur Windows.** L’APK et les essais Android doivent être réalisés sur le PC de Younes. Aucune nouvelle compilation APK n’a été tentée sur le Mac pour cette migration.

## Mode DEMO

Depuis la racine du projet, après configuration des outils :

```powershell
flutter pub get --enforce-lockfile
flutter run --dart-define=APP_MODE=DEMO -d IDENTIFIANT_ANDROID
```

Utiliser les boutons **Démo citoyen** et **Démo agent** sans compte Firebase. L’agent est attribué à Maison citoyenne Al Amal ; choisir Acte de naissance pour tester les deux espaces.

La base SQLite est créée sur le téléphone et persiste après fermeture. Le mode DEMO n’initialise pas Firebase et ne demande aucun identifiant externe. Le mode FIREBASE possède un repository séparé ; une configuration manquante provoque une erreur explicite.

## Fonctions existantes conservées

Inscription citoyenne, connexion et profil ; deux administrations et huit services fictifs ; recherche et filtres ; calendrier et places disponibles ; récapitulatif, réservation, annulation et déplacement atomiques ; historique et QR opaque ; planning et statistiques agent ; gestion des services/créneaux attribués ; vérification et validation unique ; notifications locales, français/arabe RTL et thèmes clair/sombre.

Les créneaux durent 30 minutes. Une modification exige plus de deux heures avant le début. Le QR change lors d’un déplacement. L’horloge pédagogique DEMO permet le parcours de vérification sur un même appareil ; son activation est affichée et son fonctionnement ne remplace pas le test caméra.

## Captures réelles

Les images proviennent de l’application exécutée en aperçu **web**. Elles ne sont pas des maquettes Android fictives.

| Accueil | Calendrier | Agent |
|---|---|---|
| ![Accueil](docs/captures/02-accueil.png) | ![Calendrier](docs/captures/04-calendrier.png) | ![Agent](docs/captures/06-agent.png) |

## Architecture et données

`domain/` contient entités, AppRepository et BookingPolicy ; `data/` contient les repositories SQLite/Firebase, les conversions et plugins ; `presentation/` contient écrans et providers. `main.dart` assemble les dépendances. Riverpod gère l’état partagé et go_router les routes.

Dates UTC, affichage Africa/Casablanca. Les transactions contrôlent capacité et conflit personnel. Les règles Firestore protègent rôle, administration, rendez-vous privés et cohérence des écritures. Le QR contient une référence aléatoire sans donnée personnelle.

## Résultats vérifiés existants

- **24 tests Flutter réussis** : repository SQLite, persistance, permissions, QR, formulaires, navigation et RTL.
- **13 tests Firestore réussis** sur émulateur, dont six demandes concurrentes pour deux places.
- Analyse Flutter sans anomalie lors de la dernière exécution fournie.
- Parcours DEMO web réel : réservation citoyenne, vérification agent, présence validée puis QR réutilisé refusé.
- Première tentative APK échouée faute de disque ; aucune réussite Android ou Windows n’est inventée.

Voir [les résultats historiques](docs/RESULTATS_TESTS.md) et [l’audit de migration](docs/MIGRATION_WINDOWS.md). Les scripts relancent les contrôles sur Windows ; leurs résultats doivent être consignés après exécution.

## Firebase facultatif

Lire le chapitre 16 du guide Windows et [la configuration Firebase](docs/CONFIGURATION_FIREBASE.md). Le mode DEMO ne requiert ni projet cloud, ni clé, ni abonnement. Les paramètres FIREBASE se transmettent via un fichier JSON privé ignoré par Git. Aucun compte de service ne doit être embarqué dans l’application.

## Soutenance et historique

La livraison contient `Idara_RDV_Younes_Shoul.pptx` : **15 diapositives éditables avec notes**, ainsi que [le guide oral et ses 30 questions-réponses](PRESENTATION/GUIDE_SOUTENANCE_YOUNES.md). La vidéo fournie est une capture web réelle accélérée de quatre minutes, explicitement légendée.

`HISTORIQUE_GIT.bundle` conserve les commits d’origine. Le script d’installation peut les restaurer dans un dépôt local. Aucune publication GitHub ni contribution humaine artificielle n’a été créée. Le binôme doit réaliser et documenter ses propres contributions conformément au règlement.

Les sources iOS sont conservées pour une éventuelle reprise ultérieure ; iOS ne se compile pas sur Windows. Aucune fonctionnalité applicative n’a été changée pour cette livraison.
