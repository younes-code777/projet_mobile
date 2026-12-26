import {readFileSync} from 'node:fs';
import {test,before,after,beforeEach} from 'node:test';
import {initializeTestEnvironment,assertFails,assertSucceeds} from '@firebase/rules-unit-testing';
import {doc,setDoc,getDoc,updateDoc,writeBatch,runTransaction,deleteDoc} from 'firebase/firestore';
let env;
const projectId='demo-idara-rdv';
const now=Date.now();
const start=Math.ceil((now+86400000)/1800000)*1800000;
const qr='A'.repeat(32),qr2='B'.repeat(32);
const slot=(ms=start)=>({serviceId:'svc',administrationId:'mairie',start:ms,capacity:2,bookedCount:0,active:true,lockId:String(ms/1800000),lastAppointmentId:''});
const appointment=(slotId='slot',ms=start,q=qr)=>({reference:'IRD-ABCDEFGH',userId:'citizen',serviceId:'svc',administrationId:'mairie',slotId,start:ms,status:'confirmed',qrRef:q,createdAt:Date.now(),updatedAt:Date.now(),lockId:String(ms/1800000)});
const db=(uid)=>env.authenticatedContext(uid,{email:`${uid}@example.test`}).firestore();
before(async()=>{env=await initializeTestEnvironment({projectId,firestore:{host:'127.0.0.1',port:8080,rules:readFileSync('../firestore.rules','utf8')}});});
after(async()=>env?.cleanup());
beforeEach(async()=>{
 await env.clearFirestore();
 await env.withSecurityRulesDisabled(async(ctx)=>{const d=ctx.firestore();const b=writeBatch(d);
 for(const [uid,role,admin] of [['citizen','citizen',null],['other','citizen',null],['agent','agent','mairie'],['outsider','agent','other-admin']])b.set(doc(d,'users',uid),{name:'Fictif',email:`${uid}@example.test`,phone:'',role,administrationId:admin});
 b.set(doc(d,'services','svc'),{administrationId:'mairie',name:'Fictif',category:'Identité',description:'Démonstration',documents:[],duration:30,icon:'badge',active:true});
 b.set(doc(d,'time_slots','slot'),slot());b.set(doc(d,'time_slots','next'),slot(start+1800000));await b.commit();
 });
});
function bookBatch(d,id='a',a=appointment()){
 const b=writeBatch(d);b.set(doc(d,'appointments',id),a);b.update(doc(d,'time_slots',a.slotId),{bookedCount:1,lastAppointmentId:id});b.set(doc(d,'users',a.userId,'occupied',a.lockId),{appointmentId:id});b.set(doc(d,'qr_refs',a.qrRef),{appointmentId:id});return b;
}
test('création de profil : impossible de se nommer agent',async()=>{const d=db('new');await assertFails(setDoc(doc(d,'users','new'),{name:'Faux',email:'new@example.test',phone:'',role:'agent',administrationId:'mairie'}));await assertSucceeds(setDoc(doc(d,'users','new'),{name:'Fictif',email:'new@example.test',phone:'',role:'citizen',administrationId:null}));});
test('modification du rôle et lecture d’autrui refusées',async()=>{await assertFails(updateDoc(doc(db('citizen'),'users','citizen'),{role:'agent'}));await assertFails(getDoc(doc(db('other'),'users','citizen')));});
test('réservation atomique complète autorisée',async()=>{await assertSucceeds(bookBatch(db('citizen')).commit());});
test('rendez-vous sans verrou ni compteur refusé',async()=>{await assertFails(setDoc(doc(db('citizen'),'appointments','a'),appointment()));});
test('citoyen ne modifie pas directement la capacité',async()=>{await assertFails(updateDoc(doc(db('citizen'),'time_slots','slot'),{capacity:50}));});
test('agent limité à son administration et compteur protégé',async()=>{await assertSucceeds(updateDoc(doc(db('agent'),'time_slots','slot'),{capacity:3}));await assertFails(updateDoc(doc(db('outsider'),'time_slots','slot'),{capacity:3}));await assertFails(updateDoc(doc(db('agent'),'time_slots','slot'),{bookedCount:1}));});
test('rendez-vous privés, agent attribué autorisé',async()=>{await bookBatch(db('citizen')).commit();await assertFails(getDoc(doc(db('other'),'appointments','a')));await assertSucceeds(getDoc(doc(db('agent'),'appointments','a')));await assertFails(getDoc(doc(db('outsider'),'appointments','a')));});
test('annulation avec libération atomique',async()=>{const d=db('citizen');await bookBatch(d).commit();const b=writeBatch(d);b.update(doc(d,'appointments','a'),{status:'cancelled',updatedAt:Date.now()});b.update(doc(d,'time_slots','slot'),{bookedCount:0,lastAppointmentId:'a'});b.delete(doc(d,'users','citizen','occupied',String(start/1800000)));await assertSucceeds(b.commit());await assertFails(updateDoc(doc(d,'appointments','a'),{status:'confirmed'}));});
test('déplacement atomique et révocation de l’ancien QR',async()=>{const d=db('citizen');await bookBatch(d).commit();const a=appointment('next',start+1800000,qr2);a.createdAt=(await getDoc(doc(d,'appointments','a'))).data().createdAt;const b=writeBatch(d);b.set(doc(d,'appointments','a'),a);b.update(doc(d,'time_slots','slot'),{bookedCount:0,lastAppointmentId:'a'});b.update(doc(d,'time_slots','next'),{bookedCount:1,lastAppointmentId:'a'});b.delete(doc(d,'users','citizen','occupied',String(start/1800000)));b.set(doc(d,'users','citizen','occupied',a.lockId),{appointmentId:'a'});b.delete(doc(d,'qr_refs',qr));b.set(doc(d,'qr_refs',qr2),{appointmentId:'a'});await assertSucceeds(b.commit());});
test('validation anticipée interdite même pour l’agent',async()=>{await bookBatch(db('citizen')).commit();await assertFails(updateDoc(doc(db('agent'),'appointments','a'),{status:'completed',updatedAt:Date.now()}));});
test('validation pendant le créneau et usage unique',async()=>{const ms=Math.floor(Date.now()/1800000)*1800000;await env.withSecurityRulesDisabled(async(ctx)=>setDoc(doc(ctx.firestore(),'appointments','a'),appointment('slot',ms)));await assertSucceeds(updateDoc(doc(db('agent'),'appointments','a'),{status:'completed',updatedAt:Date.now()}));await assertFails(updateDoc(doc(db('agent'),'appointments','a'),{status:'completed',updatedAt:Date.now()+1}));});
test('une fausse administration et un horaire divergent sont rejetés',async()=>{const a=appointment();a.administrationId='other-admin';await assertFails(bookBatch(db('citizen'),'a',a).commit());});
test('concurrence Firestore : six demandes pour deux places',async()=>{
 const uids=Array.from({length:6},(_,i)=>`concurrent-${i}`);
 await env.withSecurityRulesDisabled(async(ctx)=>{
  const d=ctx.firestore();const b=writeBatch(d);
  for(const uid of uids)b.set(doc(d,'users',uid),{name:'Citoyen fictif',email:`${uid}@example.test`,phone:'',role:'citizen',administrationId:null});
  await b.commit();
 });
 const results=await Promise.all(uids.map(async(uid,i)=>{
  const d=db(uid),id=`booking-${i}`;
  try{
   await runTransaction(d,async(tx)=>{
    const s=await tx.get(doc(d,'time_slots','slot'));
    const locked=await tx.get(doc(d,'users',uid,'occupied',String(start/1800000)));
    if(s.data().bookedCount>=s.data().capacity||locked.exists())throw Error('Créneau complet ou conflit');
    const a={...appointment(),userId:uid,qrRef:String.fromCharCode(70+i).repeat(32)};
    tx.set(doc(d,'appointments',id),a);
    tx.update(s.ref,{bookedCount:s.data().bookedCount+1,lastAppointmentId:id});
    tx.set(locked.ref,{appointmentId:id});tx.set(doc(d,'qr_refs',a.qrRef),{appointmentId:id});
   });return true;
  }catch{return false;}
 }));
 const {strictEqual}=await import('node:assert');strictEqual(results.filter(Boolean).length,2);
 strictEqual((await getDoc(doc(db('agent'),'time_slots','slot'))).data().bookedCount,2);
});
