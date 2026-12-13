import express from 'express';
import helmet from 'helmet';
import {rateLimit} from 'express-rate-limit';
import {z} from 'zod';
export const VERSION='2026-12-12';
export class ApiError extends Error { constructor(status,message){super(message);this.status=status;} }
const text=z.string().trim().min(1).max(4000);
const id=z.string().regex(/^[a-zA-Z0-9_-]{1,128}$/);
export function createApp({auth,store,generate,config={},clock=()=>Date.now()}) {
 const app=express();app.disable('x-powered-by');
 app.use(helmet({contentSecurityPolicy:false}));
 app.use((req,res,next)=>{res.set('Cache-Control','no-store');next();});
 app.use(express.json({limit:'24kb'}));
 app.get('/health',(_,res)=>res.json({service:'saathi-api',version:1}));
 app.get('/api/public-config',(_,res)=>res.json({version:VERSION,firebase:config.firebaseWeb||null,developer:config.developer||null,supportEmail:config.supportEmail||null,privacyApproved:config.privacyApproved===true}));
 app.use('/api/v1',rateLimit({windowMs:60_000,limit:60,standardHeaders:'draft-8',legacyHeaders:false}));
 app.use('/api/v1',async(req,res,next)=>{try{
   const match=/^Bearer ([^\s]+)$/.exec(req.get('authorization')||'');
   if(!match)throw new ApiError(401,'Sign in to continue.');
   let token;try{token=await auth.verifyIdToken(match[1],true);}catch{throw new ApiError(401,'Your session expired. Sign in again.');}
   if(!token.uid||token.aud!==config.projectId||token.iss!==`https://securetoken.google.com/${config.projectId}`)throw new ApiError(401,'Invalid session.');
   req.session=token;next();
 }catch(e){next(e);}});
 const owner=req=>{
   const uid=req.session.uid;
   for(const candidate of [req.params.userId,req.body?.userId])if(candidate!==undefined&&candidate!==uid)throw new ApiError(403,'This record belongs to another account.');
   return uid;
 };
 const ready=async req=>{const uid=owner(req);await store.assertActive(uid);return uid;};
 app.get('/api/v1/account',async(req,res)=>{const uid=await ready(req);res.json(await store.profile(uid));});
 app.post('/api/v1/account/consent',async(req,res)=>{
   const uid=await ready(req);const data=z.object({version:z.literal(VERSION),terms:z.literal(true),ai:z.boolean()}).strict().parse(req.body);
   if(data.ai&&!config.aiApproved)throw new ApiError(503,'AI chat is not available yet.');
   await store.consent(uid,{...data,acceptedAt:clock()});res.json({ok:true});
 });
 app.post('/api/v1/account/delete',async(req,res)=>{
   const uid=owner(req);z.object({confirmation:z.literal('DELETE')}).strict().parse(req.body);
   if(!Number.isFinite(req.session.auth_time)||clock()/1000-req.session.auth_time>300||req.session.auth_time>clock()/1000+60)throw new ApiError(401,'Sign in again before deleting your account.');
   await store.deleteAccount(uid,auth);res.json({deleted:true});
 });
 app.post('/api/v1/chat/add',async(req,res)=>{
   const uid=await ready(req);const data=z.object({userId:id,message:text}).strict().parse(req.body);
   if(!config.aiApproved)throw new ApiError(503,'AI chat is unavailable.');
   const profile=await store.profile(uid);
   if(profile.consent?.version!==VERSION||profile.consent?.ai!==true)throw new ApiError(403,'Please review and accept the AI data disclosure first.');
   const reply=await generate(data.message);
   const pair=await store.addChat(uid,data.message,reply,clock());
   res.status(201).json({botResponse:reply,userMessageId:pair.userId,botMessageId:pair.botId});
 });
 app.get('/api/v1/chat/get/:userId/:date',async(req,res)=>{
   const uid=await ready(req);const date=req.params.date;
   if(!/^\d{4}-\d{2}-\d{2}$/.test(date)||isNaN(Date.parse(`${date}T00:00:00Z`))||new Date(`${date}T00:00:00Z`).toISOString().slice(0,10)!==date)throw new ApiError(400,'Invalid UTC date.');
   res.json(await store.history(uid,date));
 });
 const ugc=async req=>{const uid=await ready(req);if(!config.communityApproved)throw new ApiError(503,'Community is unavailable while moderation is being set up.');const p=await store.profile(uid);if(p.consent?.version!==VERSION||p.consent?.terms!==true)throw new ApiError(403,'Accept the community terms first.');return uid;};
 app.get('/api/v1/community/get',async(req,res)=>res.json(await store.feed(await ugc(req))));
 app.get('/api/v1/community/get/:userId',async(req,res)=>{const uid=await ugc(req);res.json(await store.feed(uid,true));});
 app.post('/api/v1/community/create',async(req,res)=>{const uid=await ugc(req);const b=z.object({userId:id,message:text}).strict().parse(req.body);res.status(201).json(await store.createPost(uid,b.message,clock()));});
 app.post('/api/v1/community/addComment/:userId',async(req,res)=>{const uid=await ugc(req);const b=z.object({userId:id,postId:id,comment:text}).strict().parse(req.body);res.status(201).json(await store.comment(uid,b.postId,b.comment,clock()));});
 app.post('/api/v1/blocks',async(req,res)=>{const uid=await ready(req);const b=z.object({targetUserId:id,blocked:z.boolean()}).strict().parse(req.body);if(b.targetUserId===uid)throw new ApiError(400,'You cannot block yourself.');await store.block(uid,b.targetUserId,b.blocked);res.json({ok:true});});
 app.post('/api/v1/reports',async(req,res)=>{const uid=await ready(req);const b=z.object({type:z.enum(['post','comment','user','ai']),contentId:id,reason:z.string().trim().min(1).max(100),details:z.string().max(2000).default('')}).strict().parse(req.body);res.status(201).json(await store.report(uid,b,clock()));});
 app.post('/api/v1/moderation/content',async(req,res)=>{await ready(req);if(!config.moderatorUids?.includes(req.session.uid))throw new ApiError(403,'Moderator access required.');const b=z.object({type:z.enum(['post','comment']),contentId:id,action:z.enum(['approve','remove']),note:z.string().min(1).max(500)}).strict().parse(req.body);await store.moderate(req.session.uid,b,clock());res.json({ok:true});});
 app.get('/api/v1/moderation/reports',async(req,res)=>{await ready(req);if(!config.moderatorUids?.includes(req.session.uid))throw new ApiError(403,'Moderator access required.');res.json(await store.reports());});
 app.post('/api/v1/moderation/review',async(req,res)=>{await ready(req);if(!config.moderatorUids?.includes(req.session.uid))throw new ApiError(403,'Moderator access required.');const b=z.object({reportId:id,action:z.enum(['remove','dismiss']),note:z.string().min(1).max(500)}).strict().parse(req.body);await store.review(req.session.uid,b,clock());res.json({ok:true});});
 app.use('/api',(_,res)=>res.status(404).json({error:'Not found.'}));
 app.use((err,req,res,next)=>{const status=err instanceof z.ZodError||err.type==='entity.parse.failed'?400:err.status||503;res.status(status).json({error:status===400?'Check the request fields.':status>=500?'Service temporarily unavailable. Please try again.':err.message});});
 return app;
}
