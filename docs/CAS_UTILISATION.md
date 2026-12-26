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
