#!/usr/bin/env python3
"""Génère le rapport universitaire depuis les sources Markdown du projet."""
from pathlib import Path
import re,html,os
from reportlab.pdfgen import canvas
from reportlab.platypus import SimpleDocTemplate,Paragraph,Spacer,PageBreak,Table,TableStyle,Image,KeepTogether
from reportlab.lib import colors
from reportlab.lib.styles import getSampleStyleSheet,ParagraphStyle
from reportlab.lib.enums import TA_LEFT
from reportlab.graphics.shapes import Drawing,Rect,String,Line,Polygon
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
ROOT=Path(__file__).resolve().parents[1];D=ROOT/'docs';O=ROOT/'outputs';O.mkdir(exist_ok=True)
FONT=os.environ.get('IDARA_REPORT_FONT','')
BOLD=os.environ.get('IDARA_REPORT_BOLD_FONT','')
if FONT and BOLD and Path(FONT).exists() and Path(BOLD).exists():
 pdfmetrics.registerFont(TTFont('Report',FONT));pdfmetrics.registerFont(TTFont('ReportBold',BOLD))
else:FONT=None
F='Report' if FONT else 'Helvetica';FB='ReportBold' if FONT else 'Helvetica-Bold'
navy=colors.HexColor('#0F2744');green=colors.HexColor('#087F5B');gold=colors.HexColor('#C69C52')
styles=getSampleStyleSheet()
styles.add(ParagraphStyle(name='BodyFR',fontName=F,fontSize=10.2,leading=14.8,textColor=navy,spaceAfter=9))
styles.add(ParagraphStyle(name='H1FR',fontName=FB,fontSize=23,leading=28,textColor=navy,spaceAfter=20))
styles.add(ParagraphStyle(name='H2FR',fontName=FB,fontSize=13,leading=18,textColor=green,spaceBefore=10,spaceAfter=7))
styles.add(ParagraphStyle(name='SmallFR',fontName=F,fontSize=8,leading=11,textColor=navy))
P=lambda s:Paragraph(html.escape(s).replace('`',''),styles['BodyFR'])
def content(name):return (D/name).read_text(encoding='utf-8')
def flow(text):
 result=[];lines=text.splitlines();i=0
 while i<len(lines):
  line=lines[i].strip()
  if not line:i+=1;continue
  if line.startswith('# '):i+=1;continue
  if line.startswith('```'):
   i+=1;code=[]
   while i<len(lines) and not lines[i].startswith('```'):code.append(lines[i]);i+=1
   result.append(Paragraph(html.escape('\n'.join(code)).replace('\n','<br/>'),styles['SmallFR']));result.append(Spacer(1,8));i+=1;continue
  if line.startswith('## '):result.append(Paragraph(html.escape(line[3:]),styles['H2FR']));i+=1;continue
  if line.startswith('|'):
   rows=[]
   while i<len(lines) and lines[i].strip().startswith('|'):
    vals=[v.strip() for v in lines[i].strip().strip('|').split('|')]
    if not all(re.fullmatch(r'[-: ]+',v) for v in vals): rows.append([Paragraph(html.escape(v),styles['SmallFR']) for v in vals])
    i+=1
   if rows:
    n=len(rows[0]);tbl=Table(rows,colWidths=[475/n]*n,hAlign='LEFT');tbl.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),colors.HexColor('#E7F2ED')),('VALIGN',(0,0),(-1,-1),'TOP'),('LINEBELOW',(0,0),(-1,0),1,green),('BOTTOMPADDING',(0,0),(-1,-1),5),('TOPPADDING',(0,0),(-1,-1),5),('ROWBACKGROUNDS',(0,1),(-1,-1),[colors.white,colors.HexColor('#F5F7FA')]) ]));result.extend([tbl,Spacer(1,12)])
   continue
  para=[line];i+=1
  while i<len(lines) and lines[i].strip() and not lines[i].startswith(('#','|','```')):
   para.append(lines[i].strip());i+=1
  result.append(P(' '.join(para)))
 return result

