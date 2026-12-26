# Guide de soutenance — Younes Shoul

Université Mohammed Premier — Faculté des Sciences d’Oujda. Développement Mobile Flutter/Dart, Pr. Aissa KERKOUR EL MIAD, 2026–2027, sujet 35.

## Comprendre le projet en une minute

Idara RDV organise des rendez-vous auprès d’administrations fictives d’Oujda. Le citoyen choisit un service et un créneau ; il reçoit une confirmation QR. L’agent consulte son administration et valide la présence une seule fois. Le mode DEMO utilise SQLite sans Firebase ; le mode FIREBASE dispose de son propre repository. Le prototype ne fournit aucune procédure officielle.

La capture vidéo et les captures d’écran proviennent de l’aperçu web réel. Elles ne prouvent pas le scan caméra Android. Les journaux existants confirment 24 tests Flutter et 13 tests Firestore réussis. Aucun APK ni test Windows réussi n’est inventé dans cette livraison.

## Préparation avant le jour de soutenance

Suivre INSTALLATION_WINDOWS.md, lancer l’application sur téléphone et noter les vrais résultats dans PROGRESS.md. Lire main.dart, BookingPolicy, les deux repositories et les tests. Expliquer une réservation en suivant ses appels dans le code. Répéter sans lire les diapositives. Préparer un deuxième écran pour présenter le QR à la caméra et une solution de secours DEMO avec saisie de référence.

Les points de l’oral ci-dessous couvrent exactement 10 minutes. Ils sont une trame à reformuler. Les résultats Android annoncés doivent être ceux obtenus réellement sur le matériel de Younes.

## Présentation orale de dix minutes

### Diapositive 1 — Page de garde (00:00–00:30)

Bonjour, je m’appelle Younes Shoul. Je présente Idara RDV, une application de prise de rendez-vous administratif correspondant au sujet 35. Le projet s’inscrit dans le module Flutter/Dart de la Faculté des Sciences d’Oujda. Il s’agit d’un prototype universitaire indépendant, utilisant uniquement des données fictives. Le développement a bénéficié d’une assistance Codex, que je déclare explicitement.

### Diapositive 2 — Contexte et problématique (00:30–01:05)

Obtenir un créneau peut nécessiter un premier déplacement avant la démarche administrative elle-même. Idara RDV permet de choisir une plage disponible à distance, puis d’en conserver la confirmation. Le projet porte sur l’organisation du rendez-vous. Les descriptions, horaires et pièces du catalogue sont pédagogiques et ne constituent pas des procédures officielles.

### Diapositive 3 — Objectifs (01:05–01:35)

Les objectifs sont de simplifier le choix d’un service et d’un horaire, d’éviter les conflits de réservation et de faciliter l’accueil par un agent. L’application doit aussi rester présentable sans compte cloud. C’est pourquoi elle sépare un mode DEMO local et un mode FIREBASE connecté.

### Diapositive 4 — Solution proposée (01:35–02:10)

Le citoyen consulte le catalogue, sélectionne un service, lit les informations puis choisit un créneau. Après un récapitulatif, la réservation est enregistrée et un QR opaque est produit. L’agent dispose de son espace pour suivre son administration et vérifier la présence. Les captures présentées proviennent de l’application réellement exécutée en aperçu web.

### Diapositive 5 — Acteurs et fonctionnalités (02:10–02:50)

Le citoyen peut réserver, consulter son historique et modifier son rendez-vous avant la limite autorisée. L’agent gère les services et créneaux qui lui sont attribués, consulte son planning et valide les QR. Un citoyen ne choisit jamais le rôle agent pendant l’inscription. La gestion du rôle connecté relève d’un administrateur externe de confiance.

### Diapositive 6 — Cas d’utilisation UML (02:50–03:30)

Les deux acteurs se trouvent autour de la frontière du système. Les ovales décrivent leurs objectifs. La réservation inclut le contrôle de disponibilité et de conflit. La vérification QR contrôle l’administration, l’horaire et le statut. Lire le QR et valider la présence sont deux actions distinctes : la première ne consomme pas la réservation.

