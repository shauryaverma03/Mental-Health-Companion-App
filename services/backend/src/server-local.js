// Disposable local simulator server. Never connects to a production Firebase API.
import {initializeApp} from 'firebase-admin/app';
import {getAuth} from 'firebase-admin/auth';
import {getFirestore} from 'firebase-admin/firestore';
import express from 'express';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
import {createApp} from './app.js';
import {FirestoreStore} from './store.js';
import {policyHtml} from './policy.js';
if(process.env.NODE_ENV==='production'||process.env.FIREBASE_AUTH_EMULATOR_HOST!=='127.0.0.1:9098'||process.env.FIRESTORE_EMULATOR_HOST!=='127.0.0.1:8085')throw Error('Local simulator server requires the exact loopback emulator endpoints.');
initializeApp({projectId:'saathi-9c122'});
const config={projectId:'saathi-9c122',developer:'Saathi local simulator',supportEmail:'local-test@example.invalid',privacyApproved:true,aiApproved:true,communityApproved:true,moderatorUids:['local-moderator'],firebaseWeb:null};
const store=new FirestoreStore(getFirestore());
for(const [uid,email] of [['local-moderator','moderator@saathi.local'],['local-community-demo','community@saathi.local']]){
 try{await getAuth().createUser({uid,email,password:'SaathiLocal123!'});}catch(e){if(e.code!=='auth/uid-already-exists'&&e.code!=='auth/email-already-exists')throw e;}
}
await store.user('local-community-demo').set({consent:{version:'2026-12-12',terms:true,ai:false}});
await getFirestore().collection('saathiPosts').doc('local-welcome-post').set({userId:'local-community-demo',message:'LOCAL DEMO: Welcome to the Saathi simulator. You can test reporting and blocking on this sample post.',timestamp:Date.now(),status:'approved'});
const app=createApp({auth:getAuth(),store,config,generate:async()=> '[LOCAL TEST RESPONSE — no AI provider called] Thanks for sharing. This reply lets you test sending, saving, reporting and deleting chat messages. It is not an AI or healthcare response.'});
const dir=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../public');
app.get('/privacy',(_,res)=>res.type('html').send(policyHtml({...config,privacyApproved:false})));
app.get('/terms',(_,res)=>res.type('html').send(policyHtml({...config,privacyApproved:false},true)));
app.use(express.static(dir));
app.listen(3002,'127.0.0.1',()=>console.log('Local Saathi test API: http://127.0.0.1:3002 (emulators only; no real AI).'));