def diagram(kind):
 d=Drawing(475,225)
 def box(x,y,w,h,text,color=navy):
  d.add(Rect(x,y,w,h,rx=7,ry=7,fillColor=color,strokeColor=None))
  for j,t in enumerate(text.split('\n')):d.add(String(x+w/2,y+h/2+5-(j*15),t,fontName=F,fontSize=10,fillColor=colors.white,textAnchor='middle'))
 def arrow(x1,y1,x2,y2):
  d.add(Line(x1,y1,x2,y2,strokeColor=green,strokeWidth=1.5));d.add(Polygon([x2,y2,x2-5,y2+3,x2-5,y2-3],fillColor=green,strokeColor=green))
 if kind=='architecture':
  box(15,145,135,62,'presentation\nWidgets et Riverpod');box(170,145,135,62,'domain\nEntités et politiques');box(325,145,135,62,'data\nRepositories')
  arrow(150,176,170,176);arrow(325,176,305,176);box(170,32,135,60,'AppRepository\nContrat commun',green);d.add(Line(235,145,235,92,strokeColor=green));box(10,32,135,60,'SQLite\nMode DEMO');box(325,32,135,60,'Auth et Firestore\nMode FIREBASE');arrow(170,62,145,62);arrow(305,62,325,62)
 elif kind=='classes':
  box(165,145,145,62,'UserProfile\nid, rôle, administration');box(10,35,135,65,'Service\nid, pièces, catégorie');box(170,35,135,65,'TimeSlot\nstart, capacité, compteur');box(325,35,140,65,'Appointment\nstatut, référence, QR');arrow(145,65,170,65);arrow(305,65,325,65);d.add(Line(310,175,395,175,strokeColor=green));d.add(Line(395,175,395,100,strokeColor=green))
 elif kind=='qr':
  for x,t in [(10,'Référence opaque'),(170,'Contrôles agent'),(330,'Transaction')]:box(x,140,135,55,t)
  arrow(145,166,170,166);arrow(305,166,330,166);box(50,30,170,70,'Administration attribuée\nCréneau courant\nStatut confirmé',green);box(255,30,170,70,'Relire le statut\nPasser à effectué\nRefuser un second usage',green)
 else:
  xs=[50,230,425];names=['Citoyen','Repository','Stockage']
  for x,n in zip(xs,names):d.add(String(x,207,n,fontName=FB,fontSize=11,textAnchor='middle',fillColor=navy));d.add(Line(x,195,x,10,strokeColor=colors.HexColor('#BBC9CF')))
  for y,x1,x2,label in [(172,50,230,'Confirmer'),(135,230,425,'Relire créneau et verrou'),(97,230,425,'Écrire ensemble réservation et compteur'),(58,425,230,'Commit ou refus'),(22,230,50,'QR ou erreur')]:
   d.add(Line(x1,y,x2,y,strokeColor=green,strokeWidth=1.5));d.add(String((x1+x2)/2,y+7,label,fontName=F,fontSize=8,textAnchor='middle',fillColor=navy))
 return d

