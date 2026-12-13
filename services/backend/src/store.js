import {createHash} from 'node:crypto';
import {ApiError} from './app.js';
const publicContent=d=>{const p=d.data();return {id:d.id,userId:p.userId,message:p.message,comment:p.comment,postId:p.postId,timestamp:p.timestamp,status:p.status};};
// All client access is denied by Firestore rules; only this verified server writes.
export class FirestoreStore {
 constructor(db){this.db=db;}
 tombstone(uid){return this.db.collection('saathiDeletedUsers').doc(createHash('sha256').update(uid).digest('hex'));}
 user(uid){return this.db.collection('saathiUsers').doc(uid);}
 async assertActive(uid){const p=await this.profile(uid);if(p.banned)throw new ApiError(403,'Community access has been restricted. Account deletion remains available.');if(p.deleting||(await this.tombstone(uid).get()).exists)throw new ApiError(409,'Account deletion is in progress. Retry deletion to finish.');}
 async profile(uid){const d=await this.user(uid).get();const p=d.data()||{};return {consent:p.consent||null,deleting:p.deleting===true,banned:p.banned===true,blocked:p.blocked||[]};}
 async mutation(uid,fn){return this.db.runTransaction(async tx=>{const ref=this.user(uid),snap=await tx.get(ref),dead=await tx.get(this.tombstone(uid)),p=snap.data()||{};if(p.deleting||dead.exists)throw new ApiError(409,'Account deletion is in progress.');return fn(tx,ref,p);});}
 async consent(uid,data){await this.mutation(uid,(tx,ref)=>tx.set(ref,{consent:data},{merge:true}));}
 async addChat(uid,message,reply,timestamp){const ref=this.user(uid).collection('chat'),a=ref.doc(),b=ref.doc();await this.mutation(uid,tx=>{tx.create(a,{sender:'User',message,timestamp});tx.create(b,{sender:'Pepo',message:reply,timestamp:timestamp+1});});return {userId:a.id,botId:b.id};}
 async history(uid,date){const start=Date.parse(`${date}T00:00:00Z`);const snap=await this.user(uid).collection('chat').where('timestamp','>=',start).where('timestamp','<',start+86400000).orderBy('timestamp').limit(200).get();return snap.docs.map(d=>({id:d.id,...d.data()}));}
 async createPost(uid,message,timestamp){const ref=this.db.collection('saathiPosts').doc();const post={userId:uid,message,timestamp,status:'pending'};await this.mutation(uid,tx=>tx.create(ref,post));return {id:ref.id,...post,comments:[]};}
 async feed(uid,own=false){const p=await this.profile(uid);const blocked=new Set(p.blocked);const snap=await this.db.collection('saathiPosts').where(own?'userId':'status','==',own?uid:'approved').limit(100).get();const docs=snap.docs.filter(d=>!blocked.has(d.data().userId)).sort((a,b)=>b.data().timestamp-a.data().timestamp).slice(0,20);return Promise.all(docs.map(async d=>{const comments=await this.db.collection('saathiComments').where('postId','==',d.id).limit(100).get();return {...publicContent(d),comments:comments.docs.filter(c=>c.data().status==='approved'&&!blocked.has(c.data().userId)).map(c=>publicContent(c)).sort((a,b)=>a.timestamp-b.timestamp).slice(-50)};}));}
 async comment(uid,postId,comment,timestamp){const post=this.db.collection('saathiPosts').doc(postId),ref=this.db.collection('saathiComments').doc();await this.mutation(uid,async(tx,_,p)=>{const snap=await tx.get(post);if(!snap.exists||snap.data().status!=='approved'||(p.blocked||[]).includes(snap.data().userId))throw new ApiError(404,'Post unavailable.');const dead=await tx.get(this.tombstone(snap.data().userId));if(dead.exists)throw new ApiError(404,'Post unavailable.');tx.create(ref,{userId:uid,postId,postAuthorId:snap.data().userId,comment,timestamp,status:'pending'});});return {id:ref.id,postId,userId:uid,comment,timestamp,status:'pending'};}
 async block(uid,target,blocked){await this.mutation(uid,(tx,ref,p)=>{const list=new Set(p.blocked||[]);if(blocked)list.add(target);else list.delete(target);if(list.size>500)throw new ApiError(400,'Block list limit reached.');tx.set(ref,{blocked:[...list]},{merge:true});});}
 async report(uid,data,timestamp){const ref=this.db.collection('saathiReports').doc();await this.mutation(uid,async tx=>{let content;
  if(data.type==='ai')content=this.user(uid).collection('chat').doc(data.contentId);
  else if(data.type==='user')content=this.user(data.contentId);
  else content=this.db.collection(data.type==='post'?'saathiPosts':'saathiComments').doc(data.contentId);
  const snap=await tx.get(content);if(!snap.exists||snap.data()?.deleting)throw new ApiError(404,'Content unavailable.');
  tx.create(ref,{...data,contentSnapshot:snap.data().message||snap.data().comment||null,reporterId:uid,subjectUserId:data.type==='ai'?uid:data.type==='user'?data.contentId:snap.data().userId,postAuthorId:snap.data().postAuthorId||null,timestamp,status:'pending'});
 });return {id:ref.id,status:'pending'};}
 async reports(){const result=await this.db.collection('saathiReports').where('status','==','pending').limit(50).get();const posts=await this.db.collection('saathiPosts').where('status','==','pending').limit(50).get();const comments=await this.db.collection('saathiComments').where('status','==','pending').limit(50).get();return {reports:result.docs.map(d=>({id:d.id,...d.data()})),pendingPosts:posts.docs.map(d=>({id:d.id,...d.data()})),pendingComments:comments.docs.map(d=>({id:d.id,...d.data()}))};}
 async moderate(moderator,{type,contentId,action,note},timestamp){
  const ref=this.db.collection(type==='post'?'saathiPosts':'saathiComments').doc(contentId);
  await this.db.runTransaction(async tx=>{const doc=await tx.get(ref);if(!doc.exists)throw new ApiError(404,'Content unavailable.');const data=doc.data(),author=await tx.get(this.user(data.userId));if(author.data()?.deleting)throw new ApiError(409,'Author account is being deleted.');
  if(type==='comment'){const parent=await tx.get(this.db.collection('saathiPosts').doc(data.postId));if(!parent.exists||parent.data().status!=='approved')throw new ApiError(404,'Post unavailable.');}
  tx.update(ref,{status:action==='approve'?'approved':'removed',moderator,moderationNote:note,moderatedAt:timestamp});});
 }
 async review(moderator,{reportId,action,note},timestamp){const ref=this.db.collection('saathiReports').doc(reportId);await this.db.runTransaction(async tx=>{
  const report=await tx.get(ref);if(!report.exists)throw new ApiError(404,'Report unavailable.');const p=report.data();
  if(action==='remove'){
   let target;
   if(p.type==='ai')target=this.user(p.subjectUserId).collection('chat').doc(p.contentId);
   else if(p.type==='user')target=this.user(p.contentId);
   else target=this.db.collection(p.type==='post'?'saathiPosts':'saathiComments').doc(p.contentId);
   const doc=await tx.get(target);
   if(doc.exists){
    if(p.type==='ai')tx.update(target,{message:'This AI response was removed after moderator review.',redacted:true});
    else if(p.type==='user')tx.update(target,{banned:true});
    else tx.update(target,{status:'removed'});
   }
  }
  tx.update(ref,{status:'reviewed',moderator,action,note,reviewedAt:timestamp});
 });}
 async purge(query){for(;;){const batch=await query.limit(200).get();if(batch.empty)return;const write=this.db.batch();batch.docs.forEach(d=>write.delete(d.ref));await write.commit();}}
 async deleteAccount(uid,auth){
  // This marker is a write barrier. Concurrent writes read it in a transaction.
  await this.db.runTransaction(async tx=>{const ref=this.user(uid);await tx.get(ref);tx.set(ref,{deleting:true},{merge:true});tx.set(this.tombstone(uid),{deleted:true});});
  await this.purge(this.db.collection('saathiPosts').where('userId','==',uid));
  await this.purge(this.db.collection('saathiComments').where('postAuthorId','==',uid));
  await this.purge(this.db.collection('saathiComments').where('userId','==',uid));
  await this.db.recursiveDelete(this.user(uid).collection('chat'));
  await this.purge(this.db.collection('saathiReports').where('reporterId','==',uid));
  await this.purge(this.db.collection('saathiReports').where('subjectUserId','==',uid));
  await this.purge(this.db.collection('saathiReports').where('postAuthorId','==',uid));
  // Keep the write barrier until the Firebase identity is deleted. Partial failures
  // leave identity intact so a recent sign-in can retry the entire cleanup.
  try{await auth.deleteUser(uid);}catch(e){if(e.code!=='auth/user-not-found')throw e;}
  await this.user(uid).delete();
  // A content-free SHA-256 deletion marker remains to reject in-flight requests
  // verified before identity deletion. It contains no raw UID, email or content.
 }
}
