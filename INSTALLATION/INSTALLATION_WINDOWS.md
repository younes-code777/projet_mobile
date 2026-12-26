# Installer Idara RDV sur le PC Windows de Younes Shoul

Younes Shoul — Université Mohammed Premier, Faculté des Sciences d’Oujda. Module Développement Mobile Flutter/Dart, Pr. Aissa KERKOUR EL MIAD, 2026–2027, sujet 35.

Le PC Windows sert à **développer pour Android**. Cette livraison ne crée pas une application Windows de bureau. Le mode DEMO est autonome et stocke les données fictives dans SQLite sur le téléphone. Il ne demande aucun compte Firebase et n’envoie pas de données à Firebase.

Les scripts ont fait l’objet d’une inspection statique sur macOS. **Ils n’ont pas été exécutés sur Windows.** La compilation APK et les essais matériels seront effectués par Younes sur son PC et son Android.

## Avant de commencer

Prévoir un Windows 64 bits pris en charge par Flutter, une connexion Internet pour les installations, idéalement 16 Go de RAM et plusieurs dizaines de Go libres pour Android Studio, les SDK, le NDK et Gradle. Ces outils sont gratuits. Aucun service cloud payant n’est nécessaire.

Extraire **toute** l’archive dans un dossier simple, par exemple `C:\Dev\IDARA_RDV_YOUNES_SHOUL`. Ce chemin est un exemple, pas une valeur codée dans le projet. Éviter OneDrive, le Bureau synchronisé et les chemins très longs. Les scripts se repèrent par rapport à leur emplacement ; ne pas les déplacer seuls. Aucun droit administrateur n’est nécessaire pour le projet, mais les installateurs peuvent en demander.

## 1. Installer Git

