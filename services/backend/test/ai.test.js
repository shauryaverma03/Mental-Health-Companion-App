import{test}from'node:test';import assert from'node:assert/strict';import{generateReply}from'../src/ai.js';
test('unsafe or truncated AI responses never expose partial generated content',async()=>{
 const original=globalThis.fetch;const key=process.env.GEMINI_API_KEY,model=process.env.GEMINI_MODEL;process.env.GEMINI_API_KEY='synthetic';process.env.GEMINI_MODEL='synthetic-model';
 try{for(const finishReason of ['SAFETY','MAX_TOKENS','RECITATION']){globalThis.fetch=async(_,options)=>{const request=JSON.parse(options.body);assert.ok(request.safetySettings.every(s=>s.threshold==='BLOCK_LOW_AND_ABOVE'));assert.ok(request.systemInstruction.parts[0].text.includes('not a therapist'));return{ok:true,json:async()=>({candidates:[{finishReason,content:{parts:[{text:'unsafe partial output'}]}}]})};};assert.ok(!(await generateReply('synthetic test')).includes('unsafe partial output'));}}
 finally{globalThis.fetch=original;if(key===undefined)delete process.env.GEMINI_API_KEY;else process.env.GEMINI_API_KEY=key;if(model===undefined)delete process.env.GEMINI_MODEL;else process.env.GEMINI_MODEL=model;}
});