### Diapositive 7 — Technologies (03:30–04:05)

Flutter construit l’interface et Dart contient le code typé. Riverpod fournit l’état et les dépendances ; go_router gère la navigation. SQLite assure la persistance locale. Firebase Auth et Firestore sont prévus pour le mode connecté. Des plugins dédiés génèrent le QR, utilisent la caméra et programment les rappels locaux.

### Diapositive 8 — Architecture (04:05–04:50)

Le dossier domain définit les entités, le contrat AppRepository et les règles BookingPolicy. Le dossier data réalise ce contrat avec LocalRepository ou FirebaseRepository. Le dossier presentation contient les écrans et les providers. main.dart choisit une seule source et l’injecte au démarrage. Cette séparation rend la logique plus facile à comprendre et à tester.

### Diapositive 9 — Base de données (04:50–05:35)

Les principales collections sont users, administrations, categories, services, time_slots, appointments et notifications. Les identifiants relient les documents. Des verrous par citoyen et horaire ainsi qu’un index QR complètent le modèle Firestore. Les dates sont stockées en UTC et affichées avec Africa/Casablanca, ce qui évite un décalage horaire fixe erroné.

### Diapositive 10 — Réservation citoyenne (05:35–06:30)

Voici le parcours réel : choisir Acte de naissance auprès de Maison citoyenne Al Amal, sélectionner une date puis une heure et lire le récapitulatif. La disponibilité est contrôlée de nouveau pendant la transaction, car une autre personne peut prendre la dernière place entre-temps. Si la réservation réussit, elle apparaît dans l’historique et conserve ses données après fermeture de l’application.

### Diapositive 11 — Confirmation et QR (06:30–07:15)

Le QR ne contient ni nom, ni CIN, ni téléphone. Il contient une référence aléatoire opaque de 32 caractères. Lors d’un déplacement, cette référence change pour invalider l’ancien QR. L’agent recherche la réservation dans son administration, vérifie qu’elle est confirmée et dans sa plage horaire, puis peut valider la présence une seule fois.

### Diapositive 12 — Espace agent (07:15–08:00)

Le tableau de bord compte les réservations de l’administration, sans valeurs décoratives. L’agent peut modifier ses services, créer ou fermer des créneaux et filtrer son historique. Le scan ouvre une vérification ; le bouton de validation enregistre le statut Effectué. Dans la démonstration web fournie, la référence a été collée : la caméra Android reste à vérifier sur téléphone.

### Diapositive 13 — Sécurité et cohérence (08:00–08:45)

La réservation relit le créneau et le verrou personnel dans une transaction. Elle met à jour ensemble le rendez-vous, le compteur et les références associées. L’annulation libère la place ; le déplacement libère l’ancienne et réserve la nouvelle atomiquement. Les règles Firestore empêchent l’élévation de rôle et l’accès aux rendez-vous des autres citoyens.

### Diapositive 14 — Tests et résultats (08:45–09:30)

Les journaux existants montrent 24 tests Flutter et 13 tests Firestore réussis. Les tests couvrent notamment la persistance, les permissions, les conflits et la validation unique. Le test concurrent Firestore soumet six demandes pour deux places et obtient exactement deux succès. La compilation APK a échoué sur le poste initial faute d’espace. Elle doit maintenant être exécutée sur le PC Windows avec les tests Android.

### Diapositive 15 — Limites et conclusion (09:30–10:00)

Les prochaines validations sont l’APK, la caméra et les notifications sur téléphone, ainsi que la recette Firebase mobile connectée. Les perspectives comprennent des durées variables et des audits plus poussés. Codex a servi d’assistance au développement ; les contributions humaines doivent rester authentiques. Mon travail de préparation consiste à relire le code, l’exécuter sur mon matériel et pouvoir expliquer les choix présentés.

## Les principales classes

