# Idara RDV — Rapport universitaire

Assistance IA : Codex. Données fictives.


# 01 Le projet et le cadre universitaire

# Analyse du sujet officiel

Source lue intégralement : « Mini-projets — Développement Mobile (Flutter/Dart) », huit pages, Pr. Aissa KERKOUR EL MIAD, Faculté des Sciences d’Oujda. Le nom du fichier contient 25_26, mais le corps spécifie bien 2026–2027. L’en-tête de première page mentionne également une session de janvier 2026 : nous retenons le calendrier explicite 2026–2027 du document, sans modifier le PDF.

Sujet 35, page 6 : services, créneaux disponibles, confirmation QR. Firestore et qr_flutter sont suggérés. Android, Flutter stable, Dart 3 et les trois couches sont obligatoires. Les technologies suggérées ne remplacent pas les objectifs pédagogiques.

| Jalon | Date officielle | Livrable |
|---|---|---|
| J3 | 07/10/2026 | Conception, user stories, maquettes, GitHub |
| J4 | 04/11/2026 | Navigation complète, 50 % des fonctions, présentation |
| J5 | 02/12/2026 | Fonctions, persistance, premiers tests |
| J6 | 01/01/2027 à 00h00 | Sources, APK, rapport PDF, vidéo |

Le travail présent commence le 03/12/2026. Aucun historique antérieur ni respect rétroactif des jalons n’est revendiqué. Les pénalités éventuelles relèvent de l’enseignant.

Barème : fonctionnement 7/20, architecture 4, UX 3, jalons 2, tests/Git 1, rapport 1, soutenance individuelle 2. Le bonus concerne seulement les sujets avancés, et n’est pas revendiqué ici.

Le rapport doit compter 15 à 25 pages. La vidéo dure 3 à 5 minutes. La soutenance dure 10 minutes, avec démonstration sur appareil. Pour la caméra, un test physique est exigé. Le dépôt GitHub doit être partagé avec l’enseignant et compter au moins 15 contributions significatives réparties entre les membres. Aucune publication n’a été autorisée ici.

Les outils IA sont autorisés à condition de les déclarer et d’expliquer le code. Les données doivent être fictives. Cette application indépendante ne fournit aucune procédure officielle et ne doit pas recueillir de CIN ou de document réel.


# 02 Besoin et périmètre

# Analyse des besoins

Le déplacement préalable pour trouver un créneau ajoute un déplacement à la démarche elle-même. Le prototype permet de choisir à distance une plage disponible et d’en présenter la confirmation à l’accueil. Il ne dématérialise pas la procédure administrative et ne vérifie pas la validité juridique des pièces.

Le citoyen a besoin d’une information claire, d’un horaire en heure marocaine, d’un historique et d’une modification prévisible. L’agent a besoin d’un périmètre administratif stable, d’un planning et d’un contrôle de présence qui ne puisse s’effectuer deux fois.

Les contraintes principales sont la concurrence pour la dernière place, la confidentialité des rendez-vous, la séparation des rôles et la présentation hors ligne. Le choix de créneaux fixes simplifie la démonstration et permet un verrou déterministe par citoyen et tranche de 30 minutes.

Les notifications locales dépendent des permissions et restrictions du téléphone. Elles ne garantissent pas un acheminement depuis un serveur lorsque l’application n’est jamais ouverte. Aucun push distant n’est revendiqué.

Les données fictives portent des domaines example.test. Les noms de personnes de démonstration sont synthétiques. L’application ne demande ni CIN ni numéro de passeport et ne téléverse aucun justificatif.


# Cahier des charges

Idara RDV est un prototype universitaire de réservation auprès de services administratifs fictifs d’Oujda. Le bénéficiaire citoyen recherche un service, choisit un créneau et conserve une confirmation opaque. L’agent accède seulement à son administration, ouvre ou ferme des créneaux et confirme la présence.

## Périmètre fonctionnel

