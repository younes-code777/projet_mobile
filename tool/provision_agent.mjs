// Droits Admin Firebase requis, jamais appelé depuis l’application.
import {createRequire} from 'node:module';
const require=createRequire(new URL('../firebase/package.json',import.meta.url));
const {initializeApp,applicationDefault}=require('firebase-admin/app');
const {getAuth}=require('firebase-admin/auth');
const {getFirestore}=require('firebase-admin/firestore');
const [uid,administrationId]=process.argv.slice(2);
if(!uid||!administrationId)throw Error('Usage: node tool/provision_agent.mjs UID ADMINISTRATION_ID');
initializeApp({credential:applicationDefault()});
const account=await getAuth().getUser(uid);const db=getFirestore();
await db.runTransaction(async tx=>{
 const admin=await tx.get(db.doc(`administrations/${administrationId}`));
 const profile=await tx.get(db.doc(`users/${uid}`));
 if(!admin.exists||!profile.exists)throw Error('Administration ou profil absent');
 tx.update(profile.ref,{role:'agent',administrationId});
});
console.log(`Rôle agent attribué à l’UID ${account.uid}, administration ${administrationId}.`);