| Classe | Fichier | Responsabilité |
|---|---|---|
| IdaraApp | lib/app.dart | Assemble thème, locale et routeur de l’application. |
| AppConfig | lib/core/config/app_config.dart | Lit APP_MODE et les paramètres Firebase passés à la compilation. |
| UserProfile / UserRole | lib/domain/entities/entities.dart | Représentent l’utilisateur, son rôle et son administration éventuelle. |
| AdministrativeService / TimeSlot | lib/domain/entities/entities.dart | Décrivent les services et les places d’une plage de 30 minutes. |
| Appointment / AppointmentStatus | lib/domain/entities/entities.dart | Portent la réservation et calculent son statut effectif après expiration. |
| AppRepository | lib/domain/repositories/app_repository.dart | Contrat commun des opérations de compte, catalogue, réservation et QR. |
| BookingPolicy | lib/domain/usecases/booking_policy.dart | Vérifie rôle, propriété, disponibilité, limite de modification et fenêtre de validation. |
| LocalRepository | lib/data/repositories/local_repository.dart | Implémente le contrat avec SQLite et des transactions locales. |
| FirebaseRepository | lib/data/repositories/firebase_repository.dart | Implémente le contrat avec Auth et des transactions Firestore. |
| Codec | lib/data/models/codec.dart | Transforme les entités en données sérialisées et inversement. |
| ReminderService | lib/data/services/reminder_service.dart | Demande les permissions et programme/annule les notifications locales. |
| Session / Settings | lib/presentation/providers/providers.dart | Gèrent session, langue, thème et préférences ; les providers exposent les données. |
| BookingScreen | lib/presentation/screens/citizen/booking_screen.dart | Affiche calendrier et récapitulatif, puis appelle le repository. |
| ScannerScreen | lib/presentation/screens/agent/agent_screens.dart | Lit une référence, affiche la vérification puis demande la validation. |

## Les technologies en mots simples

**Flutter et Dart.** Un widget décrit une partie de l’interface. Dart fournit classes, types et programmation asynchrone. `Future` représente un résultat attendu ; `async`/`await` permettent d’attendre une lecture ou une écriture sans bloquer l’interface.

**Riverpod.** Un provider fournit une dépendance ou une donnée. Les écrans observent ces providers ; après réservation, ils sont invalidés pour recharger catalogue et rendez-vous. Les états chargement, erreur et données sont affichés séparément.

**Firebase et Firestore.** Authentication fournit l’identité connectée. Firestore conserve des documents dans des collections. Les règles contrôlent les droits côté serveur. Une transaction s’appuie sur l’état relu ; `getAfter` vérifie les documents associés tels qu’ils seront après l’écriture.

**SQLite.** La base locale contient une table de documents avec collection, identifiant et contenu JSON. Une transaction regroupe les contrôles et les écritures. Le même contrat de repository permet de garder les écrans indépendants de ce choix de stockage.

**Les couches.** Domain définit ce que signifie une réservation valide ; Data sait lire et écrire ; Presentation dialogue avec l’utilisateur. Main assemble les composants. Une classe d’interface ne devrait pas contenir de requête Firestore.

**Le QR.** qr_flutter dessine la référence opaque. mobile_scanner lit les pixels avec la caméra. Le repository recherche ensuite le rendez-vous et vérifie le rôle, l’administration, la date et le statut. La présence n’est enregistrée que lors de la validation explicite.

## Démonstration à répéter

1. Entrer comme citoyen DEMO et choisir Acte de naissance auprès de Maison citoyenne Al Amal.
2. Réserver un créneau futur ; expliquer le contrôle de capacité au moment du commit.
3. Déplacer ou annuler une réservation du lendemain pour montrer la règle des deux heures.
4. Pour le contrôle sur un seul appareil, copier la référence et annoncer l’activation de l’horloge pédagogique DEMO.
5. Se déconnecter, entrer comme agent, coller la référence, vérifier puis valider.
6. Refaire la vérification pour obtenir le refus d’un QR déjà utilisé.
7. Montrer le tableau calculé et rétablir l’heure réelle dans les paramètres.
8. Sur un vrai Android, compléter avec la caméra, l’autorisation/refus et les rappels locaux. Noter ce qui a réellement été testé.