L’authentification propose inscription citoyenne, connexion, session persistante, profil et déconnexion. En Firebase, un e-mail permet la réinitialisation. Le mode DEMO ne prétend pas envoyer de courriel et fournit deux entrées explicites. Le rôle agent nécessite une attribution de confiance hors application.

Le catalogue contient deux administrations, quatre catégories et huit services : carte nationale, passeport, acte de naissance, résidence, signature, certificat administratif, état civil et permis. Toutes les descriptions et pièces demandées sont indicatives et fictives.

La réservation comporte un calendrier, les places restantes, un récapitulatif et une confirmation. Le système refuse les dates passées, les services fermés et les conflits. Les créneaux durent exactement 30 minutes et commencent sur :00 ou :30 UTC, ce qui correspond aux mêmes minutes à Casablanca. Une capacité entière comprise entre 1 et 50 limite les réservations. Un citoyen ne peut occuper deux services au même horaire.

Une annulation ou un déplacement est possible strictement plus de deux heures avant le début. Le déplacement conserve l’identifiant et la référence lisible, mais change le QR. L’agent valide pendant le créneau uniquement. Le statut expiré se calcule à la lecture après la fin, sans tâche cloud payante.



# 03 Exigences et critères d’acceptation



Android est la cible principale et iOS une source secondaire. L’application utilise Material 3, un thème sombre, le français et une traduction arabe avec RTL. La séparation data/domain/presentation doit rester lisible. L’état et les dépendances utilisent Riverpod. La navigation utilise go_router avec contrôle de rôle.

La persistance DEMO utilise SQLite. Le mode FIREBASE utilise Authentication et Firestore avec transactions. Une erreur de configuration Firebase doit bloquer explicitement ce mode, jamais déclencher un accès local déguisé.

## Acceptation et limites

Les preuves doivent distinguer tests automatiques, aperçu web, tests natifs et tests sur téléphone. L’APK et les émulateurs ne peuvent être déclarés réussis après un échec disque. La validation finale exige encore un appareil réel pour la caméra et les permissions de notifications. Aucun service payant, aucun déploiement et aucune donnée personnelle réelle ne sont autorisés par défaut.


# Backlog fonctionnel

| Priorité | Lot | Définition de terminé |
|---|---|---|
| P0 | Réservation locale | Transaction, capacité, conflits, persistance vérifiés |
| P0 | Deux rôles | Routes et opérations protégées |
| P0 | QR | Référence sans PII, validation unique |
| P0 | Firebase | Repositories et règles, puis validation émulateurs |
| P1 | Modification | Déplacement et libération dans une seule transaction |
| P1 | Agent | Services, créneaux, recherche date/statut, statistiques |
| P1 | UX | Catalogue, états vides et erreurs, thème, RTL |
| P1 | Notifications | Programmation locale et configuration Android |
| P1 | Qualité | Tests unitaires, widgets et intégration native |
| P1 | Universitaire | Rapport, UML, guide et support |
| P0 avant dépôt | Vérification matérielle | APK construit et installé, caméra réelle, rappels réels |
| P0 avant dépôt | Collaboration | Revue et contributions réelles du binôme, partage GitHub autorisé |

Les lignes marquées « avant dépôt » sont des critères restant à valider matériellement ou humainement. Le code livré ne prouve pas à lui seul leur achèvement.


# 04 User stories prioritaires

# User stories et critères

| ID | Acteur | Besoin | Acceptation |
|---|---|---|---|
| US01 | Citoyen | Créer un compte fictif | Rôle citoyen imposé, e-mail valide, mot de passe >=8 caractères |
| US02 | Citoyen | Se connecter et retrouver sa session | Erreur explicite si identifiants invalides |
| US03 | Citoyen | Trouver un service par catégorie ou administration | Filtres cumulables, état vide |
| US04 | Citoyen | Lire les pièces et horaires indicatifs | Mention de démonstration visible |
| US05 | Citoyen | Réserver une place disponible | Écriture atomique et QR opaque |
| US06 | Citoyen | Éviter un conflit personnel | Verrou par tranche, y compris entre services |
| US07 | Citoyen | Annuler ou déplacer | Limite 2 h, compteurs cohérents, QR renouvelé |
| US08 | Citoyen | Recevoir des rappels | 24 h et 1 h, permissions et annulation |
| US09 | Citoyen | Changer langue et thème | Préférences persistantes et RTL |
| US10 | Agent | Voir les rendez-vous attribués | Aucun rendez-vous d’une autre administration |
| US11 | Agent | Gérer les services | Nom, description, documents et activation |
| US12 | Agent | Gérer les créneaux | Capacité, date future, ouverture/fermeture |
| US13 | Agent | Vérifier puis valider un QR | Deux étapes, contrôle date, statut et administration |
| US14 | Agent | Voir les statistiques | Calcul sur les réservations réelles |
| US15 | Équipe | Présenter hors ligne | DEMO SQLite, accès distincts, aucun Firebase simulé |


