const BASE='https://uapxrroqnakmmagciebt.supabase.co/',SB=BASE+'rest/v1/rpc/',KEY='sb_publishable_xU87wClDj_c68Q6Jnssp7g_7hVYyD-a';
const J=(o,s=200)=>new Response(JSON.stringify(o),{status:s,headers:{'content-type':'application/json','cache-control':'no-store'}});
const cdToday=()=>new Intl.DateTimeFormat('en-CA',{timeZone:'Africa/Cairo',year:'numeric',month:'2-digit',day:'2-digit'}).format(new Date());
const cdWin=()=>{const t=cdToday(),p=t.split('-').map(Number),Y=p[0],M=p[1],ny=M===12?Y+1:Y,nm=M===12?1:M+1,dim=new Date(Date.UTC(ny,nm,0,12)).getUTCDate();return{from:t,to:ny+'-'+String(nm).padStart(2,'0')+'-'+String(dim).padStart(2,'0')}};
const WINMSG='الحجز متاح للشهر الحالي والشهر اللي بعده بس. اختار يوم من التقويم.';
export default{async fetch(req,env){const u=new URL(req.url);
 if(u.pathname==='/api/book'){if(req.method!=='POST')return J({ok:false,error:'method'},405);
  let b;try{b=await req.json()}catch(e){return J({ok:false,error:'input'},400)}
  {const w=cdWin(),pd=String(b.p_date||'');if(!/^\d{4}-\d{2}-\d{2}$/.test(pd)||pd<w.from||pd>w.to)return J({ok:false,error:'window',msg:WINMSG},400)}
  if(!env.TS_SECRET)return J({ok:false,error:'captcha'});{const f=new URLSearchParams();f.set('secret',env.TS_SECRET);f.set('response',String(b.token||''));const ip=req.headers.get('CF-Connecting-IP');if(ip)f.set('remoteip',ip);
   let v;try{v=await (await fetch('https://challenges.cloudflare.com/turnstile/v0/siteverify',{method:'POST',body:f})).json()}catch(e){return J({ok:false,error:'captcha'})}
   if(!v.success)return J({ok:false,error:'captcha'})}
  let uid=null;const ah=req.headers.get('authorization')||'';
  if(/^Bearer\s+\S/i.test(ah)){try{const q=await fetch(BASE+'auth/v1/user',{headers:{apikey:KEY,authorization:ah}});if(q.ok){const jq=await q.json();if(jq&&jq.id)uid=jq.id}}catch(e){}}
  const a={p_secret:env.BOOK_SECRET,p_clinic:b.p_clinic,p_branch:b.p_branch,p_name:b.p_name,p_phone:b.p_phone,p_reason:b.p_reason??null,p_date:b.p_date,p_time:b.p_time};
  try{const r=await fetch(SB+'book_slot_srv',{method:'POST',headers:{apikey:KEY,'content-type':'application/json'},body:JSON.stringify(a)});const out=await r.json();
   if(uid&&out&&out.ok&&out.ref){try{await fetch(SB+'attach_booking',{method:'POST',headers:{apikey:KEY,'content-type':'application/json'},body:JSON.stringify({p_secret:env.BOOK_SECRET,p_ref:out.ref,p_user:uid})})}catch(e){}}
   return J(out)}catch(e){return J({ok:false,error:'net'})}}

 if(u.pathname==='/api/push-send'){if(req.method!=='POST'||!env.PUSH_SECRET||req.headers.get('x-tick')!==env.PUSH_SECRET)return J({ok:false},403);
  let b;try{b=await req.json()}catch(e){return J({ok:false},400)}
  const v={pub:String(b.pub||''),d:String(b.d||''),sub:'https://www.moradak.com'};const items=Array.isArray(b.items)?b.items.slice(0,200):[];let sent=0,dropped=0,failed=0;
  await Promise.all(items.map(async it=>{try{const st=await sendPush(it,v);if(st>=200&&st<300)sent++;else if(st===404||st===410){dropped++;try{await fetch(SB+'push_drop',{method:'POST',headers:{apikey:KEY,'content-type':'application/json'},body:JSON.stringify({p_secret:env.PUSH_SECRET,p_endpoint:it.endpoint})})}catch(e){}}else failed++}catch(e){failed++}}));
  return J({ok:true,sent,dropped,failed})}
 if(u.pathname.startsWith('/download/')&&u.pathname.endsWith('.apk')){const fn=u.pathname.split('/').pop();const r=await env.ASSETS.fetch(req);const ct=(r.headers.get('content-type')||'').toLowerCase();if(r.status!==200||ct.indexOf('text/html')>=0){return new Response('Not found',{status:404,headers:{'content-type':'text/plain; charset=utf-8','cache-control':'no-store'}})}const h=new Headers(r.headers);h.set('content-type','application/vnd.android.package-archive');h.set('content-disposition','attachment; filename="'+fn+'"');h.set('cache-control','public, max-age=600');return new Response(r.body,{status:200,headers:h})}
 if(u.pathname==='/assetlinks.json'||u.pathname==='/.well-known/assetlinks.json'){return new Response("[{\"relation\":[\"delegate_permission/common.handle_all_urls\"],\"target\":{\"namespace\":\"android_app\",\"package_name\":\"com.moradak.app\",\"sha256_cert_fingerprints\":[\"33:49:B7:DC:46:CB:1B:4D:8D:77:D3:D7:71:22:32:0D:69:CC:34:DC:AD:04:00:33:0C:8E:1B:3D:B5:7E:11:6B\"]}}]",{headers:{'content-type':'application/json','cache-control':'public, max-age=3600'}})}
 if(u.pathname.startsWith('/photo/')){const slug=decodeURIComponent(u.pathname.slice(7));if(!/^[a-z0-9-]{2,40}$/.test(slug))return new Response('',{status:404});
  try{const r=await fetch(SB+'get_photo',{method:'POST',headers:{apikey:KEY,'content-type':'application/json'},body:JSON.stringify({p_slug:slug})});const d=await r.json();const m=typeof d==='string'&&d.match(/^data:(image\/(?:jpeg|webp|png));base64,([A-Za-z0-9+\/=]+)$/);if(!m)return new Response('',{status:404,headers:{'cache-control':'no-store'}});
   const bin=atob(m[2]),u8=new Uint8Array(bin.length);for(let i=0;i<bin.length;i++)u8[i]=bin.charCodeAt(i);return new Response(u8,{headers:{'content-type':m[1],'cache-control':'public, max-age=31536000, immutable','x-content-type-options':'nosniff'}})}catch(e){return new Response('',{status:502})}}
 return env.ASSETS.fetch(req)}};