sections=[
('Le projet et le cadre universitaire',content('SUJET_ET_CONFORMITE.md'),None),
('Besoin et périmètre',content('ANALYSE_DES_BESOINS.md')+'\n\n'+content('CAHIER_DES_CHARGES.md').split('## Exigences non fonctionnelles')[0],None),
('Exigences et critères d’acceptation',content('CAHIER_DES_CHARGES.md').split('## Exigences non fonctionnelles')[1]+'\n\n'+content('BACKLOG.md'),None),
('User stories prioritaires',content('USER_STORIES.md'),None),
('Cas d’utilisation et responsabilités',content('CAS_UTILISATION.md'),None),
('Architecture en trois couches',content('ARCHITECTURE.md').split('Le modèle privilégie')[0],'architecture'),
('Modèle métier et relations',content('BASE_DE_DONNEES.md').split('Le QR ne contient')[0],'classes'),
('Réserver sans conflit', '''Une confirmation ne doit pas être un simple ajout de document. Deux citoyens peuvent sélectionner la dernière place avant que l’un confirme. Il faut vérifier à nouveau la disponibilité au moment de l’écriture. La transaction SQLite sérialise les mutations ; la transaction Firestore détecte les modifications concurrentes et retente sa lecture.

En mode local, le repository relit le créneau, vérifie le service actif et recherche un rendez-vous confirmé du citoyen qui chevauche les 30 minutes. Une seule transaction écrit ensuite le rendez-vous et le nouveau compteur. Le test de concurrence lance six demandes pour une capacité de deux et attend exactement deux succès.

En mode Firestore, la transaction lit le document time_slots et le verrou personnel. L’identifiant du verrou est le nombre de tranches de 30 minutes depuis l’époque Unix. Un rendez-vous, son compteur, son verrou et l’index de QR sont écrits ensemble. Les règles comparent l’état avant et l’état après pour refuser une réservation isolée ou un compteur arbitraire.

L’identifiant opaque est généré avant les écritures et la référence lisible sert au dialogue avec l’accueil. Le calendrier affiche des informations qui peuvent devenir obsolètes entre lecture et confirmation. L’erreur de dernière place prise est donc une situation métier normale et doit inviter à choisir un autre horaire.

La durée fixe simplifie le verrouillage et la compréhension. Une future extension à des durées différentes devra réserver toutes les tranches occupées et contrôler la limite d’écritures et de lectures de règles.''','sequence'),
('Annulation et déplacement atomique', '''L’annulation est autorisée seulement au propriétaire, lorsque le statut stocké est confirmé et qu’il reste strictement plus de deux heures. Cette limite évite qu’un même créneau soit libéré pendant l’accueil. Le contrôle est répété dans le repository, puis dans les règles du mode connecté.

L’opération passe le rendez-vous à annulé, décrémente la capacité occupée et supprime le verrou personnel dans la même transaction. Les notifications ne participent pas à cette transaction : une erreur du plugin Android ne doit jamais annuler ou dupliquer une réservation métier. L’interface actualise les données après le commit puis gère séparément le retour de notification.

Le déplacement ne se construit pas comme une annulation suivie d’une nouvelle réservation indépendante. Une panne entre ces deux écritures ferait perdre l’ancienne place. Le repository vérifie la nouvelle plage avant de modifier quoi que ce soit, puis libère l’ancienne et occupe la nouvelle atomiquement. En cas de refus, l’ancienne réservation reste valide.

L’identifiant et la référence de réservation restent stables pour préserver l’historique. La référence QR change : la capture de l’ancien horaire ne doit pas devenir une preuve utilisable pour le nouveau. Dans Firestore, l’ancien index QR disparaît et un nouvel index unique apparaît dans le même lot transactionnel.

Les tests vérifient une annulation répétée, une annulation tardive, une tentative par un autre citoyen, un déplacement correct et un déplacement invalide qui laisse la réservation intacte. Ces tests portent sur le repository local. La source de tests des règles reste distincte pour ne pas attribuer au serveur des résultats obtenus uniquement sur SQLite.''',None),
('QR et contrôle de présence', '''Le QR contient uniquement 32 caractères Base64URL issus de 24 octets aléatoires sécurisés, soit 192 bits. Il ne transporte ni nom, ni CIN, ni téléphone, ni détail administratif. L’agent s’authentifie puis recherche cette référence dans le périmètre de son administration.

La vérification contrôle l’existence, l’administration, le statut confirmé et la fenêtre de 30 minutes. Elle ne consomme pas le rendez-vous. L’écran affiche ensuite une action explicite Valider la présence. La transaction relit le statut avant de passer à effectué, ce qui empêche une validation concurrente répétée.

Une référence inconnue, remplacée, annulée ou déjà utilisée produit un refus. Un rendez-vous futur ou dont le créneau est terminé ne peut pas être validé. L’expiration est dérivée lors de la lecture, sans tâche cloud planifiée et sans facturation supplémentaire.

La démonstration sur le même appareil utilise la copie de la référence et une horloge pédagogique explicite, limitée au mode DEMO. Le badge indique ce temps simulé et les paramètres permettent de revenir au temps réel. Ce mécanisme facilite la soutenance mais ne prouve pas le fonctionnement de la caméra : le PDF impose un test physique pour cette capacité du téléphone.''','qr'),
('Interface et parcours utilisateur',content('MAQUETTES.md'), 'screens'),
('Langues, accessibilité et paramètres', '''Le français constitue la langue principale. Les libellés essentiels sont centralisés dans l10n/strings.dart avec leur équivalent arabe. Les délégués Flutter fournissent les traductions Material et la direction RTL. Les dates utilisent intl dans la langue choisie. Les préférences persistent indépendamment des rendez-vous.

L’interface adopte une navigation citoyenne à quatre destinations : Accueil, Services, Rendez-vous et Profil. L’agent dispose de destinations adaptées à ses actions. Le routeur refuse l’accès direct d’un citoyen aux routes agent et de l’agent au parcours de réservation citoyenne. Cette protection UX complète les contrôles du repository et du serveur.

Le design system centralise couleurs, formes, typographie, champs, cartes et boutons. Le fond clair contraste avec les surfaces blanches. Le vert porte les actions positives et les statuts confirmés. Le doré sert d’accent discret. Le thème sombre adapte surfaces et texte sans réutiliser un texte sombre sur un fond sombre.

Les formulaires vérifient e-mail, longueur du mot de passe et nom fictif. Les boutons de mutation deviennent indisponibles pendant l’écriture. Les listes vides et les erreurs disposent d’un texte et d’une possibilité de reprise. Les icônes de navigation possèdent des libellés et plusieurs actions une infobulle.

La traduction des descriptions de catalogue et de certains messages techniques nécessite une relecture humaine arabophone avant dépôt. Le test RTL démontre la direction et les libellés présents, pas la qualité linguistique exhaustive. La recette doit aussi couvrir TalkBack, le texte agrandi, le contraste et les petits écrans réels.''',None),
('Notifications et gestion du temps', '''Le plugin flutter_local_notifications affiche une confirmation immédiate et programme deux rappels : 24 heures et une heure avant le début. Une réservation proche ne reçoit pas de rappel dans le passé. Une annulation supprime les rappels et peut afficher une notification locale d’annulation. Un déplacement remplace les échéances.

Android requiert la permission de notifications sur les versions récentes. L’écran Paramètres comporte une demande explicite. Le manifeste inclut POST_NOTIFICATIONS et les receivers de planification et de redémarrage. Le choix inexactAllowWhileIdle évite de demander une permission de réveil exact pour un prototype. Le système Android peut décaler l’alerte selon sa gestion de batterie.

Les dates métier sont des instants UTC en millisecondes. L’affichage et la planification convertissent l’instant dans la zone IANA Africa/Casablanca. Cette démarche prend en compte les règles connues de changement d’heure marocain. Ajouter un décalage fixe dans le code aurait produit des erreurs pendant certaines périodes.

La confirmation et les rappels sont locaux au téléphone. Aucun serveur FCM distant n’envoie de push. L’inbox applicative conserve les événements métier dans notifications. Une notification d’interface persistée et une alerte système sont deux supports différents.

Les essais sur téléphone restent nécessaires : autorisation et refus, application fermée, redémarrage, déplacement puis annulation, économie de batterie. Le mode web ne prétend pas exercer ces capacités natives. L’horloge de soutenance désactive la programmation de rappels fondés sur un temps artificiel.''',None),
('Sécurité et protection des données', 'Le QR ne contient'+content('BASE_DE_DONNEES.md').split('Le QR ne contient')[1]+'''\n\nLes comptes locaux fictifs créés utilisent PBKDF2 HMAC-SHA256 avec un sel aléatoire et 210 000 itérations. Le stockage contient le hachage et le sel, jamais le mot de passe. Les accès DEMO explicites sont réservés au prototype local. Firebase Auth gère les mots de passe du mode connecté.

Les règles adoptent un refus par défaut. L’utilisateur ne peut pas modifier son propre rôle. Un agent ne peut changer la date d’un créneau occupé ni réécrire son compteur. Les règles d’un document de réservation vérifient l’état final de ses documents associés avec getAfter. Le client reste non fiable, même si son interface masque une action.

Le projet ignore .env, les clés de signature et les fichiers de compte de service. Les valeurs d’exemple sont vides. Aucun secret privé ni jeton réel n’a été nécessaire au mode DEMO. Les seuls noms, adresses et procédures du catalogue sont des démonstrations.

Cette architecture ne constitue pas une homologation de sécurité. Treize tests des règles ont réussi sur émulateur, dont le contrôle concurrent. La recette mobile connectée reste nécessaire avant un usage cloud. Un service destiné au public demanderait des contrôles supplémentaires d’abus, un audit et une gouvernance des habilitations.''',None),
('Stratégie et résultats des tests', content('RESULTATS_TESTS.md').split('La vidéo fournie')[0],None),
('Recette et validation matérielle',content('PLAN_DE_TESTS.md'),None),
('Installation et configuration', content('INSTALLATION.md'),None),
('Difficultés et décisions techniques', '''L’environnement disposait de Flutter stable et du SDK Android, mais Flutter n’était pas directement présent dans le PATH de la session. Les commandes ont utilisé le chemin du SDK installé. flutter doctor a révélé des licences Android non acceptées, Xcode incomplet et CocoaPods absent. Ces constats ont été enregistrés plutôt que remplacés par un résultat supposé.

La compatibilité des packages ne dépend pas seulement de leur minimum Dart annoncé. Flutter localizations verrouille intl 0.20.2 dans le SDK installé, alors que table_calendar 3.3.0 exige 0.20.3. Le projet utilise donc table_calendar 3.2.0 et la version intl du SDK. Les contraintes SQLite FFI les plus récentes dépendaient également de versions incompatibles de meta. Le fichier pubspec.lock conserve les résolutions retenues.

Une première exécution des tests a révélé une incompatibilité réelle entre une ancienne couche FFI et sqlite3 3.x. Le pin sqlite3 2.9.3 a corrigé le chargement. Les tests de widgets ont ensuite nécessité un défilement réel vers les boutons de démonstration, car la liste ne construit pas tous ses enfants hors écran. Les tests ont été relancés et ont passé leurs assertions.

Le téléchargement Gradle a échoué faute d’espace disque. L’installation Firebase complète et une première tentative légère ont rencontré la même contrainte. Le retrait de caches du projet a ensuite permis un démarrage direct du binaire officiel Firestore et 13 tests de règles réussis. Une erreur de syntaxe a été détectée par l’émulateur puis corrigée avant la relance complète. Le propriétaire a indiqué ne pas pouvoir libérer d’espace. Seuls des caches et installations incomplètes créés à l’intérieur du projet ont été supprimés. Aucun fichier personnel extérieur n’a été retiré.

La compilation web a permis un contrôle complémentaire avec peu de ressources, mais elle ne remplace ni l’APK ni la caméra et les notifications Android. La documentation fournit les commandes exactes de reprise. Le rapport présente séparément code écrit, tests exécutés et contrôles matériels encore manquants.''',None),
('Organisation, IA et perspectives',content('COMMITS_ET_CONTRIBUTIONS.md')+'''\n\n## Déclaration d’assistance IA

Codex a assisté la création du code Flutter/Dart, des repositories, de l’interface, des tests, des règles de sécurité et des documents. Les commandes et résultats présentés correspondent à des exécutions réelles. Les étudiants devront relire les sources, effectuer les recettes manquantes et être capables d’expliquer chaque partie en soutenance. L’identité et les contributions du binôme ne sont pas inventées dans ce rapport.

## Perspectives

Les prochaines étapes sont la compilation APK dans un environnement disposant d’espace, la recette physique et l’intégration Firebase réelle. Des évolutions fonctionnelles pourraient ajouter des durées variables, une file d’attente, un audit serveur et des notifications distantes après accord. Le prototype doit rester limité à des données fictives.

## Références

Sujet officiel du module, huit pages, Pr. Aissa KERKOUR EL MIAD. Documentation Flutter et Dart : docs.flutter.dev et dart.dev. Pages pub.dev des packages du fichier pubspec.yaml. Documentation Firebase : firebase.google.com/docs/firestore et firebase.google.com/docs/emulator-suite. Sources du projet : docs, lib, test et integration_test. Les exemples générés dans ce projet sont déclarés comme assistance IA et ne sont attribués à aucun étudiant sans relecture.''',None)
]