# 05 Cas d’utilisation et responsabilités

# Descriptions textuelles des cas d’utilisation

## UC01 — Réserver

Acteur : citoyen connecté. Préconditions : service actif, créneau futur avec place libre. Déclencheur : confirmer le récapitulatif. Le système relit le créneau et le verrou, contrôle les règles puis écrit réservation et compteur dans une transaction. Postcondition : réservation confirmée, QR unique et notification de confirmation. Exceptions : dernière place prise, conflit personnel, perte réseau, droits invalides. Aucun changement partiel ne doit rester.

## UC02 — Annuler

Acteur : propriétaire du rendez-vous. Préconditions : confirmé, début dans plus de deux heures. Le système relit l’enregistrement, passe à annulé, libère le verrou et diminue le compteur atomiquement. Les rappels sont supprimés et une notification locale annonce l’annulation. Un second appel échoue.

## UC03 — Déplacer

Acteur : propriétaire. Préconditions : UC02 et autre créneau du même service. Le système vérifie la destination puis libère l’ancien créneau, réserve le nouveau et renouvelle le QR dans une seule transaction. Si la destination échoue, l’ancienne réservation reste inchangée.

## UC04 — Valider une présence

Acteur : agent de l’administration. Préconditions : QR existant, rendez-vous confirmé et horaire courant dans le créneau. Le scan affiche d’abord une vérification. Le bouton Valider effectue la transaction et marque Effectué. Un QR annulé, remplacé, anticipé, expiré ou déjà validé produit un refus explicite.

## UC05 — Gérer les disponibilités

Acteur : agent attribué. Créer un créneau futur de 30 minutes avec capacité valide. Une modification conserve date, service et compteur du créneau existant ; elle change capacité ou activation. L’agent ne peut pas modifier une administration différente ni diminuer la capacité sous les réservations.

## UC06 — S’authentifier

L’inscription crée toujours un citoyen. Firebase utilise son fournisseur Auth. DEMO stocke un hachage PBKDF2 salé pour les comptes fictifs créés et fournit deux accès pédagogiques explicites. Une réinitialisation locale n’envoie aucun e-mail et l’indique clairement. La déconnexion supprime la session et annule les rappels du compte sur cet appareil.


# 06 Architecture en trois couches

# Architecture technique

`domain/` contient les entités immuables, le contrat `AppRepository` et `BookingPolicy`. Il définit les préconditions sans widgets ni Firebase. `data/` réalise le contrat avec SQLite ou Firestore et contient les conversions JSON, le catalogue fictif et les notifications natives. `presentation/` observe des providers et appelle le contrat ; ses écrans ne contiennent aucune requête SQL ou Firestore.

`main.dart` constitue le point d’assemblage. Il sélectionne le mode au démarrage, initialise les ressources, restaure la session et injecte le repository dans ProviderScope. Un seul repository existe par exécution. `core/` regroupe thème, configuration, erreurs, routeur et horloge UTC. `l10n/` centralise les traductions visibles et le composant Label.

Riverpod simplifie le chargement asynchrone et l’invalidation après mutation. Les FutureProvider exposent les états chargement/erreur/données. Les petits états de formulaire restent locaux aux widgets. Cela évite d’introduire un événement ou un use case artificiel pour chaque champ.

