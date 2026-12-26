# Cahier des charges

Idara RDV est un prototype universitaire de réservation auprès de services administratifs fictifs d’Oujda. Le bénéficiaire citoyen recherche un service, choisit un créneau et conserve une confirmation opaque. L’agent accède seulement à son administration, ouvre ou ferme des créneaux et confirme la présence.

## Périmètre fonctionnel

L’authentification propose inscription citoyenne, connexion, session persistante, profil et déconnexion. En Firebase, un e-mail permet la réinitialisation. Le mode DEMO ne prétend pas envoyer de courriel et fournit deux entrées explicites. Le rôle agent nécessite une attribution de confiance hors application.

Le catalogue contient deux administrations, quatre catégories et huit services : carte nationale, passeport, acte de naissance, résidence, signature, certificat administratif, état civil et permis. Toutes les descriptions et pièces demandées sont indicatives et fictives.

La réservation comporte un calendrier, les places restantes, un récapitulatif et une confirmation. Le système refuse les dates passées, les services fermés et les conflits. Les créneaux durent exactement 30 minutes et commencent sur :00 ou :30 UTC, ce qui correspond aux mêmes minutes à Casablanca. Une capacité entière comprise entre 1 et 50 limite les réservations. Un citoyen ne peut occuper deux services au même horaire.

Une annulation ou un déplacement est possible strictement plus de deux heures avant le début. Le déplacement conserve l’identifiant et la référence lisible, mais change le QR. L’agent valide pendant le créneau uniquement. Le statut expiré se calcule à la lecture après la fin, sans tâche cloud payante.

## Exigences non fonctionnelles

Android est la cible principale et iOS une source secondaire. L’application utilise Material 3, un thème sombre, le français et une traduction arabe avec RTL. La séparation data/domain/presentation doit rester lisible. L’état et les dépendances utilisent Riverpod. La navigation utilise go_router avec contrôle de rôle.

La persistance DEMO utilise SQLite. Le mode FIREBASE utilise Authentication et Firestore avec transactions. Une erreur de configuration Firebase doit bloquer explicitement ce mode, jamais déclencher un accès local déguisé.

## Acceptation et limites

Les preuves doivent distinguer tests automatiques, aperçu web, tests natifs et tests sur téléphone. L’APK et les émulateurs ne peuvent être déclarés réussis après un échec disque. La validation finale exige encore un appareil réel pour la caméra et les permissions de notifications. Aucun service payant, aucun déploiement et aucune donnée personnelle réelle ne sont autorisés par défaut.
