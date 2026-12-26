# Questions possibles du professeur

## Pourquoi Riverpod ?

Pour injecter le repository et exposer chargement, erreur et données sans lier la logique aux widgets. Les formulaires conservent leur état local.

## Pourquoi trois couches ?

Pour garder les règles métier indépendantes du stockage et pouvoir tester le même contrat avec SQLite ou Firebase.

## Comment empêcher la dernière place réservée deux fois ?

Relire capacité et compteur dans une transaction. Firestore retente si une autre écriture modifie le document. Les règles imposent la cohérence finale.

## Pourquoi un verrou personnel ?

Le compteur protège la capacité collective, tandis que users/uid/occupied protège un citoyen contre deux services à la même heure.

## Pourquoi 30 minutes fixes ?

Cela rend les conflits déterministes sans requête de chevauchement dans la transaction mobile. La durée variable demanderait plusieurs verrous.

## Le QR contient-il des données personnelles ?

Non. Il contient une référence aléatoire opaque de 192 bits. Le compte agent authentifié effectue la recherche autorisée.

## Peut-on valider deux fois ?

La transaction relit le statut confirmé et le remplace par effectué. Une transaction suivante voit effectué et échoue.

## Pourquoi refaire le QR au déplacement ?

Pour invalider la preuve du précédent horaire tout en gardant la référence lisible de réservation.

## Comment gérer le fuseau marocain ?

Stocker UTC et convertir avec Africa/Casablanca. Ne pas appliquer un décalage fixe.

## Est-ce une application gouvernementale ?

Non, c’est un prototype universitaire indépendant avec administrations, personnes et procédures fictives.

## Les notifications sont-elles push ?

Non. Le téléphone planifie des notifications locales. Aucun FCM distant n’est opérationnel.

## Un citoyen peut-il devenir agent ?

L’inscription impose citoyen. Les règles interdisent les modifications de rôle. Un administrateur externe attribue le rôle.

## Que se passe-t-il si Firebase manque ?

Le mode Firebase affiche une erreur de configuration. Le choix DEMO nécessite une exécution distincte.

## Les 15 commits sont-ils respectés ?

Les commits IA sont déclarés et ne remplacent pas les contributions réelles du binôme ni les jalons passés.

## Avez-vous testé sur téléphone ?

Présenter uniquement les preuves existantes. Un test widget ou un aperçu web ne prouve pas la caméra Android.

## Quelles perspectives ?

Durées variables, suivi plus fin des habilitations, audits serveur, notifications distantes après accord, accessibilité et tests matériels étendus.
