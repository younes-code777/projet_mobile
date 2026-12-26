# Architecture technique

`domain/` contient les entités immuables, le contrat `AppRepository` et `BookingPolicy`. Il définit les préconditions sans widgets ni Firebase. `data/` réalise le contrat avec SQLite ou Firestore et contient les conversions JSON, le catalogue fictif et les notifications natives. `presentation/` observe des providers et appelle le contrat ; ses écrans ne contiennent aucune requête SQL ou Firestore.

`main.dart` constitue le point d’assemblage. Il sélectionne le mode au démarrage, initialise les ressources, restaure la session et injecte le repository dans ProviderScope. Un seul repository existe par exécution. `core/` regroupe thème, configuration, erreurs, routeur et horloge UTC. `l10n/` centralise les traductions visibles et le composant Label.

Riverpod simplifie le chargement asynchrone et l’invalidation après mutation. Les FutureProvider exposent les états chargement/erreur/données. Les petits états de formulaire restent locaux aux widgets. Cela évite d’introduire un événement ou un use case artificiel pour chaque champ.

La politique de réservation reste commune aux modes. SQLite relit le créneau et les rendez-vous dans une transaction exclusive. Firestore relit le créneau et un verrou `users/{uid}/occupied/{tranche}` dans `runTransaction`. Les règles vérifient les documents associés avec `getAfter`. Un index technique `qr_refs` garantit l’unicité des références QR par écriture atomique.

Le modèle privilégie des créneaux de 30 minutes pour avoir une clé de conflit déterministe, sans requête d’intervalles dans une transaction mobile Firestore. Le catalogue mentionne une durée estimée de 30 minutes pour chaque service. Un service nécessitant une durée variable demanderait un ensemble de verrous par tranche.

Les dates sont des entiers UTC en millisecondes, convertis avec le package timezone et la zone IANA Africa/Casablanca. On n’ajoute pas manuellement « une heure », car l’heure marocaine peut changer. Une horloge injectable rend les tests déterministes.

Le statut Expiré est dérivé après la fin de la plage. Le stockage garde l’événement original confirmé pour préserver l’historique. Les statistiques utilisent le statut effectif. Aucune fonction planifiée cloud n’est nécessaire.

Le QR est un jeton aléatoire de 192 bits (32 caractères Base64URL), pas une signature personnelle. Il sert de référence opaque à rechercher après authentification de l’agent. La lecture du QR n’enregistre rien ; le bouton de validation effectue la transition atomique.

L’application a été produite avec assistance Codex. Les choix et les limites doivent être compris et revus par les étudiants. Treize tests de règles ont réussi sur l’émulateur Firestore. Ils ne constituent pas une homologation de sécurité ni une recette complète du client mobile connecté.
