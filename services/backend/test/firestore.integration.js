import {test} from 'node:test';
import assert from 'node:assert/strict';
import {initializeApp} from 'firebase-admin/app';
import {getFirestore} from 'firebase-admin/firestore';
import {getAuth} from 'firebase-admin/auth';
import {FirestoreStore} from '../src/store.js';
import {createApp,VERSION} from '../src/app.js';
const projectId='demo-saathi-security';
if(!/^127\.0\.0\.1:\d+$/.test(process.env.FIRESTORE_EMULATOR_HOST||'')||!/^127\.0\.0\.1:\d+$/.test(process.env.FIREBASE_AUTH_EMULATOR_HOST||''))throw Error('These tests require localhost emulators. Production is never used.');
initializeApp({projectId});const db=getFirestore(),auth=getAuth(),store=new FirestoreStore(db);
test('real emulator tokens, owner isolation, moderation, blocks, deletion and write barrier',async t=>{
 const server=createApp({auth,store,generate:async()=> 'Synthetic safe response',config:{projectId,aiApproved:true,communityApproved:true,moderatorUids:['moderator']}}).listen(0,'127.0.0.1');await new Promise(r=>server.once('listening',r));t.after(()=>new Promise(r=>server.close(r)));
 async function login(uid){await auth.createUser({uid,email:`${uid}@example.test`,password:'Synthetic-test-only-123!'});const custom=await auth.createCustomToken(uid);const r=await fetch(`http://${process.env.FIREBASE_AUTH_EMULATOR_HOST}/identitytoolkit.googleapis.com/v1/accounts:signInWithCustomToken?key=fake`,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({token:custom,returnSecureToken:true})});const d=await r.json();assert.ok(d.idToken);return d.idToken;}
 const alice=await login('alice'),bob=await login('bob'),moderator=await login('moderator');
 async function request(path,token,body){return fetch(`http://127.0.0.1:${server.address().port}/api/v1${path}`,{method:body?'POST':'GET',headers:{...(token?{Authorization:`Bearer ${token}`} : {}),'Content-Type':'application/json'},body:body?JSON.stringify(body):undefined});}
 assert.equal((await request('/account',null)).status,401);
 for(const token of[alice,bob])assert.equal((await request('/account/consent',token,{version:VERSION,terms:true,ai:true})).status,200);
 assert.equal((await request('/chat/get/alice/2026-12-12',bob)).status,403);
 const chat=await request('/chat/add',alice,{userId:'alice',message:'Synthetic Alice message'});assert.equal(chat.status,201);const chatBody=await chat.json();
 const date=new Date().toISOString().slice(0,10);
 assert.equal((await (await request(`/chat/get/alice/${date}`,alice)).json()).length,2);
 assert.equal((await (await request(`/chat/get/bob/${date}`,bob)).json()).length,0);
 assert.equal((await request('/reports',bob,{type:'ai',contentId:chatBody.botMessageId,reason:'unsafe'})).status,404);
 assert.equal((await request('/reports',alice,{type:'ai',contentId:chatBody.botMessageId,reason:'unsafe'})).status,201);
 const post=await (await request('/community/create',alice,{userId:'alice',message:'Synthetic community post'})).json();
 assert.equal((await (await request('/community/get',bob)).json()).length,0);
 assert.equal((await request('/moderation/content',bob,{type:'post',contentId:post.id,action:'approve',note:'reviewed'})).status,403);
 assert.equal((await request('/moderation/content',moderator,{type:'post',contentId:post.id,action:'approve',note:'reviewed synthetic fixture'})).status,200);
 const visible=await (await request('/community/get',bob)).json();assert.equal(visible.length,1);assert.equal(visible[0].moderationNote,undefined);assert.equal(visible[0].moderator,undefined);
 const comment=await request('/community/addComment/bob',bob,{userId:'bob',postId:post.id,comment:'Synthetic comment'});assert.equal(comment.status,201);
 assert.equal((await request('/blocks',bob,{targetUserId:'alice',blocked:true})).status,200);
 assert.equal((await (await request('/community/get',bob)).json()).length,0);
 const queue=await (await request('/moderation/reports',moderator)).json();
 const aiReport=queue.reports.find(r=>r.type==='ai');assert.equal(aiReport.contentSnapshot,'Synthetic safe response');
 assert.equal((await request('/moderation/review',moderator,{reportId:aiReport.id,action:'remove',note:'synthetic report reviewed'})).status,200);
 const redacted=await (await request(`/chat/get/alice/${date}`,alice)).json();assert.ok(redacted.some(m=>m.redacted===true));
 // Firestore client requests cannot bypass the server (no token and signed-in token).
 const firestoreUrl=`http://${process.env.FIRESTORE_EMULATOR_HOST}/v1/projects/${projectId}/databases/(default)/documents/saathiUsers/alice`;
 assert.equal((await fetch(firestoreUrl)).status,403);
 assert.equal((await fetch(firestoreUrl,{headers:{Authorization:`Bearer ${bob}`}})).status,403);
 // Partial deletion remains retryable with a live identity.
 let failed=false;const failingAuth={deleteUser:async()=>{throw Error('synthetic outage');}};
 try{await store.deleteAccount('alice',failingAuth);}catch{failed=true;}assert.equal(failed,true);
 assert.equal((await request('/chat/add',alice,{userId:'alice',message:'must not persist'})).status,409);
 assert.equal((await request('/account/delete',alice,{confirmation:'DELETE'})).status,200);
 await assert.rejects(auth.getUser('alice'));
 assert.equal((await db.collection('saathiPosts').where('userId','==','alice').get()).size,0);
 assert.equal((await db.collection('saathiComments').where('postAuthorId','==','alice').get()).size,0);
 assert.equal((await db.collection('saathiReports').where('subjectUserId','==','alice').get()).size,0);
 assert.equal((await store.user('alice').get()).exists,false);
 assert.equal((await store.tombstone('alice').get()).exists,true);
 await assert.rejects(store.consent('alice',{version:VERSION,terms:true,ai:true}));
 // Disabled users' otherwise valid tokens are rejected by Firebase Admin.
 await auth.updateUser('bob',{disabled:true});assert.equal((await request('/account',bob)).status,401);
 console.log('Synthetic emulator integration passed; no production account or private history accessed.');
});