const enc=new TextEncoder();
const b64u=b=>{let s='';const u=new Uint8Array(b);for(const x of u)s+=String.fromCharCode(x);return btoa(s).replace(/\+/g,'-').replace(/\//g,'_').replace(/=+$/,'')};
const unb64u=s=>{s=s.replace(/-/g,'+').replace(/_/g,'/');while(s.length%4)s+='=';const b=atob(s),u=new Uint8Array(b.length);for(let i=0;i<b.length;i++)u[i]=b.charCodeAt(i);return u};
const cat=(...a)=>{const n=a.reduce((x,y)=>x+y.length,0),o=new Uint8Array(n);let p=0;for(const y of a){o.set(y,p);p+=y.length}return o};
const hmac=async(k,d)=>new Uint8Array(await crypto.subtle.sign('HMAC',await crypto.subtle.importKey('raw',k,{name:'HMAC',hash:'SHA-256'},false,['sign']),d));
async function encryptPayload(p256dh,auth,text){
 const ua=unb64u(p256dh),as=unb64u(auth);
 const kp=await crypto.subtle.generateKey({name:'ECDH',namedCurve:'P-256'},true,['deriveBits']);
 const asPub=new Uint8Array(await crypto.subtle.exportKey('raw',kp.publicKey));
 const uaKey=await crypto.subtle.importKey('raw',ua,{name:'ECDH',namedCurve:'P-256'},false,[]);
 const ecdh=new Uint8Array(await crypto.subtle.deriveBits({name:'ECDH',public:uaKey},kp.privateKey,256));
 const prkKey=await hmac(as,ecdh);
 const ikm=(await hmac(prkKey,cat(enc.encode('WebPush: info\0'),ua,asPub,new Uint8Array([1])))).slice(0,32);
 const salt=crypto.getRandomValues(new Uint8Array(16));
 const prk=await hmac(salt,ikm);
 const cek=(await hmac(prk,cat(enc.encode('Content-Encoding: aes128gcm\0'),new Uint8Array([1])))).slice(0,16);
 const nonce=(await hmac(prk,cat(enc.encode('Content-Encoding: nonce\0'),new Uint8Array([1])))).slice(0,12);
 const key=await crypto.subtle.importKey('raw',cek,'AES-GCM',false,['encrypt']);
 const ct=new Uint8Array(await crypto.subtle.encrypt({name:'AES-GCM',iv:nonce},key,cat(enc.encode(text),new Uint8Array([2]))));
 const rs=new Uint8Array([0,0,16,0]);
 return cat(salt,rs,new Uint8Array([65]),asPub,ct)}
async function vapidAuth(endpoint,pubB64,privD,subject){
 const pub=unb64u(pubB64);const jwk={kty:'EC',crv:'P-256',d:privD,x:b64u(pub.slice(1,33)),y:b64u(pub.slice(33,65))};
 const key=await crypto.subtle.importKey('jwk',jwk,{name:'ECDSA',namedCurve:'P-256'},false,['sign']);
 const h=b64u(enc.encode(JSON.stringify({typ:'JWT',alg:'ES256'}))),c=b64u(enc.encode(JSON.stringify({aud:new URL(endpoint).origin,exp:Math.floor(Date.now()/1000)+12*3600,sub:subject})));
 const sig=new Uint8Array(await crypto.subtle.sign({name:'ECDSA',hash:'SHA-256'},key,enc.encode(h+'.'+c)));
 return 'vapid t='+h+'.'+c+'.'+b64u(sig)+', k='+pubB64}
async function sendPush(it,v){
 const body=await encryptPayload(it.p256dh,it.auth,JSON.stringify({t:it.t,b:it.b,u:it.u,g:it.g}));
 const r=await fetch(it.endpoint,{method:'POST',headers:{authorization:await vapidAuth(it.endpoint,v.pub,v.d,v.sub),'content-encoding':'aes128gcm','content-type':'application/octet-stream',ttl:'3600',urgency:'high'},body});
 return r.status}