def footer(c,doc):
 c.saveState();c.setFillColor(navy);c.setFont(F,8);c.drawString(55,30,'Idara RDV — Prototype universitaire indépendant — 2026–2027');c.drawRightString(540,30,str(doc.page));c.setStrokeColor(gold);c.line(55,45,540,45);c.restoreState()
story=[]
story.extend([Spacer(1,75),Paragraph('IDARA RDV',ParagraphStyle('Cover',fontName=FB,fontSize=42,leading=50,textColor=navy)),Spacer(1,16),Paragraph('Prise de rendez-vous administratif',styles['H1FR']),Spacer(1,22),P('Rapport de projet universitaire de développement mobile'),P('Université Mohammed Premier — Faculté des Sciences d’Oujda'),P('Filière IA/DI — Semestre 5'),P('Année universitaire 2026–2027'),Spacer(1,20),P('Responsable du module : Pr. Aissa KERKOUR EL MIAD'),Spacer(1,36),P('Prototype indépendant • Toutes les données sont fictives'),P('Identité des membres du binôme : à renseigner par les étudiants'),P('Assistance IA déclarée : Codex'),Spacer(1,35),P('État du rapport : 3 décembre 2026. Les limites de validation figurent dans les résultats de tests. Aucun APK ni test physique réussi n’est revendiqué après l’échec disque.'),PageBreak()])
source=['# Idara RDV — Rapport universitaire\n\nAssistance IA : Codex. Données fictives.\n']
for i,(title,text,kind) in enumerate(sections,1):
 story.append(Paragraph(f'{i:02d}  {html.escape(title)}',styles['H1FR']));source.append(f'\n# {i:02d} {title}\n\n{text}')
 if kind and kind!='screens':story.extend([diagram(kind),Spacer(1,15)])
 story.extend(flow(text))
 if kind=='screens':
  paths=[D/'captures'/'02-accueil.png',D/'captures'/'05-confirmation.png']
  ims=[Image(str(p),width=160,height=347) for p in paths if p.exists()]
  if ims:story.extend([Spacer(1,12),Table([ims],colWidths=[220]*len(ims))])
 if i<len(sections):story.append(PageBreak())
(D/'RAPPORT.md').write_text('\n'.join(source),encoding='utf-8')
doc=SimpleDocTemplate(str(O/'Idara_RDV_Rapport.pdf'),pagesize=(595.276,841.89),rightMargin=55,leftMargin=55,topMargin=55,bottomMargin=62,title='Idara RDV — Rapport universitaire',author='Projet universitaire — Assistance Codex déclarée')
doc.build(story,onFirstPage=footer,onLaterPages=footer)
print(O/'Idara_RDV_Rapport.pdf')
