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
