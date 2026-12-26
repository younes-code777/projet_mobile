// Générateur documentaire facultatif. Aucun de ces outils n’est nécessaire à l’app Flutter.
import fs from 'node:fs/promises';
import path from 'node:path';
import {pathToFileURL,fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'..');
const runtime=process.env.RUNTIME_NODE_MODULES;
const skill=process.env.CODEX_PRESENTATIONS_SKILL_DIR;
const python=process.env.RUNTIME_PYTHON;
if(!runtime||!skill||!python)throw Error('Définir RUNTIME_NODE_MODULES, CODEX_PRESENTATIONS_SKILL_DIR et RUNTIME_PYTHON depuis le runtime documentaire Codex. Le PPTX fourni reste éditable sans ces outils.');
const {Presentation,PresentationFile}=await import(pathToFileURL(path.join(runtime,'@oai/artifact-tool/dist/artifact_tool.mjs')).href).catch(async()=>{
 const {createRequire}=await import('node:module');const require=createRequire(path.join(runtime,'_idara_loader.cjs'));return import(pathToFileURL(require.resolve('@oai/artifact-tool')).href);
});
const {defineLayoutSlot,fillLayoutSlot,addSlideNumber}=await import(pathToFileURL(path.join(skill,'container_tools/native_layout_slots.mjs')).href);
const {makeSpeakerNotesParagraphs,finalizePresentation}=await import(pathToFileURL(path.join(skill,'container_tools/artifact_tool_utils.mjs')).href);
const dir=process.env.IDARA_SLIDES_BUILD_DIR?path.resolve(process.env.IDARA_SLIDES_BUILD_DIR):path.join(root,'work/younes-slides');await fs.mkdir(dir,{recursive:true});
const outputDir=process.env.IDARA_SLIDES_OUTPUT_DIR?path.resolve(process.env.IDARA_SLIDES_OUTPUT_DIR):path.join(root,'outputs');await fs.mkdir(outputDir,{recursive:true});
const out=path.join(outputDir,'Idara_RDV_Younes_Shoul.pptx');
const C={navy:'#0F2744',green:'#087F5B',gold:'#C69C52',white:'#FFFFFF',bg:'#F5F7FA',muted:'#597083',line:'#B9C9CF'};const font='Arial';
const pres=Presentation.create({slideSize:{width:1280,height:720}});
const master=pres.masters.add('Idara corps');
addSlideNumber(master,{position:{left:1187,top:673,width:40,height:22},style:{fontFamily:font,fontSize:'10pt',color:C.muted}});
const layout=pres.layouts.add('Titre et contenu');layout.setParentLayoutId(master.id);
const titleSlot=defineLayoutSlot(layout,{name:'Title',type:'title',index:0,position:{left:64,top:40,width:1152,height:82},style:{fontFamily:font,fontSize:'32pt',bold:true,color:C.navy}});
const subSlot=defineLayoutSlot(layout,{name:'Subtitle',type:'subtitle',index:1,position:{left:66,top:138,width:1140,height:58},style:{fontFamily:font,fontSize:'17pt',color:C.green}});
function txt(s,text,x,y,w,h,size=20,color=C.navy,bold=false,name='Content'){
 const a=s.shapes.add({name,geometry:'textbox',position:{left:x,top:y,width:w,height:h},fill:'none',line:{style:'solid',fill:'none',width:0}});a.text=text;a.text.style={fontFamily:font,fontSize:`${size}pt`,color,bold,insets:0,verticalAlignment:'top'};return a;
}
function box(s,text,x,y,w,h,{fill=C.white,stroke=C.line,size=20,color=C.navy,geometry='rect',bold=false,name='Diagram label'}={}){
 const a=s.shapes.add({name,geometry,position:{left:x,top:y,width:w,height:h},fill,line:{style:'solid',fill:stroke,width:stroke==='none'?0:1.5}});a.text=text;a.text.style={fontFamily:font,fontSize:`${size}pt`,color,bold,insets:8,alignment:'center',verticalAlignment:'middle'};return a;
}
function connect(s,a,b,{from='right',to='left',arrow=true,dashed=false,kind='straight',color=C.green}={}){
 return s.shapes.connect(a,b,{kind,fromSide:from,toSide:to,line:{style:dashed?'dashed':'solid',fill:color,width:1.5},...(arrow?{tail:{type:'arrow',width:'med',length:'med'}}:{})});
}
function rule(s,x,y,w,color=C.gold){return s.shapes.add({geometry:'rect',position:{left:x,top:y,width:w,height:2},fill:color,line:{style:'solid',fill:'none',width:0}});}
async function image(s,file,x,y,w,h){const p=path.join(root,'docs/captures',file),b=await fs.readFile(p);s.images.add({name:`Capture réelle ${file}`,blob:b.buffer.slice(b.byteOffset,b.byteOffset+b.byteLength),contentType:'image/png',alt:'Capture réelle de l’application en aperçu web, données fictives',fit:'contain',position:{left:x,top:y,width:w,height:h}});}
const times=['00:00–00:30','00:30–01:05','01:05–01:35','01:35–02:10','02:10–02:50','02:50–03:30','03:30–04:05','04:05–04:50','04:50–05:35','05:35–06:30','06:30–07:15','07:15–08:00','08:00–08:45','08:45–09:30','09:30–10:00'];
function notes(s,index,cues,sources){s.speakerNotes.text=makeSpeakerNotesParagraphs({cues:[`Durée conseillée : ${times[index-1]}.`,...cues],sources});}
function body(title,sub){const s=pres.slides.add({layoutId:layout.id});s.background.fill=C.bg;fillLayoutSlot(s,titleSlot,title);fillLayoutSlot(s,subSlot,sub);return s;}
function actor(s,x,y,label){
 const head=box(s,'',x-15,y-66,30,30,{geometry:'ellipse',fill:'none',stroke:C.navy});
 const torso=s.shapes.add({geometry:'rect',position:{left:x-1,top:y-34,width:2,height:58},fill:C.navy,line:{style:'solid',fill:'none',width:0}});
 rule(s,x-25,y-14,50,C.navy);
 const leg1=box(s,'',x-22,y+52,1,1,{fill:'none',stroke:'none'}),leg2=box(s,'',x+22,y+52,1,1,{fill:'none',stroke:'none'});
 connect(s,torso,leg1,{from:'bottom',to:'top',arrow:false,color:C.navy});connect(s,torso,leg2,{from:'bottom',to:'top',arrow:false,color:C.navy});
 txt(s,label,x-80,y+70,160,55,18,C.navy,true);return torso;
}
let s=pres.slides.add();s.background.fill=C.navy;
txt(s,'Université Mohammed Premier',64,43,830,44,21,C.white);
txt(s,'Faculté des Sciences d’Oujda',64,86,830,40,18,'#D0E0E2');
txt(s,'Idara RDV',64,183,810,98,52,C.white,true,'Title');
txt(s,'Application mobile de prise de\nrendez-vous administratif',67,297,760,100,25,C.white,false,'Subtitle');
rule(s,67,425,108);
txt(s,'Réalisé par : Younes Shoul',67,458,780,48,25,C.gold,true);
txt(s,'Encadré par : Pr. Aissa KERKOUR EL MIAD',67,535,790,52,18,C.white);
txt(s,'Année universitaire 2026–2027',67,617,780,40,18,'#D0E0E2');
await image(s,'02-accueil.png',947,35,300,650);
notes(s,1,['Présenter le sujet 35 et le prototype indépendant.','Déclarer l’assistance Codex et rappeler que les administrations et personnes sont fictives. La mention du nom de l’étudiant ne réattribue pas les commits IA.'],['Informations de l’étudiant fournies par le demandeur','docs/SUJET_ET_CONFORMITE.md','docs/captures/02-accueil.png']);
s=body('Contexte et problématique','Obtenir un créneau peut ajouter un déplacement à la démarche');
txt(s,'Le besoin',64,235,440,50,26,C.green,true,'Panel heading');
txt(s,'Connaître une disponibilité\nChoisir une heure adaptée\nConserver une confirmation claire',64,322,510,185,23);
const c1=box(s,'Citoyen',660,260,215,90,{fill:C.navy,color:C.white,stroke:'none',size:24});
const c2=box(s,'Accueil\nadministratif',980,260,215,90,{fill:C.navy,color:C.white,stroke:'none',size:22});connect(s,c1,c2);
txt(s,'Réserver avant le déplacement',655,440,560,95,26,C.green,true);
notes(s,2,['Expliquer le déplacement préalable et la difficulté de trouver une plage adaptée.','La solution organise le rendez-vous ; elle ne remplace pas la procédure administrative.'],['docs/ANALYSE_DES_BESOINS.md']);
s=body('Objectifs du projet','Une réservation cohérente et un accueil vérifiable');
for(const [i,label,detail]of [[1,'Simplifier le parcours','Services, recherche et calendrier'],[2,'Protéger la réservation','Capacité et absence de conflit personnel'],[3,'Faciliter l’accueil','Confirmation QR et validation unique'],[4,'Présenter hors ligne','DEMO persistant sans compte cloud']]){
 txt(s,String(i).padStart(2,'0'),65,225+(i-1)*99,90,60,30,C.green,true);txt(s,label,180,226+(i-1)*99,460,48,24,C.navy,true,'Panel heading');txt(s,detail,685,232+(i-1)*99,520,55,20);
}
notes(s,3,['Présenter les objectifs fonctionnels avant les bibliothèques.','Le mode de démonstration rend le projet présentable sans identifiants externes.'],['docs/CAHIER_DES_CHARGES.md','docs/USER_STORIES.md']);
s=body('Solution proposée','Un parcours citoyen, puis un contrôle dans l’espace agent');
await image(s,'03-services.png',65,215,222,440);await image(s,'05-confirmation.png',322,215,222,440);
const f1=box(s,'Choisir un service et un créneau',650,237,540,75,{fill:C.navy,color:C.white,stroke:'none',size:22});
const f2=box(s,'Enregistrer la réservation et son QR',650,356,540,75,{fill:C.green,color:C.white,stroke:'none',size:22});
const f3=box(s,'Vérifier puis valider la présence',650,475,540,75,{fill:C.navy,color:C.white,stroke:'none',size:22});connect(s,f1,f2,{from:'bottom',to:'top'});connect(s,f2,f3,{from:'bottom',to:'top'});
txt(s,'SQLite en DEMO, Firebase en mode connecté',650,588,545,60,18,C.muted);
notes(s,4,['Expliquer le parcours à partir des captures réelles, sans lire tous les champs.','Les deux sources de données sont sélectionnées explicitement au démarrage et restent séparées.'],['lib/main.dart','docs/captures/03-services.png','docs/captures/05-confirmation.png']);
s=body('Acteurs et fonctionnalités','Le rôle détermine les opérations autorisées');
txt(s,'Citoyen',65,239,530,50,27,C.green,true,'Panel heading');rule(s,65,307,520,C.line);
txt(s,'Rechercher un service\nRéserver et consulter son QR\nAnnuler ou déplacer à temps\nGérer son profil et ses préférences',65,351,535,230,23);
txt(s,'Agent attribué',690,239,530,50,27,C.green,true,'Panel heading');rule(s,690,307,520,C.line);
txt(s,'Consulter planning et statistiques\nGérer services et créneaux\nVérifier les références QR\nValider la présence une seule fois',690,351,520,230,23);
notes(s,5,['Décrire les deux rôles et le périmètre administratif de l’agent.','Un citoyen ne peut pas s’attribuer le rôle agent depuis le formulaire d’inscription.'],['lib/domain/entities/entities.dart','lib/core/router/router.dart','firestore.rules']);
s=body('Diagramme de cas d’utilisation UML','Les acteurs poursuivent des objectifs dans la frontière du système');
box(s,'',190,214,900,408,{fill:'none',stroke:C.line});txt(s,'Idara RDV',213,225,500,35,18,C.navy,true);
const citizen=actor(s,92,389,'Citoyen'),agent=actor(s,1180,389,'Agent');
for(const [y,label]of [[278,'Consulter les services'],[367,'Réserver un créneau'],[456,'Annuler ou déplacer']]){const u=box(s,label,235,y,325,65,{geometry:'ellipse',size:18,stroke:C.green});connect(s,citizen,u,{arrow:false,color:C.line});}
const g1=box(s,'Gérer les disponibilités',677,278,345,65,{geometry:'ellipse',size:18,stroke:C.green});
const g2=box(s,'Vérifier une référence QR',677,367,345,65,{geometry:'ellipse',size:18,stroke:C.green});
const g3=box(s,'Valider la présence',677,456,345,65,{geometry:'ellipse',size:18,stroke:C.green});
for(const g of [g1,g2,g3])connect(s,agent,g,{from:'left',to:'right',arrow:false,color:C.line});
const control=box(s,'Contrôler administration, date et statut',463,551,550,51,{geometry:'ellipse',size:17,stroke:C.green});
connect(s,g2,control,{from:'right',to:'right',dashed:true,kind:'elbow'});connect(s,g3,control,{from:'bottom',to:'top',dashed:true});
txt(s,'« include »',888,527,150,28,13,C.muted);
notes(s,6,['Montrer les acteurs, les ovales et la frontière du système.','Les relations include rappellent les contrôles partagés par la vérification et la validation. Le diagramme synthétise les cas détaillés dans les sources UML.'],['docs/uml/use_cases.puml','docs/CAS_UTILISATION.md']);
s=body('Technologies utilisées','Un outil choisi pour chaque responsabilité');
for(const [x,title,big,detail]of [[65,'Application','Flutter / Dart 3','Interface Material 3'],[365,'État et navigation','Riverpod\ngo_router','Providers et routes'],[665,'Persistance','SQLite\nFirebase','Local ou connecté'],[965,'Téléphone','QR / caméra\nRappels locaux','Plugins spécialisés']]){
 txt(s,title,x,241,260,45,20,C.green,true,'Panel heading');rule(s,x,307,250,C.line);txt(s,big,x,354,260,140,25,C.navy,true);txt(s,detail,x,535,260,88,18,C.muted);
}
notes(s,7,['Citer qr_flutter, mobile_scanner, table_calendar, intl et flutter_local_notifications comme plugins adaptés.','Distinguer Firebase Auth et Firestore. Pour migrer, conserver Flutter 3.44.0/Dart 3.12.0 et le lockfile. Windows est le poste de développement, Android la cible.'],['pubspec.yaml','pubspec.lock','docs/DEPENDANCES.md','INSTALLATION/INSTALLATION_WINDOWS.md']);
s=body('Architecture : Data / Domain / Presentation','Les écrans dépendent d’un contrat commun de repository');
const p=box(s,'Presentation\nÉcrans et providers',65,246,320,120,{fill:C.navy,color:C.white,stroke:'none',size:24});
const d=box(s,'Domain\nEntités et règles',480,246,320,120,{fill:C.green,color:C.white,stroke:'none',size:24});
const data=box(s,'Data\nAccès aux données',895,246,320,120,{fill:C.navy,color:C.white,stroke:'none',size:24});
connect(s,p,d);connect(s,data,d,{from:'left',to:'right'});
txt(s,'AppRepository',480,417,360,50,25,C.green,true,'Panel heading');txt(s,'BookingPolicy contrôle le métier',480,483,360,100,19);
txt(s,'Widgets\nSession et chargement',65,423,320,120,21);
txt(s,'LocalRepository : SQLite\nFirebaseRepository : cloud',895,423,320,120,19);
txt(s,'main.dart choisit et injecte une seule implémentation au démarrage',65,612,1150,50,21,C.navy,true);
notes(s,8,['Suivre la dépendance Presentation vers Domain, puis Data vers le même contrat.','Les adaptateurs réalisent le contrat ; les écrans ne contiennent aucune requête SQL ou Firestore. La composition se fait dans main.dart.'],['lib/domain/repositories/app_repository.dart','lib/domain/usecases/booking_policy.dart','lib/data/repositories','lib/main.dart']);
s=body('Modélisation de la base de données','Les identifiants relient les collections Firestore');
const users=box(s,'users\nRôle et administration',65,245,255,97,{size:19});
const admins=box(s,'administrations\nAdresse et horaires',410,218,310,97,{size:19});
const cats=box(s,'categories\nClassement des services',925,218,290,97,{size:19});
const services=box(s,'services\nDescription et pièces',778,367,286,97,{size:19});
const slots=box(s,'time_slots\nHeure, capacité, compteur',780,535,285,98,{size:18});
const appts=box(s,'appointments\nCitoyen, créneau, statut, QR',357,399,330,120,{fill:C.green,color:C.white,stroke:'none',size:20});
const notifs=box(s,'notifications\nÉvénements du citoyen',65,535,260,98,{size:18});
connect(s,users,appts,{from:'bottom',to:'left',kind:'elbow'});connect(s,users,notifs,{from:'bottom',to:'top'});connect(s,admins,services,{from:'bottom',to:'top',kind:'elbow'});connect(s,cats,services,{from:'bottom',to:'top'});connect(s,services,slots,{from:'bottom',to:'top'});connect(s,slots,appts,{from:'left',to:'right',kind:'elbow'});
txt(s,'Compléments techniques : verrou personnel occupied et index unique qr_refs',65,661,1100,30,14,C.muted);
notes(s,9,['Présenter les sept collections principales et les relations par identifiant.','Décrire les dates UTC, la conversion Africa/Casablanca et les index composites. Dans SQLite, une table de documents sérialisés conserve le même modèle logique.'],['docs/BASE_DE_DONNEES.md','lib/data/models/codec.dart','firestore.indexes.json']);
s=body('Parcours de réservation citoyen','Choisir, vérifier puis confirmer');
for(const [x,title,file]of [[75,'1  Service','03-services.png'],[475,'2  Date et heure','04-calendrier.png'],[875,'3  Confirmation','05-confirmation.png']]){txt(s,title,x,208,330,40,21,C.green,true,'Panel heading');await image(s,file,x,257,282,392);}
notes(s,10,['Suivre Acte de naissance et Maison citoyenne Al Amal sur les captures.','Souligner que le calendrier affiche les places puis que la transaction recontrôle la disponibilité. La référence n’est obtenue qu’après confirmation.'],['docs/captures/03-services.png','docs/captures/04-calendrier.png','docs/captures/05-confirmation.png','lib/presentation/screens/citizen/booking_screen.dart']);
s=body('Confirmation et QR code','Une référence opaque, sans donnée personnelle');
await image(s,'05-confirmation.png',65,210,273,442);
txt(s,'32 caractères',480,232,700,80,42,C.green,true);
txt(s,'192 bits aléatoires',484,327,700,55,22,C.muted);
for(const [y,title,detail]of [[423,'Renouvelé au déplacement','L’ancienne référence devient invalide'],[527,'Validation unique','L’agent confirme le passage à Effectué']]){txt(s,title,484,y,700,45,24,C.navy,true,'Panel heading');txt(s,detail,484,y+53,700,55,20);}
notes(s,11,['Le QR contient une référence, pas un nom ou une CIN.','Expliquer que le QR est une preuve à rechercher après authentification de l’agent et que le statut est relu au moment de la validation.'],['lib/core/utils/clock.dart','lib/data/repositories/local_repository.dart','docs/captures/05-confirmation.png']);
s=body('Espace agent administratif','Un périmètre attribué et des chiffres calculés');
await image(s,'06-agent.png',65,222,250,418);await image(s,'08-presence-validee.png',360,222,250,418);
txt(s,'Planning et statistiques',702,242,510,53,25,C.green,true,'Panel heading');txt(s,'Compter les réservations de son administration',702,309,510,90,21);
txt(s,'Gestion opérationnelle',702,438,510,53,25,C.green,true,'Panel heading');txt(s,'Services et créneaux attribués\nVérification puis validation QR',702,507,510,120,21);
notes(s,12,['Montrer les captures réelles du tableau agent et d’une présence enregistrée.','Les statistiques reposent sur les données disponibles. Le contrôle web a utilisé une référence collée et l’horloge pédagogique DEMO ; le scan Android reste à tester physiquement.'],['docs/captures/06-agent.png','docs/captures/08-presence-validee.png','lib/presentation/screens/agent/agent_screens.dart']);
s=body('Sécurité et gestion des réservations','Le serveur et le repository répètent les contrôles métier');
const guards=[];for(const [i,label]of ['Rôle','Administration','Date et heure','Statut'].entries())guards.push(box(s,label,65+i*300,231,250,77,{fill:i===3?C.green:C.navy,color:C.white,stroke:'none',size:22}));for(let i=0;i<3;i++)connect(s,guards[i],guards[i+1]);
txt(s,'Cohérence des écritures',65,383,560,50,25,C.green,true,'Panel heading');txt(s,'Capacité et verrou personnel\nAnnulation : libérer la place\nDéplacement atomique',65,459,565,175,22);
txt(s,'Accès et confidentialité',705,383,500,50,25,C.green,true,'Panel heading');txt(s,'Rôle agent attribué hors mobile\nRendez-vous privés par citoyen\nDonnées fictives uniquement',705,459,505,175,22);
notes(s,13,['Présenter la règle des deux heures pour annuler ou déplacer.','Les règles Firestore vérifient avec getAfter la cohérence entre rendez-vous, compteur, verrou et index QR. L’interface seule ne suffit pas à protéger les données.'],['firestore.rules','lib/domain/usecases/booking_policy.dart','firebase/test/rules.test.mjs']);
s=body('Tests et résultats réels','Résultats existants vérifiés dans leurs journaux');
txt(s,'24',65,220,400,145,78,C.green,true);txt(s,'tests Flutter réussis',65,370,560,50,26,C.navy,true);
txt(s,'13',705,220,400,145,78,C.green,true);txt(s,'tests Firestore réussis',705,370,530,50,26,C.navy,true);
txt(s,'SQLite, widgets et persistance\nFormulaires, navigation et RTL',65,451,555,120,20);
txt(s,'Permissions et cohérence atomique\nConcurrence : six demandes, deux places',705,451,510,120,20);
rule(s,65,590,1145,C.gold);txt(s,'À effectuer sur le PC Windows : APK et tests sur appareil Android',65,615,1145,52,21,C.navy,true);
notes(s,14,['Citer les 24 tests Flutter et les 13 tests Firestore comme résultats historiques de la session de développement, vérifiés dans les journaux.','Ne pas les présenter comme des essais Windows. La compilation APK a échoué faute de disque sur le poste initial ; aucun essai caméra ou rappels Android n’est revendiqué.'],['docs/preuves/flutter-test.log : 24 tests réussis','docs/preuves/firestore-rules-test.log : 13 tests, 0 échec','docs/preuves/build-apk.log','docs/RESULTATS_TESTS.md']);
s=body('Limites, perspectives et conclusion','La validation matérielle complète reste à réaliser');
txt(s,'À réaliser sur Windows',65,232,565,50,25,C.green,true,'Panel heading');txt(s,'Compiler et installer l’APK\nTester caméra et rappels\nValider Firebase sur Android',65,318,555,170,22);
txt(s,'Perspectives',705,232,510,50,25,C.green,true,'Panel heading');txt(s,'Durées de créneaux variables\nAudit des opérations\nTests matériels plus étendus',705,318,510,170,22);
rule(s,65,548,1145,C.gold);txt(s,'Codex a assisté le développement',65,580,1140,48,24,C.navy,true);txt(s,'Younes doit relire, exécuter, modifier et expliquer le code',65,634,1140,38,19,C.muted);
notes(s,15,['Conclure en distinguant le prototype démontré et les contrôles Android qui restent à accomplir.','Déclarer l’usage de Codex. Les commits IA ne remplacent pas les contributions humaines exigées par le professeur. Présenter uniquement les contributions et essais réellement réalisés.'],['PRESENTATION/GUIDE_SOUTENANCE_YOUNES.md','PROGRESS.md','docs/COMMITS_ET_CONTRIBUTIONS.md']);
for(let i=0;i<pres.slides.items.length;i++){
 const png=await pres.export({slide:pres.slides.items[i],format:'png',scale:1});await fs.writeFile(path.join(dir,`slide-${String(i+1).padStart(2,'0')}.png`),new Uint8Array(await png.arrayBuffer()));
}
const candidate=path.join(dir,'candidate.pptx');await(await PresentationFile.exportPptx(pres)).save(candidate);
const receipt=await finalizePresentation({workspaceDir:root,candidatePath:candidate,finalPath:out,explicitTotalSlideCount:15,pythonExecutable:python,integrityValidatorPath:path.join(skill,'container_tools/inspect_presentation_package_integrity.py'),layoutValidatorPath:path.join(skill,'container_tools/inspect_presentation_layout_geometry.py'),layoutArgs:['--expected-slide-size-emu','12192000,6858000','--validate-bullet-geometry'],fontPolicy:{basis:'design',families:[font]},verifyArtifactToolImport:true,receiptPath:path.join(dir,'validation.json')});
console.log(JSON.stringify(receipt));