Télécharger [Git for Windows sur le site officiel](https://git-scm.com/install/windows). Choisir l’installation qui permet l’usage de Git depuis le terminal. Terminer l’assistant, puis **fermer et rouvrir PowerShell**.

Vérifier :

```powershell
git --version
```

Ne renseigner le nom de Younes dans Git que pour ses **futures contributions réelles**. Les commits existants restent attribués à Codex (assistance IA), avec leurs auteurs et dates d’origine.

## 2. Installer Flutter 3.44.0 stable

Ouvrir les [archives officielles Flutter](https://docs.flutter.dev/install/archive), sélectionner **Windows**, canal **stable**, puis télécharger **3.44.0**. Extraire le dossier `flutter`, par exemple dans `C:\Dev\flutter`. Ne pas l’installer dans Program Files. Ne pas télécharger un SDK macOS.

Cette version inclut **Dart 3.12.0**. Ne pas installer un autre Dart séparément et ne pas exécuter `flutter upgrade` avant la soutenance : les versions du projet et le verrouillage `intl 0.20.2` ont été vérifiés avec ce SDK précis. Une mise à niveau ultérieure doit être revalidée volontairement.

## 3. Ajouter Flutter au PATH Windows

1. Rechercher « Modifier les variables d’environnement de votre compte » dans le menu Démarrer.
2. Sélectionner la variable utilisateur `Path`, cliquer Modifier, puis Nouveau.
3. Ajouter le sous-dossier `bin` du SDK choisi, par exemple `C:\Dev\flutter\bin`.
4. Valider les fenêtres et **rouvrir PowerShell** ainsi qu’Android Studio.

```powershell
where.exe flutter
flutter --version
```

La première commande doit pointer vers le Flutter que vous venez d’extraire. S’il existe plusieurs installations, corriger l’ordre du PATH. Une extension Flutter dans l’éditeur ne remplace pas le SDK.

## 4. Installer Android Studio

Télécharger [Android Studio](https://developer.android.com/studio) pour Windows. Lancer l’assistant et installer le SDK Android proposé. Installer les plugins Flutter et Dart dans Android Studio si vous souhaitez l’utiliser comme éditeur.

## 5. Préparer le SDK Android et le JDK

Dans Android Studio, ouvrir **More Actions > SDK Manager**, ou **Settings > Languages & Frameworks > Android SDK**. Les noms des menus peuvent varier selon la version.

Installer :

- SDK Platform **Android 16 / API 36** ;
- Android SDK Platform-Tools ;
- Android SDK Command-line Tools **latest** ;
- Android SDK Build-Tools **36.0.0** ;
- NDK (Side by side) **28.2.13676358**.

Activer « Show Package Details » pour choisir une version précise. L’émulateur Android est facultatif si un téléphone USB est utilisé. Noter l’emplacement SDK affiché dans cette fenêtre ; il est souvent sous `%LOCALAPPDATA%\Android\Sdk`.

Utiliser **JDK 21**, de préférence le `jbr` fourni avec Android Studio si `java -version` y annonce bien 21. Si le JBR installé est plus récent, installer gratuitement un [Temurin JDK 21](https://adoptium.net/temurin/releases/?version=21), puis fournir son dossier avec `-JavaHome` au script. Il faut sélectionner le dossier qui contient `bin\java.exe`.

Configuration du projet, conservée sans changer le métier : Flutter 3.44.0, Dart 3.12.0, AGP **9.0.1**, Gradle **9.1.0**, compilation/cible Android **36**, Android minimum **24**, NDK **28.2.13676358**. Le bytecode Java/Kotlin cible Java 17 et s’exécute dans un JDK 21 pour la compilation. La distribution Gradle `bin` suffit ; il n’est pas nécessaire d’installer Gradle séparément. Les limites mémoire Gradle ont été réduites à 4 Go de heap et 1 Go de metaspace pour éviter la configuration excessive du poste d’origine.

Ces contraintes sont cohérentes avec la [matrice officielle AGP 9.0.1](https://developer.android.com/build/releases/agp-9-0-0-release-notes). Le résultat effectif de la compilation doit encore être vérifié sur Windows.

## 6. Accepter les licences Android

Le script d’installation lance la demande interactive : **lire les licences et répondre vous-même**. Il n’accepte rien automatiquement.

Commande manuelle équivalente :

```powershell
flutter doctor --android-licenses
```

Si sdkmanager est introuvable, revenir à SDK Manager et installer Command-line Tools (latest). Si Java est incompatible, préciser un JDK 21.

## 7. Vérifier l’environnement

```powershell
flutter doctor -v
```

Corriger les problèmes **Flutter** et **Android toolchain**. Un avertissement Visual Studio concerne l’application Windows de bureau et n’impose pas son installation pour ce projet Android. Xcode et CocoaPods ne sont pas nécessaires sur Windows.

## 8. Ouvrir la livraison et le projet

Dans l’Explorateur, ouvrir le dossier `INSTALLATION` de la livraison. Dans sa barre d’adresse, saisir `powershell`, puis Entrée. Le terminal démarre dans ce dossier.

Si les scripts téléchargés sont bloqués, après avoir contrôlé leur contenu :

```powershell
Get-ChildItem . -Filter *.ps1 | Unblock-File
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
```

Le changement de politique ne concerne que ce terminal. Ne pas changer la stratégie globale de la machine. Une politique d’établissement peut interdire ce changement : demander alors de l’aide au responsable informatique.

Ouvrir le dossier **PROJET** comme projet Flutter dans Android Studio ou Visual Studio Code, et non le dossier parent de livraison.

## 9. Préparer les dépendances et les tests

Depuis `INSTALLATION` :

```powershell
.\INSTALL_WINDOWS.ps1
```

Le script contrôle Git, Flutter 3.44.0, Dart, JDK et SDK ; configure Flutter ; demande les licences ; installe les composants Android ; restaure l’historique Git fourni si nécessaire ; exécute `flutter doctor -v`, `flutter pub get --enforce-lockfile`, `flutter analyze` et `flutter test --concurrency=1`.

Il ne télécharge pas les installateurs Git, Flutter ou Android Studio à votre place. Les étapes précédentes servent à leur installation. Il ne publie rien et ne compile pas d’APK.

Si les dossiers sont personnalisés :

```powershell
.\INSTALL_WINDOWS.ps1 -AndroidSdkPath 'D:\Android\Sdk' -JavaHome 'D:\Outils\jdk-21'
```

Si vous fournissez ces paramètres, réutiliser les mêmes dans les scripts de lancement et de compilation. `-SkipAndroidLicenses` évite une demande déjà accomplie ; `-SkipTests` saute les tests, sans les déclarer réussis. Le mode normal les exécute.

Le `pubspec.lock` fourni doit rester inchangé. En cas de conflit, vérifier d’abord la version Flutter. Ne pas lancer `flutter pub upgrade` pour faire disparaître l’erreur.

## 10. Comprendre le lancement DEMO

L’application propose **Démo citoyen** et **Démo agent** à l’écran de connexion, sans mot de passe Firebase. L’agent DEMO appartient à **Maison citoyenne Al Amal**. Choisir **Acte de naissance** pour tester son parcours.

Les rendez-vous restent dans SQLite après fermeture et redémarrage de l’application. La désinstallation efface ses données locales. Il n’existe aucun fichier SQLite du Mac à transférer : la base est créée sur l’Android.

## 11. Brancher un téléphone Android

Utiliser un câble USB permettant le **transfert de données**, pas seulement la charge. Installer le pilote USB du constructeur si nécessaire ; Android Studio fournit des instructions dans SDK Manager. Choisir éventuellement « Transfert de fichiers » sur le téléphone.

## 12. Activer le débogage USB

Sur le téléphone : Paramètres > À propos du téléphone > appuyer plusieurs fois sur Numéro de build jusqu’à l’activation des options développeur. Le menu exact dépend de la marque. Dans Options pour les développeurs, activer **Débogage USB**.

Rebrancher le téléphone déverrouillé et accepter l’autorisation RSA affichée. Cette autorisation est donnée par le propriétaire du téléphone.

```powershell
flutter devices
adb devices
```

Le téléphone doit apparaître comme appareil Android autorisé. `unauthorized` signifie que la confirmation sur le téléphone manque. `offline` invite à rebrancher le câble ou à relancer ADB.

## 13. Exécuter sur le téléphone

Depuis `INSTALLATION` :

```powershell
.\RUN_DEMO.ps1
```

Avec plusieurs appareils :

```powershell
.\RUN_DEMO.ps1 -DeviceId 'IDENTIFIANT_AFFICHE_PAR_FLUTTER'
```

Le script lance exactement le paramètre du projet : `APP_MODE=DEMO`. Le premier démarrage télécharge les bibliothèques Android. Attendre sa fin. `q` quitte la session Flutter, `r` recharge le code en développement. Les données restent dans l’app installée.

Commandes manuelles, depuis `PROJET` :

```powershell
flutter pub get --enforce-lockfile
flutter run --dart-define=APP_MODE=DEMO -d IDENTIFIANT_ANDROID
flutter test integration_test/booking_flow_test.dart -d IDENTIFIANT_ANDROID
```

Lancer le test d’intégration séparément : il exerce le plugin SQLite natif et le parcours de référence QR, **pas la lecture optique par caméra**. Tester la vraie caméra avec un QR affiché sur un autre écran, puis les permissions et rappels locaux sur téléphone.

Pour une démonstration sur un seul appareil : réserver, copier la référence QR, avancer explicitement l’horloge pédagogique DEMO, se déconnecter puis entrer comme agent, coller la référence, vérifier et valider. Un second usage doit être refusé. Rétablir ensuite l’heure réelle dans Paramètres. Les deux modes ne sont pas mélangés.

## 14. Compiler l’APK sur ce PC

```powershell
.\BUILD_APK.ps1
```

Ce script exécute dépendances, analyse et tests avant `flutter build apk --release --dart-define=APP_MODE=DEMO`. Une erreur arrête la suite ; aucun succès n’est annoncé si la commande échoue ou si le fichier manque.

Après succès réel :

- résultat Flutter : `PROJET\build\app\outputs\flutter-apk\app-release.apk` ;
- copie pratique : `PROJET\dist\Idara_RDV_DEMO.apk`.

Le résultat n’est pas fourni comme un APK déjà validé : **aucun nouvel APK n’a été compilé sur le Mac**. La signature est celle de développement pour la soutenance, pas une signature de publication Play Store.

## 15. Installer l’APK sur le téléphone

Option automatisée, qui recompile puis installe :

```powershell
.\BUILD_APK.ps1 -InstallOnDevice
```

Ou après une compilation déjà réussie, depuis `PROJET` :

```powershell
adb -s IDENTIFIANT_ANDROID install -r .\dist\Idara_RDV_DEMO.apk
```

Ouvrir Idara RDV sur le téléphone. En cas d’incompatibilité de signature avec une installation antérieure, ne pas désinstaller sans avoir compris que cela efface les données locales ; les données DEMO doivent rester fictives.

## 16. Configurer Firebase plus tard — facultatif

Terminer d’abord la recette DEMO. Voir `PROJET\docs\CONFIGURATION_FIREBASE.md`. Aucun identifiant cloud n’est inclus. Le mode connecté utilise Firebase Authentication et Firestore ; les 13 tests de règles existants ont réussi sur l’émulateur, sans prouver encore la recette Android connectée.

Créer un fichier local privé `.env.firebase.json` à la racine de PROJET, avec les champs suivants et les **valeurs de votre projet de démonstration** :

```json
{
  "APP_MODE": "FIREBASE",
  "FIREBASE_API_KEY": "",
  "FIREBASE_APP_ID": "",
  "FIREBASE_PROJECT_ID": "",
  "FIREBASE_MESSAGING_SENDER_ID": ""
}
```

Le modèle volontairement vide ne permet pas de se connecter. Une clé privée de compte de service ne doit jamais entrer dans l’app ou Git. Le fichier privé est ignoré par Git. Le projet ne lit pas automatiquement un fichier dotenv : les paramètres sont passés à la compilation.

```powershell
flutter run -d IDENTIFIANT_ANDROID --dart-define-from-file=.env.firebase.json
flutter build apk --release --dart-define-from-file=.env.firebase.json
```

Pour les émulateurs sur ce même PC : ajouter `USE_FIREBASE_EMULATORS: "true"` et `FIREBASE_EMULATOR_HOST: "10.0.2.2"` pour l’émulateur Android. Sur un téléphone USB, utiliser l’adresse réseau du PC, ou configurer `adb reverse tcp:8080 tcp:8080` et `adb reverse tcp:9099 tcp:9099`, puis l’hôte `127.0.0.1`. L’option `USE_FIREBASE_EMULATORS` est un booléen de compilation lu par Dart ; transmettre la chaîne `true` dans le fichier de paramètres est adapté à cet usage.

Activer les services, déployer les règles ou publier sur GitHub reste une action distincte à réaliser avec les autorisations nécessaires. Ne pas activer de facturation ni de service payant pour débloquer DEMO.

## Historique et preuves

`PROJET\HISTORIQUE_GIT.bundle` conserve les commits authentiques. INSTALL_WINDOWS le restaure localement dans `.git` si `.git` n’existe pas. Cette restauration écrit les métadonnées Git, pas les fichiers applicatifs. Elle ne publie rien et ne crée aucun auteur humain.

Les anciennes révisions peuvent mentionner le poste de développement initial. Ces références historiques ne servent pas à exécuter la livraison actuelle. Les copies de journaux distribuées ont leurs chemins de poste masqués, avec une mention de cette anonymisation ; les résultats ne sont pas changés.

Noter dans `PROJET\PROGRESS.md` les résultats que vous obtenez sur Windows et Android, y compris les erreurs. Les 24 tests Flutter et 13 tests Firestore déjà réussis sont des résultats historiques vérifiés, pas des tests Windows inventés.

### Vérifier les règles Firestore sur Windows, si souhaité

Installer Node.js **24**, compatible avec la procédure des outils Firebase, ainsi que JDK 21. Ce complément est facultatif pour DEMO. Depuis PROJET :

```powershell
npm install --prefix .\firebase
& .\firebase\node_modules\.bin\firebase.cmd emulators:exec --only firestore --project demo-idara-rdv "npm --prefix firebase run test:rules"
```

Le préfixe `demo-` vise un projet local de test. Cette commande ne doit pas être remplacée par un déploiement vers un compte réel. Les résultats affichés seront ceux de la nouvelle exécution sur Windows. Le premier téléchargement de l’émulateur nécessite Internet et du disque.

Pour les tests SQLite FFI exécutés sur un PC Windows x64, la version retenue de sqflite_common_ffi inclut une DLL de développement. Il n’est pas nécessaire de copier une DLL venant du Mac. L’application Android utilise le plugin sqflite natif. Un autre processeur Windows nécessite de vérifier l’architecture du SDK Flutter et des bibliothèques avant de suivre cette procédure x64.