La politique de réservation reste commune aux modes. SQLite relit le créneau et les rendez-vous dans une transaction exclusive. Firestore relit le créneau et un verrou `users/{uid}/occupied/{tranche}` dans `runTransaction`. Les règles vérifient les documents associés avec `getAfter`. Un index technique `qr_refs` garantit l’unicité des références QR par écriture atomique.



# 07 Modèle métier et relations

# Schéma et contraintes

En SQLite, `documents(collection TEXT,id TEXT,payload TEXT)` possède une clé primaire composée. Le JSON conserve les mêmes champs que Firestore, ce qui permet de partager les conversions. Les transactions garantissent l’écriture atomique. Les préférences de langue/thème utilisent SharedPreferences ; elles ne stockent aucune réservation.

| Collection | Champs principaux et types | Relations |
|---|---|---|
| users | name/email/phone: string, role: citizen ou agent, administrationId: string? | uid Authentication |
| administrations | name, address, hours: string | services.administrationId |
| categories | name: string | services.category |
| services | name/category/description/icon: string, documents: string[], duration: int, active: bool, administrationId: string | administration |
| time_slots | serviceId/administrationId/lockId/lastAppointmentId: string, start: int UTC ms, capacity/bookedCount: int, active: bool | service |
| appointments | reference/userId/serviceId/administrationId/slotId/qrRef/lockId/status: string ; start/createdAt/updatedAt: int UTC ms | citoyen et créneau |
| notifications | userId/title/body: string, createdAt: int UTC ms | citoyen |
| users/{uid}/occupied | appointmentId: string ; ID = start UTC ms / 1800000 | verrou personnel |
| qr_refs | appointmentId: string ; ID = référence QR | index unique opaque |



# 08 Réserver sans conflit

Une confirmation ne doit pas être un simple ajout de document. Deux citoyens peuvent sélectionner la dernière place avant que l’un confirme. Il faut vérifier à nouveau la disponibilité au moment de l’écriture. La transaction SQLite sérialise les mutations ; la transaction Firestore détecte les modifications concurrentes et retente sa lecture.

En mode local, le repository relit le créneau, vérifie le service actif et recherche un rendez-vous confirmé du citoyen qui chevauche les 30 minutes. Une seule transaction écrit ensuite le rendez-vous et le nouveau compteur. Le test de concurrence lance six demandes pour une capacité de deux et attend exactement deux succès.

En mode Firestore, la transaction lit le document time_slots et le verrou personnel. L’identifiant du verrou est le nombre de tranches de 30 minutes depuis l’époque Unix. Un rendez-vous, son compteur, son verrou et l’index de QR sont écrits ensemble. Les règles comparent l’état avant et l’état après pour refuser une réservation isolée ou un compteur arbitraire.

L’identifiant opaque est généré avant les écritures et la référence lisible sert au dialogue avec l’accueil. Le calendrier affiche des informations qui peuvent devenir obsolètes entre lecture et confirmation. L’erreur de dernière place prise est donc une situation métier normale et doit inviter à choisir un autre horaire.

La durée fixe simplifie le verrouillage et la compréhension. Une future extension à des durées différentes devra réserver toutes les tranches occupées et contrôler la limite d’écritures et de lectures de règles.

# 09 Annulation et déplacement atomique

L’annulation est autorisée seulement au propriétaire, lorsque le statut stocké est confirmé et qu’il reste strictement plus de deux heures. Cette limite évite qu’un même créneau soit libéré pendant l’accueil. Le contrôle est répété dans le repository, puis dans les règles du mode connecté.

L’opération passe le rendez-vous à annulé, décrémente la capacité occupée et supprime le verrou personnel dans la même transaction. Les notifications ne participent pas à cette transaction : une erreur du plugin Android ne doit jamais annuler ou dupliquer une réservation métier. L’interface actualise les données après le commit puis gère séparément le retour de notification.

