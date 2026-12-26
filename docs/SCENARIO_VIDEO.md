# Vidéo de démonstration — 4 minutes

00:00–00:20 : titre Idara RDV, sujet 35, prototype indépendant, données fictives. Expliquer le problème d’un déplacement préalable.

00:20–00:50 : ouvrir l’application en mode DEMO. Montrer l’accueil, les administrations, le filtre Vie citoyenne ou État civil. Ouvrir Acte de naissance et lire la mention de démonstration.

00:50–01:35 : choisir demain et un créneau. Montrer le récapitulatif, confirmer, afficher QR et référence. Ouvrir Mes rendez-vous et relancer l’app pour prouver la persistance.

01:35–02:10 : déplacer vers une autre plage et montrer la mise à jour. Pour la séquence de validation sur un seul appareil, copier le nouveau QR et activer explicitement l’horloge pédagogique DEMO.

02:10–03:10 : se déconnecter, entrer en Démo agent, montrer le compteur calculé. Coller le QR ou scanner depuis un deuxième écran sur téléphone réel. Vérifier sans consommer, valider la présence, puis répéter pour montrer le refus.

03:10–03:35 : montrer la gestion des créneaux et l’impossibilité d’agir hors administration. Revenir au profil, passer en arabe RTL puis thème sombre.

03:35–04:00 : montrer les tests réels, expliquer les deux sources de données et déclarer l’assistance Codex. Annoncer précisément les validations matérielles restant à effectuer.

Capturer en 1080p ou à la résolution native. Préférer une narration humaine claire. Ne pas afficher d’identifiants personnels, de jetons Firebase ou de notification privée. Une capture de l’aperçu web doit être légendée comme telle et ne doit pas être présentée comme un test Android physique.

Android, après installation : `adb shell screenrecord --time-limit 240 /sdcard/idara-demo.mp4`, puis `adb pull /sdcard/idara-demo.mp4`. Pour une vidéo de quatre minutes, vérifier la limite de screenrecord sur l’appareil et enregistrer plusieurs segments si nécessaire. Assembler par exemple avec FFmpeg, en conservant la chronologie réelle. Les sources du scénario restent utilisables si une capture longue n’est pas possible dans l’environnement courant.

## Capture fournie

Une capture réelle de l’aperçu web DEMO a été produite en MP4 H.264 de 4 minutes (430 × 1000), sans narration. La lecture accélère la session de 521,2 secondes par un facteur d’environ 2,172. Le bandeau annonce le web, l’accélération, l’horloge DEMO et la saisie QR. Cette vidéo ne remplace pas la vidéo finale sur téléphone ni la preuve du scan caméra.
