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