Le déplacement ne se construit pas comme une annulation suivie d’une nouvelle réservation indépendante. Une panne entre ces deux écritures ferait perdre l’ancienne place. Le repository vérifie la nouvelle plage avant de modifier quoi que ce soit, puis libère l’ancienne et occupe la nouvelle atomiquement. En cas de refus, l’ancienne réservation reste valide.

L’identifiant et la référence de réservation restent stables pour préserver l’historique. La référence QR change : la capture de l’ancien horaire ne doit pas devenir une preuve utilisable pour le nouveau. Dans Firestore, l’ancien index QR disparaît et un nouvel index unique apparaît dans le même lot transactionnel.

Les tests vérifient une annulation répétée, une annulation tardive, une tentative par un autre citoyen, un déplacement correct et un déplacement invalide qui laisse la réservation intacte. Ces tests portent sur le repository local. La source de tests des règles reste distincte pour ne pas attribuer au serveur des résultats obtenus uniquement sur SQLite.

# 10 QR et contrôle de présence

Le QR contient uniquement 32 caractères Base64URL issus de 24 octets aléatoires sécurisés, soit 192 bits. Il ne transporte ni nom, ni CIN, ni téléphone, ni détail administratif. L’agent s’authentifie puis recherche cette référence dans le périmètre de son administration.

La vérification contrôle l’existence, l’administration, le statut confirmé et la fenêtre de 30 minutes. Elle ne consomme pas le rendez-vous. L’écran affiche ensuite une action explicite Valider la présence. La transaction relit le statut avant de passer à effectué, ce qui empêche une validation concurrente répétée.

Une référence inconnue, remplacée, annulée ou déjà utilisée produit un refus. Un rendez-vous futur ou dont le créneau est terminé ne peut pas être validé. L’expiration est dérivée lors de la lecture, sans tâche cloud planifiée et sans facturation supplémentaire.

La démonstration sur le même appareil utilise la copie de la référence et une horloge pédagogique explicite, limitée au mode DEMO. Le badge indique ce temps simulé et les paramètres permettent de revenir au temps réel. Ce mécanisme facilite la soutenance mais ne prouve pas le fonctionnement de la caméra : le PDF impose un test physique pour cette capacité du téléphone.

# 11 Interface et parcours utilisateur

# Maquettes et écrans

Les sources des écrans Flutter constituent des maquettes exécutables. Les captures dans `docs/captures/` sont prises sur l’application réelle en aperçu web , et non des images inventées d’une application Android.

L’accueil combine une identité discrète, un bloc d’action bleu nuit, le prochain rendez-vous et les administrations. Le catalogue empile recherche et filtres. Le calendrier conserve la même hiérarchie. La confirmation donne la priorité au service, à l’heure puis au QR. Le tableau agent présente des chiffres calculés avant ses actions opérationnelles.

Palette : bleu nuit #0F2744, vert #087F5B, fond #F5F7FA, blanc, accent #C69C52. Le thème sombre remplace les surfaces par du bleu très sombre. Les éléments interactifs principaux mesurent au moins 48 pixels logiques. Le contenu se limite en largeur sur les écrans larges. Les libellés d’action sont traduits et la direction change selon la locale.

Les états de chargement utilisent un indicateur, les erreurs proposent Réessayer et les listes vides expliquent le prochain geste. Les confirmations et messages métier utilisent la même zone de retour visuel.

Captures réelles : onboarding, connexion, accueil, services, calendrier, confirmation, tableau agent, vérification, présence effectuée et refus du QR réutilisé. Voir le dossier captures.


# 12 Langues, accessibilité et paramètres

Le français constitue la langue principale. Les libellés essentiels sont centralisés dans l10n/strings.dart avec leur équivalent arabe. Les délégués Flutter fournissent les traductions Material et la direction RTL. Les dates utilisent intl dans la langue choisie. Les préférences persistent indépendamment des rendez-vous.

L’interface adopte une navigation citoyenne à quatre destinations : Accueil, Services, Rendez-vous et Profil. L’agent dispose de destinations adaptées à ses actions. Le routeur refuse l’accès direct d’un citoyen aux routes agent et de l’agent au parcours de réservation citoyenne. Cette protection UX complète les contrôles du repository et du serveur.