## Trente questions possibles du professeur

### 1. Pourquoi Flutter ?

Il permet de construire l’interface Android en Dart avec un système de widgets et des composants Material cohérents. Le projet conserve aussi des sources iOS et web, sans considérer ces cibles comme des preuves de fonctionnement Android.

### 2. Quelle différence entre Flutter et Dart ?

Dart est le langage qui exprime classes et logique. Flutter est le framework qui fournit widgets, moteur de rendu et intégration aux plateformes.

### 3. StatelessWidget et StatefulWidget ?

Un StatelessWidget dépend des données reçues. Un StatefulWidget conserve un petit état local, par exemple le créneau sélectionné ou le contenu d’un formulaire.

### 4. Pourquoi Riverpod ?

Il injecte le repository et expose session et données asynchrones aux écrans. Il simplifie le remplacement du stockage et les tests sans faire passer les dépendances dans tous les constructeurs.

### 5. Pourquoi garder certains setState ?

Le choix temporaire d’un filtre ou l’état d’un formulaire appartient à l’écran. L’état partagé et les données métier restent dans les providers ; toute frappe ne justifie pas un état global.

### 6. À quoi sert go_router ?

Il associe des URL internes aux écrans et applique des redirections selon la connexion et le rôle. La navigation ne remplace pas les autorisations du repository ou de Firestore.

### 7. Que sont les trois couches ?

Presentation affiche et reçoit les actions. Domain décrit le métier. Data réalise les accès au stockage et aux plugins. Leur séparation limite les dépendances entre interface et base.

### 8. Qu’est-ce qu’un repository ?

Un contrat d’accès aux opérations métier. Les écrans appellent book ou cancel sans connaître la requête SQL ni le document Firestore manipulé.

### 9. Pourquoi SQLite en DEMO ?

C’est une base locale transactionnelle. Elle conserve les rendez-vous sur le téléphone après fermeture, permet de présenter hors ligne et ne demande aucun projet Firebase.

### 10. Où se trouve SQLite sur Windows ?

La cible est Android : le plugin crée la base dans l’espace de l’application Android. Windows sert à compiler. Aucune base ni aucun chemin du Mac n’est nécessaire.

### 11. Comment les deux modes restent-ils séparés ?

main.dart lit APP_MODE et injecte un seul repository. DEMO n’initialise pas Firebase. Une erreur de configuration FIREBASE produit une erreur explicite et ne bascule pas silencieusement en local.

### 12. Firebase et Firestore sont-ils identiques ?

Firebase est une plateforme. Firebase Authentication gère les comptes et connexions ; Cloud Firestore est sa base documentaire utilisée pour les collections et transactions.

### 13. Comment un agent est-il créé ?

L’inscription mobile impose le rôle citoyen. En mode connecté, un outil Admin externe attribue un rôle à un compte et une administration existants. Les règles interdisent de changer soi-même son rôle.

### 14. Quelle différence entre capacité et conflit personnel ?

La capacité limite le total de personnes dans un créneau. Le verrou personnel empêche un même citoyen de réserver deux services au même horaire. Les deux contrôles sont nécessaires.

### 15. Pourquoi une transaction ?

Pour relire l’état et écrire tous les changements de manière atomique. Une modification concurrente Firestore déclenche une nouvelle tentative de lecture ; l’opération entière est confirmée ou refusée.

### 16. Comment fonctionne la dernière place ?

La disponibilité affichée peut devenir obsolète. La transaction relit compteur et capacité. Si la place a disparu, elle refuse la réservation et l’écran invite à choisir un autre créneau.

### 17. Comment empêcher deux rendez-vous simultanés pour un citoyen ?

