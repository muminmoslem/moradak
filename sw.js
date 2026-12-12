const V='mrdk-v88';
self.addEventListener('install',e=>self.skipWaiting());
self.addEventListener('activate',e=>e.waitUntil((async()=>{try{const ks=await caches.keys();await Promise.all(ks.map(k=>k.startsWith('mrdk-')&&k!==V?caches.delete(k):null))}catch(x){}await self.clients.claim()})()));
self.addEventListener('fetch',e=>{
  const req=e.request;
  if(req.method!=='GET')return;
  const isDoc=req.mode==='navigate'||(req.headers.get('accept')||'').indexOf('text/html')>-1;
  const init=isDoc?{cache:'no-store'}:undefined;
  e.respondWith(fetch(req,init).catch(()=>caches.match(req)));
});
self.addEventListener('message',e=>{if(e.data&&e.data.type==='skip-waiting')self.skipWaiting()});
self.addEventListener('push',e=>{let d={};try{d=e.data.json()}catch(x){d={t:'مرادك',b:'عندك تذكير'}}
 e.waitUntil(self.registration.showNotification(d.t||'مرادك',{body:d.b||'',icon:'/icon-192.png',badge:'/icon-192.png',tag:d.g||'mrdk',dir:'rtl',lang:'ar',data:{u:d.u||'/me'}}))});
self.addEventListener('notificationclick',e=>{e.notification.close();const u=(e.notification.data&&e.notification.data.u)||'/me';
 e.waitUntil(self.clients.matchAll({type:'window',includeUncontrolled:true}).then(cs=>{for(const c of cs){if(c.url.indexOf(self.location.origin)===0&&'focus' in c){return c.focus().then(()=>c.navigate&&c.navigate(u))}}return self.clients.openWindow(u)}))});