Le design system centralise couleurs, formes, typographie, champs, cartes et boutons. Le fond clair contraste avec les surfaces blanches. Le vert porte les actions positives et les statuts confirmés. Le doré sert d’accent discret. Le thème sombre adapte surfaces et texte sans réutiliser un texte sombre sur un fond sombre.

Les formulaires vérifient e-mail, longueur du mot de passe et nom fictif. Les boutons de mutation deviennent indisponibles pendant l’écriture. Les listes vides et les erreurs disposent d’un texte et d’une possibilité de reprise. Les icônes de navigation possèdent des libellés et plusieurs actions une infobulle.

La traduction des descriptions de catalogue et de certains messages techniques nécessite une relecture humaine arabophone avant dépôt. Le test RTL démontre la direction et les libellés présents, pas la qualité linguistique exhaustive. La recette doit aussi couvrir TalkBack, le texte agrandi, le contraste et les petits écrans réels.

# 13 Notifications et gestion du temps

Le plugin flutter_local_notifications affiche une confirmation immédiate et programme deux rappels : 24 heures et une heure avant le début. Une réservation proche ne reçoit pas de rappel dans le passé. Une annulation supprime les rappels et peut afficher une notification locale d’annulation. Un déplacement remplace les échéances.

Android requiert la permission de notifications sur les versions récentes. L’écran Paramètres comporte une demande explicite. Le manifeste inclut POST_NOTIFICATIONS et les receivers de planification et de redémarrage. Le choix inexactAllowWhileIdle évite de demander une permission de réveil exact pour un prototype. Le système Android peut décaler l’alerte selon sa gestion de batterie.

Les dates métier sont des instants UTC en millisecondes. L’affichage et la planification convertissent l’instant dans la zone IANA Africa/Casablanca. Cette démarche prend en compte les règles connues de changement d’heure marocain. Ajouter un décalage fixe dans le code aurait produit des erreurs pendant certaines périodes.

La confirmation et les rappels sont locaux au téléphone. Aucun serveur FCM distant n’envoie de push. L’inbox applicative conserve les événements métier dans notifications. Une notification d’interface persistée et une alerte système sont deux supports différents.

Les essais sur téléphone restent nécessaires : autorisation et refus, application fermée, redémarrage, déplacement puis annulation, économie de batterie. Le mode web ne prétend pas exercer ces capacités natives. L’horloge de soutenance désactive la programmation de rappels fondés sur un temps artificiel.

# 14 Sécurité et protection des données

Le QR ne contient aucun nom, CIN ou téléphone. Les index composites sont dans `firestore.indexes.json` : rendez-vous par userId/start, administrationId/start et administrationId/qrRef ; notifications par userId/createdAt.

Les règles interdisent les écritures de catalogue aux citoyens et la modification du rôle à tous les clients. L’agent peut modifier seulement les services et créneaux attribués, sans réécrire leurs compteurs. Les citoyens doivent écrire simultanément rendez-vous, compteur, verrou et référence QR. L’annulation et le déplacement doivent libérer l’ancien verrou et diminuer l’ancien compteur. Les règles empêchent les lectures des autres citoyens.

Les compteurs enregistrent les réservations non annulées, y compris celles effectuées. Ils ne sont pas un nombre de personnes actuellement présentes. La capacité d’une plage passée n’est jamais réouverte pour réserver rétroactivement.

Le peuplement doit être exécuté sur un émulateur ou un projet de démonstration vide. Les documents existants ne doivent pas être écrasés. L’attribution d’un agent nécessite un script Admin SDK de confiance, hors application.


Les comptes locaux fictifs créés utilisent PBKDF2 HMAC-SHA256 avec un sel aléatoire et 210 000 itérations. Le stockage contient le hachage et le sel, jamais le mot de passe. Les accès DEMO explicites sont réservés au prototype local. Firebase Auth gère les mots de passe du mode connecté.