Les créneaux sont fixes et alignés sur 30 minutes. Une clé déterministe identifie la tranche UTC ; le verrou users/uid/occupied/tranche ne peut pas appartenir à deux réservations actives.

### 18. Pourquoi des créneaux de 30 minutes ?

Cette contrainte simplifie les conflits et le verrouillage sans requête de chevauchement dans une transaction mobile. Une durée variable demanderait de verrouiller plusieurs tranches.

### 19. Comment annuler ?

Le repository relit le rendez-vous, vérifie le propriétaire, le statut et une avance de plus de deux heures. La transaction annule, diminue le compteur et libère le verrou. Les rappels sont ensuite retirés.

### 20. Comment déplacer sans perdre l’ancienne place ?

Contrôler la destination puis libérer l’ancien créneau et réserver le nouveau dans la même transaction. Si la destination est refusée, l’ancien rendez-vous reste intact.

### 21. Que contient le QR ?

Uniquement un jeton opaque aléatoire de 24 octets, encodé en 32 caractères Base64URL. Il ne contient aucune donnée personnelle. L’agent authentifié recherche la réservation autorisée.

### 22. Pourquoi deux actions Vérifier et Valider ?

Vérifier prévisualise sans changer le statut. Valider relit les contrôles dans une transaction et passe le rendez-vous à Effectué. L’utilisateur sait quand l’enregistrement a lieu.

### 23. Peut-on réutiliser un QR ?

Après validation, le statut ne vaut plus Confirmé. Une nouvelle transaction refuse donc l’usage. Après déplacement, l’ancienne référence QR n’est plus valide non plus.

### 24. Qu’est-ce que Expiré ?

C’est le statut effectif d’une réservation confirmée dont les 30 minutes sont terminées. Il est calculé à la lecture, sans service cloud planifié. L’historique conserve l’événement stocké.

### 25. Comment gérer l’heure marocaine ?

Stocker un instant UTC, puis utiliser la zone IANA Africa/Casablanca pour l’affichage et les rappels. Un décalage fixe de plus une heure serait incorrect lors de certains changements horaires.

### 26. Les notifications sont-elles push ?

Non. Le téléphone programme des notifications locales, notamment 24 heures et une heure avant. Aucun service push distant opérationnel n’est revendiqué.

### 27. Quelles preuves de tests disposez-vous ?

Les journaux fournis montrent 24 tests Flutter et 13 tests des règles Firestore réussis. Les résultats Windows, la compilation APK et les essais matériels doivent être notés après leur exécution réelle par Younes.

### 28. Que prouve le test concurrent Firestore ?

Dans le scénario fourni, six citoyens demandent une place pour une capacité de deux. Deux réservations réussissent et le compteur reste à deux. Cela ne constitue pas une preuve de tous les scénarios de production.

### 29. Quelle aide l’IA a-t-elle apportée ?

Codex a assisté la génération du code, des tests et des documents. Son usage est déclaré. Les commits IA ne deviennent pas des contributions de Younes ; celui-ci doit relire, exécuter, modifier et expliquer le code.

### 30. Que reste-t-il avant de déposer ?

Compiler et installer l’APK sur Windows, vérifier le parcours sur Android, tester caméra et rappels, effectuer la recette Firebase si retenue, documenter les contributions humaines réelles et publier seulement avec autorisation.

## Contributions et transparence

Le nom de Younes figure sur la présentation parce qu’il est l’étudiant destinataire du projet. Cela ne modifie pas les auteurs Git. Les commits existants sont attribués à Codex (assistance IA). Les contributions et essais que Younes effectuera doivent être documentés sous son identité réelle, sans modifier les dates ou auteurs passés pour simuler les jalons.

Le règlement exige au moins 15 commits significatifs répartis entre les membres. La livraison ne prétend pas satisfaire cette répartition humaine. Présenter le travail réellement compris, exécuté et réalisé, et déclarer l’assistance IA dans les livrables universitaires.
