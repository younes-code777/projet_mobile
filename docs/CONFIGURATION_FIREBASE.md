# Configuration Firebase

Aucun projet cloud, abonnement ni service payant n’a été activé. Utiliser un projet de démonstration avec uniquement des données fictives. Activer Authentication avec fournisseur e-mail/mot de passe et créer une base Firestore. Vérifier le plan et les quotas dans la console sans activer de facturation.

Créer une application Android de package `ma.univ.demo.idara_rdv`. Passer les paramètres clients Firebase par `--dart-define-from-file` dans un fichier privé ignoré, par exemple `.env.firebase.json`, avec APP_MODE=FIREBASE, FIREBASE_API_KEY, FIREBASE_APP_ID, FIREBASE_PROJECT_ID et FIREBASE_MESSAGING_SENDER_ID. Ces paramètres clients ne sont pas une clé privée, mais ils ne sont pas publiés ici conformément au sujet. Ne jamais embarquer de compte de service.

Le fichier doit être du JSON si utilisé avec dart-define-from-file. `.env.example` documente les noms ; un fichier dotenv n’est pas chargé automatiquement. Une configuration manquante produit un message d’erreur visible.

```sh
flutter run --dart-define-from-file=.env.firebase.json
```

Dans un environnement autorisé et disposant de place :

```sh
npm install --prefix firebase
firebase/node_modules/.bin/firebase emulators:exec --only firestore --project demo-idara-rdv 'cd firebase && npm run test:rules'
```

Aucune connexion cloud n’est nécessaire pour ce projet `demo-`. Pour connecter l’app aux émulateurs Auth et Firestore, démarrer les deux puis définir USE_FIREBASE_EMULATORS=true et FIREBASE_EMULATOR_HOST=10.0.2.2 pour l’émulateur Android ou l’adresse LAN du poste pour un téléphone réel. La configuration Firebase cliente reste requise, avec des valeurs fictives adaptées aux émulateurs.

Exporter le catalogue avec `dart run tool/export_seed.dart`, puis `python3 tool/seed_firestore.py`. Le script vise localhost par défaut, ajoute les documents manquants et préserve les existants. Le cloud nécessite explicitement `--production --project ID` et un jeton OAuth éphémère dans FIREBASE_SEED_TOKEN. Ne jamais versionner le jeton. Ne pas lancer ce script contre une base réelle sans autorisation.

Déployer les règles et index seulement sur autorisation explicite : `firebase deploy --only firestore:rules,firestore:indexes --project ID`. Après déploiement des index, attendre leur état prêt. Les tests locaux doivent réussir avant toute validation du mode cloud.

Créer d’abord un compte citoyen fictif, puis faire attribuer le rôle agent par un administrateur de confiance. `tool/provision_agent.mjs UID ADMINISTRATION_ID` utilise Admin SDK avec Application Default Credentials hors mobile. Installer firebase-admin avec `npm install --prefix firebase firebase-admin`, fournir les droits requis et exécuter le script depuis un poste de confiance. Il ne crée aucun mot de passe et vérifie l’existence du compte et de l’administration.

Les repositories FIREBASE sont implémentés. Treize tests de règles sur l’émulateur ont réussi. La recette mobile connectée à un projet externe reste à réaliser. Aucune réussite de connexion réelle n’est revendiquée.