Les règles adoptent un refus par défaut. L’utilisateur ne peut pas modifier son propre rôle. Un agent ne peut changer la date d’un créneau occupé ni réécrire son compteur. Les règles d’un document de réservation vérifient l’état final de ses documents associés avec getAfter. Le client reste non fiable, même si son interface masque une action.

Le projet ignore .env, les clés de signature et les fichiers de compte de service. Les valeurs d’exemple sont vides. Aucun secret privé ni jeton réel n’a été nécessaire au mode DEMO. Les seuls noms, adresses et procédures du catalogue sont des démonstrations.

Cette architecture ne constitue pas une homologation de sécurité. Treize tests des règles ont réussi sur émulateur, dont le contrôle concurrent. La recette mobile connectée reste nécessaire avant un usage cloud. Un service destiné au public demanderait des contrôles supplémentaires d’abus, un audit et une gouvernance des habilitations.

# 15 Stratégie et résultats des tests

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



# 16 Recette et validation matérielle

# Plan de tests

## Tests unitaires et repository

Le scénario utilise une horloge injectée et une base SQLite neuve. Vérifier catalogue, dates passées, dernière place et concurrence (6 demandes, capacité 2), doubles réservations personnelles, refus d’un autre citoyen, annulation tardive et répétée, déplacement atomique, rotation QR et absence de modification partielle en erreur.

Vérifier QR inconnu, futur, passé, annulé, remplacé, validé deux fois et associé à une autre administration. Fermer puis rouvrir un vrai fichier SQLite et retrouver la session et les rendez-vous. Vérifier que les comptes créés localement ne stockent pas le mot de passe en clair.

## Widgets

Tester les erreurs de formulaire, la connexion de démonstration, le catalogue, le tableau de bord avec des données vides et les libellés arabes en direction RTL. Compléter sur petit écran, thème sombre et texte agrandi. Contrôler les états de chargement, d’erreur et les listes vides.

## Intégration native

`integration_test/booking_flow_test.dart` utilise le plugin SQLite natif : citoyen, réservation, changement de rôle DEMO, validation QR, fermeture/réouverture. L’horloge est contrôlée dans ce test. Cela ne teste pas la caméra physique.

## Règles Firestore

`firebase/test/rules.test.mjs` doit s’exécuter avec Firestore Emulator. Cas : création citoyenne, élévation de rôle interdite, lecture privée, écriture atomique exigée, capacité protégée, périmètre agent, annulation/déplacement et validation QR unique. Une exécution manquante est signalée dans les résultats.

## Recette sur téléphone réel — exigence du PDF

1. Installer l’APK et noter modèle, version Android et version de l’app.
2. Réserver un service mairie ; vérifier heure marocaine et nombre de places.
3. Afficher le QR sur un autre écran, connecter l’agent et tester la caméra avec autorisation puis refus.
4. Vérifier la prévisualisation, valider puis rescanner : refus obligatoire.
5. Réserver demain puis annuler/déplacer : vérifier anciens rappels supprimés.
6. Autoriser les notifications et contrôler réception réelle ; répéter après redémarrage et avec application fermée.
7. Couper le réseau en mode DEMO, redémarrer et retrouver l’historique.
8. Exécuter la recette FIREBASE sur un projet fictif, deux appareils et la dernière place.

Ne pas marquer ces contrôles réussis sans les avoir effectués sur le matériel indiqué.


# 17 Installation et configuration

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


# 18 Difficultés et décisions techniques

L’environnement disposait de Flutter stable et du SDK Android, mais Flutter n’était pas directement présent dans le PATH de la session. Les commandes ont utilisé le chemin du SDK installé. flutter doctor a révélé des licences Android non acceptées, Xcode incomplet et CocoaPods absent. Ces constats ont été enregistrés plutôt que remplacés par un résultat supposé.

La compatibilité des packages ne dépend pas seulement de leur minimum Dart annoncé. Flutter localizations verrouille intl 0.20.2 dans le SDK installé, alors que table_calendar 3.3.0 exige 0.20.3. Le projet utilise donc table_calendar 3.2.0 et la version intl du SDK. Les contraintes SQLite FFI les plus récentes dépendaient également de versions incompatibles de meta. Le fichier pubspec.lock conserve les résolutions retenues.

