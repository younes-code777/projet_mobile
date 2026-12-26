# Maquettes et écrans

Les sources des écrans Flutter constituent des maquettes exécutables. Les captures dans `docs/captures/` sont prises sur l’application réelle en aperçu web , et non des images inventées d’une application Android.

L’accueil combine une identité discrète, un bloc d’action bleu nuit, le prochain rendez-vous et les administrations. Le catalogue empile recherche et filtres. Le calendrier conserve la même hiérarchie. La confirmation donne la priorité au service, à l’heure puis au QR. Le tableau agent présente des chiffres calculés avant ses actions opérationnelles.

Palette : bleu nuit #0F2744, vert #087F5B, fond #F5F7FA, blanc, accent #C69C52. Le thème sombre remplace les surfaces par du bleu très sombre. Les éléments interactifs principaux mesurent au moins 48 pixels logiques. Le contenu se limite en largeur sur les écrans larges. Les libellés d’action sont traduits et la direction change selon la locale.

Les états de chargement utilisent un indicateur, les erreurs proposent Réessayer et les listes vides expliquent le prochain geste. Les confirmations et messages métier utilisent la même zone de retour visuel.

Captures réelles : onboarding, connexion, accueil, services, calendrier, confirmation, tableau agent, vérification, présence effectuée et refus du QR réutilisé. Voir le dossier captures.