Une première exécution des tests a révélé une incompatibilité réelle entre une ancienne couche FFI et sqlite3 3.x. Le pin sqlite3 2.9.3 a corrigé le chargement. Les tests de widgets ont ensuite nécessité un défilement réel vers les boutons de démonstration, car la liste ne construit pas tous ses enfants hors écran. Les tests ont été relancés et ont passé leurs assertions.

Le téléchargement Gradle a échoué faute d’espace disque. L’installation Firebase complète et une première tentative légère ont rencontré la même contrainte. Le retrait de caches du projet a ensuite permis un démarrage direct du binaire officiel Firestore et 13 tests de règles réussis. Une erreur de syntaxe a été détectée par l’émulateur puis corrigée avant la relance complète. Le propriétaire a indiqué ne pas pouvoir libérer d’espace. Seuls des caches et installations incomplètes créés à l’intérieur du projet ont été supprimés. Aucun fichier personnel extérieur n’a été retiré.

La compilation web a permis un contrôle complémentaire avec peu de ressources, mais elle ne remplace ni l’APK ni la caméra et les notifications Android. La documentation fournit les commandes exactes de reprise. Le rapport présente séparément code écrit, tests exécutés et contrôles matériels encore manquants.

# 19 Organisation, IA et perspectives

# Git et contributions authentiques

Les commits de cette session portent explicitement l’auteur « Codex (assistance IA) ». Ils regroupent du travail réel réalisé pendant la session. Ils ne constituent pas des contributions du binôme et ne prouvent aucun jalon passé. Aucun dépôt n’a été publié.

Plan de 15 contributions humaines possibles, à effectuer et documenter réellement :

1. Analyse du sujet et matrice de conformité.
2. Validation des user stories et priorités.
3. Relecture de la conception UML.
4. Revue de l’architecture et des injections.
5. Validation des formulaires et de l’authentification.
6. Revue des sérialisations et du catalogue fictif.
7. Tests supplémentaires de concurrence.
8. Revue des règles Firestore et tests émulateurs.
9. Recette du déplacement et de l’annulation.
10. Tests caméra physiques et gestion des refus de permission.
11. Tests notifications sur téléphone et redémarrage.
12. Relecture et correction de la traduction arabe.
13. Tests accessibilité et responsive.
14. Finalisation du rapport avec résultats natifs et contributions.
15. APK, vidéo réelle et répétition de soutenance.

Le binôme choisira la répartition selon ce que chaque membre accomplit. Un commit doit expliquer une modification ou une preuve réelle. Ne pas créer 15 commits vides ni réécrire auteur/date pour simuler une participation. Le partage avec l’enseignant exige l’autorisation de publication demandée par l’utilisateur.


## Déclaration d’assistance IA

Codex a assisté la création du code Flutter/Dart, des repositories, de l’interface, des tests, des règles de sécurité et des documents. Les commandes et résultats présentés correspondent à des exécutions réelles. Les étudiants devront relire les sources, effectuer les recettes manquantes et être capables d’expliquer chaque partie en soutenance. L’identité et les contributions du binôme ne sont pas inventées dans ce rapport.

## Perspectives

Les prochaines étapes sont la compilation APK dans un environnement disposant d’espace, la recette physique et l’intégration Firebase réelle. Des évolutions fonctionnelles pourraient ajouter des durées variables, une file d’attente, un audit serveur et des notifications distantes après accord. Le prototype doit rester limité à des données fictives.

## Références

Sujet officiel du module, huit pages, Pr. Aissa KERKOUR EL MIAD. Documentation Flutter et Dart : docs.flutter.dev et dart.dev. Pages pub.dev des packages du fichier pubspec.yaml. Documentation Firebase : firebase.google.com/docs/firestore et firebase.google.com/docs/emulator-suite. Sources du projet : docs, lib, test et integration_test. Les exemples générés dans ce projet sont déclarés comme assistance IA et ne sont attribués à aucun étudiant sans relecture.