(function(){try{const of=window.fetch;window.__lastNet=Date.now();window.fetch=function(){window.__lastNet=Date.now();return of.apply(this,arguments).then(function(r){window.__lastNet=Date.now();return r},function(e){window.__lastNet=Date.now();throw e})}}catch(e){}})();

const SB='https://uapxrroqnakmmagciebt.supabase.co',KEY='sb_publishable_xU87wClDj_c68Q6Jnssp7g_7hVYyD-a';
const rpc=(fn,a)=>fetch(SB+'/rest/v1/rpc/'+fn,{method:'POST',headers:{apikey:KEY,'content-type':'application/json'},body:JSON.stringify(a||{})}).then(r=>r.json());
const $=s=>document.querySelector(s),app=$('#app');
const DN=['الأحد','الاثنين','الثلاثاء','الأربعاء','الخميس','الجمعة','السبت'];
const MN=['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'];
const avImg=c=>c.photo_v?`<img src="/photo/${encodeURIComponent(c.slug)}?v=${c.photo_v}" alt="" loading="lazy" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover" onerror="this.remove()">`:'';
const waNum=p=>{let s=String(p||'').replace(/[\u0660-\u0669]/g,d=>'\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669'.indexOf(d)).replace(/[\u06F0-\u06F9]/g,d=>'\u06F0\u06F1\u06F2\u06F3\u06F4\u06F5\u06F6\u06F7\u06F8\u06F9'.indexOf(d)).replace(/[^0-9]/g,'');if(!s)return'';if(s.indexOf('00')===0)s=s.slice(2);if(/^20\d{10}$/.test(s))return s;if(/^0\d{10}$/.test(s))return '20'+s.slice(1);if(/^1\d{9}$/.test(s))return '20'+s;if(s.length>11)return s;if(s.length>=8)return '20'+s.replace(/^0+/,'');return s};
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
function cairoNow(){const p=Object.fromEntries(new Intl.DateTimeFormat('en-GB',{timeZone:'Africa/Cairo',year:'numeric',month:'2-digit',day:'2-digit',hour:'2-digit',minute:'2-digit',hourCycle:'h23'}).formatToParts(new Date()).map(x=>[x.type,x.value]));return{date:`${p.year}-${p.month}-${p.day}`,min:+p.hour*60+ +p.minute}}
const addDays=(s,n)=>{const d=new Date(s+'T12:00:00Z');d.setUTCDate(d.getUTCDate()+n);return d.toISOString().slice(0,10)};
const dow=s=>new Date(s+'T12:00:00Z').getUTCDay();
const tm=m=>String(Math.floor(m/60)).padStart(2,'0')+':'+String(m%60).padStart(2,'0');
const t12=t=>{let [h,m]=t.split(':').map(Number);const s=h>=12?'م':'ص';h=h%12||12;return h+':'+String(m).padStart(2,'0')+' '+s};
const tmin=t=>{const [h,m]=t.split(':').map(Number);return h*60+m};
const dlabel=s=>{const d=new Date(s+'T12:00:00Z');return DN[d.getUTCDay()]+' '+d.getUTCDate()+' '+MN[d.getUTCMonth()]};
const JOIN_WA='201062552305',JOIN_MSG='السلام عليكم، عايز أنضم لمرادك كدكتور/عيادة.',TS_KEY='0x4AAAAAAGV87T5uiUV7hlGa';
const joinUrl='https://wa.me/'+JOIN_WA+'?text='+encodeURIComponent(JOIN_MSG);document.getElementById('fjoin').href=joinUrl;
let CL=[],spec='',q='',city='',gv='',mk='',lc='';
const GC={};const geoKids=p=>GC[p||'_']||(GC[p||'_']=rpc('geo_children',{p_parent:p||null}).then(r=>Array.isArray(r)?r:[]).catch(()=>{delete GC[p||'_'];return[]}));
const opts=(a,ph,sel)=>`<option value="">${ph}</option>`+a.map(x=>`<option value="${esc(x.id)}" ${x.id===sel?'selected':''}>${esc(x.name)}</option>`).join('');
const bMatch=b=>(!gv||b.gov_id===gv)&&(!mk||b.markaz_id===mk)&&(!lc||b.local_id===lc);
const bLoc=b=>[b.local_name,b.markaz_name,b.gov_name].filter(Boolean).join('، ');
const dist=(a,b,c,d)=>{const r=x=>x*Math.PI/180,h=Math.sin(r(c-a)/2)**2+Math.cos(r(a))*Math.cos(r(c))*Math.sin(r(d-b)/2)**2;return 12742*Math.asin(Math.sqrt(h))};
async function load(){app.innerHTML='<div class="hero"><h1>احجز عند <b>دكتورك</b> في دقيقة</h1></div><div class="grid"><div class="sk"></div><div class="sk"></div><div class="sk"></div></div>';
  let __cached=null;try{const c=JSON.parse(sessionStorage.getItem('mrdk.cl')||'null');if(c&&c.t>Date.now()-600000&&Array.isArray(c.d)&&c.d.length)__cached=c.d}catch(e){}
  const __path=location.pathname.replace(/\/$/,'')||'/';
  const __noCl=(__path==='/me'||__path==='/report'||__path==='/family');
  const __bgFetch=function(){try{rpc('list_clinics').then(function(f){if(Array.isArray(f)&&f.length){CL=f;try{sessionStorage.setItem('mrdk.cl',JSON.stringify({t:Date.now(),d:f}))}catch(e){}}}).catch(function(){})}catch(e){}};
  if(__noCl&&!sess()){CL=[];route();__bgFetch();return}
  if(__cached){CL=__cached;route();
    try{rpc('list_clinics').then(function(f){if(Array.isArray(f)&&f.length){CL=f;try{sessionStorage.setItem('mrdk.cl',JSON.stringify({t:Date.now(),d:f}))}catch(e){}}}).catch(function(){})}catch(e){}
    return}
  try{CL=await rpc('list_clinics');if(!Array.isArray(CL))throw 0;
    try{sessionStorage.setItem('mrdk.cl',JSON.stringify({t:Date.now(),d:CL}))}catch(e){}
  }catch(e){app.innerHTML='<p class="empty">حصلت مشكلة في التحميل. جرب تاني بعد شوية.</p>';return}
  route()}
let __meP=null;
function ensureMe(){
  if(typeof me==='function')return Promise.resolve();
  if(!__meP){__meP=new Promise(function(res,rej){var sc=document.createElement('script');sc.src='/me.js?v=107';sc.async=true;
    sc.onload=function(){res()};sc.onerror=function(){__meP=null;rej(new Error('me'))};document.head.appendChild(sc)})}
  return __meP}
function route(){IN_ME=false;app.className='';const p=location.pathname.replace(/^\/|\/$/g,'');document.body.classList.toggle('on-me',p==='me');if(!p)return home();if(p==='me'){return ensureMe().then(function(){me()}).catch(function(){app.innerHTML='<div class="acc"><h1>مواعيدي</h1><div class="bk"><div class="t">مقدرناش نحمّل الصفحة. اتأكد من النت وجرّب تاني.</div><p style="margin:10px 0 0"><button class="btn" onclick="route()">جرّب تاني</button></p></div></div>'})}if(p==='privacy')return privacy();const c=CL.find(x=>x.slug===p);if(c)return clinic(c);app.innerHTML='<p class="empty">الصفحة دي مش موجودة.</p><p class="empty"><button class="btn" onclick="go(\'/\')">الرئيسية</button></p>'}
function go(u){history.pushState(null,'',u);window.scrollTo(0,0);route()}
async function reportPage(){
  {const w=document.getElementById('mrdk-ih');if(w&&w.parentNode)w.parentNode.removeChild(w)}
  const s=sess();
  const head='<h1>تقرير جاهز للدكتورة</h1><p class="sub">ملخص من بياناتك إنتي بس، تاخديه معاكي للزيارة.</p>';
  if(!s||!s.at){app.innerHTML='<div class="acc">'+head+'<div class="bk"><div class="t">سجّل الدخول الأول عشان نطلع تقريرك.</div><p style="margin:10px 0 0"><button class="btn" onclick="go(\'/me\')">دخول</button></p></div></div>';return}
  app.innerHTML='<div class="acc">'+head+'<div class="bk"><div class="t">بنجهز التقرير...</div></div></div>';
  let pf=pfCache()||PFN;
  if(!pf){try{const uid=famUid();const j=await famTable('user_profiles?id=eq.'+uid+'&select=*');if(Array.isArray(j)&&j[0])pf=j[0]}catch(e){}}
  const [w,h,rb]=await Promise.all([wget(),hget(),myBookingsR()]);
  WROWS=Array.isArray(w)?w:[];WLATEST=WROWS[0]||null;
  const now=cairoNow();
  const dtx=b=>dlabel(b.bdate)+(b.btime?' الساعة '+t12(String(b.btime).slice(0,5)):'');
  const rows=[];
  const add=(t,v)=>rows.push('<tr><th>'+t+'</th><td>'+v+'</td></tr>');
  add('الاسم',pf&&pf.full_name?esc(pf.full_name):'—');
  add('السن',pf&&pf.age?esc(String(pf.age))+' سنة':'—');
  add('النوع',pf&&pf.gender?(pf.gender==='female'?'أنثى':'ذكر'):'—');
  if(WLATEST){
    const ms=wmonths(),d=ms.length>1?+(ms[ms.length-1].v-ms[ms.length-2].v).toFixed(1):null;
    add('آخر وزن',esc(String(WLATEST.v1))+' كجم ('+esc(wd(WLATEST.measured_at))+')');
    if(d!==null)add('التغير',(d===0?'ثابت':(d<0?'نازل ':'زايد ')+Math.abs(d)+' كجم')+' مقارنة بالقياس اللي قبله');
    if(pf&&pf.weight_goal)add('الهدف',esc(String(pf.weight_goal))+' كجم');
    add('آخر القياسات',WROWS.slice(0,6).map(r=>esc(wd(r.measured_at))+': '+esc(String(r.v1))+' كجم').join('<br>'));
  }else add('الوزن','مفيش قياسات مسجلة');
  if(h&&h.last_period){
    if(h.mode==='pregnancy'){const days=dfs(now.date,h.last_period),wk=Math.floor(days/7);
      add('الحمل','الأسبوع '+wk+' ('+Math.max(0,280-days)+' يوم فاضل على الولادة المتوقعة)');
      add('تاريخ الولادة المتوقع',esc(dlabel(addDays(h.last_period,280))));
    }else{const len=h.cycle_len||28;let nx=addDays(h.last_period,len);while(nx<now.date)nx=addDays(nx,len);
      add('آخر دورة',esc(dlabel(h.last_period)));
      add('طول الدورة',len+' يوم');
      add('الدورة الجاية المتوقعة',esc(dlabel(nx)));}
  }
  const list=(rb&&rb.list)||[];
  const key=b=>b.bdate+'T'+String(b.btime).slice(0,8);
  const up=list.filter(b=>key(b)>=now.date+'T'+tm(now.min)&&!/cancel/i.test(b.status||'')).sort((a,b)=>key(a)<key(b)?-1:1);
  const past=list.filter(b=>key(b)<now.date+'T'+tm(now.min)).sort((a,b)=>key(a)>key(b)?-1:1);
  if(up.length)add('الميعاد الجاي',esc(dtx(up[0]))+' — '+esc(up[0].clinic||up[0].doctor_name||'')+(up[0].ref?' (رقم الحجز '+esc(up[0].ref)+')':''));
  if(past.length)add('آخر زيارة',esc(dtx(past[0]))+' — '+esc(past[0].clinic||past[0].doctor_name||''));
  let rem=[];try{const rr=await famTable('health_reminders?order=created_at.asc');if(Array.isArray(rr))rem=rr.filter(r=>r.enabled)}catch(e){}
  if(rem.length)add('التذكيرات',rem.map(r=>esc(r.title||'')+(r.at_time?' — '+esc(t12(String(r.at_time).slice(0,5))):'')).join('<br>'));
  app.innerHTML='<div class="acc">'+head
    +'<div class="bk rpt"><div class="h"><b>ملخص '+esc(dlabel(now.date))+'</b><span class="tag">'+esc(s.email||'')+'</span></div>'
    +'<table style="width:100%;border-collapse:collapse;font-size:13.5px">'+rows.map(r=>r.replace('<th>','<th style="text-align:start;padding:7px 0;font-weight:800;color:var(--navy);vertical-align:top;width:38%">').replace('<td>','<td style="padding:7px 0;color:#31474f;vertical-align:top">')).join('')+'</table></div>'
    +'<div class="bk"><div class="t" style="opacity:.8">التقرير ده من البيانات اللي سجلتيها بنفسك في مرادك، ومش تشخيص ولا بديل عن رأي الدكتورة.</div>'
    +'<div style="display:flex;gap:8px;margin-top:12px;flex-wrap:wrap"><button class="btn" onclick="window.print()">اطبعي أو احفظي PDF</button><button class="btn gh" onclick="go(\'/me?t=health\')">رجوع</button></div></div>'
    +'<nav class="pnav">'
    +'<button data-tab2="home"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 11l9-8 9 8"/><path d="M5 10v10h14V10"/></svg><span>الرئيسية</span></button>'
    +'<button data-tab2="app"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="5" width="18" height="16" rx="3"/><path d="M8 3v4M16 3v4M3 10h18"/></svg><span>مواعيدي</span></button>'
    +'<button class="on" data-tab2="health"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.5A4 4 0 0 1 19 10c0 5.6-7 10-7 10z"/></svg><span>صحتي</span></button>'
    +'<button data-tab2="acc"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 4-6 8-6s8 2 8 6"/></svg><span>حسابي</span></button>'
    +'</nav></div>';
  clearTimeout(WD);
  app.querySelectorAll('[data-tab2]').forEach(b=>b.onclick=()=>{const k=b.dataset.tab2;history.replaceState(null,'',k==='home'?'/me':'/me?t='+k);me()});
}

const __route0=route;route=function(){const p=location.pathname.replace(/^\/|\/$/g,'');if(p==='family'){document.body.classList.add('on-me');return famPage()}if(p==='join'){document.body.classList.add('on-me');return joinPage()}if(p==='report'){document.body.classList.add('on-me');return reportPage()}return __route0()};
addEventListener('popstate',route);$('#logo').onclick=()=>go('/');
document.addEventListener('click',e=>{const a=e.target.closest('[data-go]');if(!a)return;e.preventDefault();$('#nv').classList.remove('open');const id=a.dataset.go,sc=()=>document.getElementById(id)?.scrollIntoView({behavior:'smooth'});if(app.className==='full')sc();else{go('/');setTimeout(sc,60)}});
addEventListener('scroll',()=>document.querySelector('header').classList.toggle('sc',scrollY>8),{passive:true});
$('#mb').onclick=()=>$('#nv').classList.toggle('open');
const IC={search:'<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>',cal:'<rect x="3" y="5" width="18" height="16" rx="3"/><path d="M8 3v4M16 3v4M3 10h18"/>',user:'<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 4-6 8-6s8 2 8 6"/>',chat:'<path d="M21 12a8 8 0 0 1-11.5 7.2L4 20l1-4.5A8 8 0 1 1 21 12z"/>',check:'<circle cx="12" cy="12" r="9"/><path d="m8 12.5 3 3 5-6"/>',lock:'<rect x="5" y="11" width="14" height="10" rx="3"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',heart:'<path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.5A4 4 0 0 1 19 10c0 5.6-7 10-7 10z"/>',clock:'<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>'};
const SPI={};
const ico=(n,c='')=>`<div class="ic ${c}"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${IC[n]}</svg></div>`;
const tick=`<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="#7fe3e3" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">${IC.check}</svg>`;
function home(){try{document.body.classList.remove('mepg')}catch(e){}document.title='مرادك | احجز عند دكتورك';app.className='full';
  const specs=[...new Set(CL.map(c=>c.specialty))],cities=[...new Set(CL.map(c=>c.city))];specs.forEach((x,i)=>SPI[x]=['heart','user','chat','cal','check'][i%5]);
  app.innerHTML=`<section class="hero2" id="top"><span class="blob a"></span><span class="blob b"></span><div class="wrap"><span class="badge">حجز مواعيد الدكاترة أونلاين</span><h1>احجز عند دكتورك <b>في دقيقة</b>، من غير مكالمات</h1><p class="sub">دوّر على التخصص أو المدينة، اختار الفرع والميعاد المتاح، واحجز باسمك ورقم موبايلك.</p>
  <div class="hs"><input id="q" placeholder="ابحث باسم الدكتور أو التخصص" value="${esc(q)}"><select id="gv"><option value="">كل المحافظات</option></select><select id="mk" disabled><option value="">كل المراكز</option></select><select id="lc" disabled><option value="">كل القرى والأحياء</option></select><button class="btn" id="sb">ابحث</button><div class="sg" id="sg"></div></div>
  <div class="tr"><span>${tick}من غير حساب</span><span>${tick}المواعيد المتاحة بس بتظهر</span><span>${tick}مفيش دفع أونلاين</span></div></div></section>
  <section class="sec" id="doctors"><div class="wrap"><div class="shd"><div><div class="eyb">الدكاترة المميزين</div><h2>اختار دكتورك</h2><p class="lead">كل عيادة ليها صفحة بفروعها ومواعيدها.</p></div><div class="cnt" id="cnt"></div></div>
  <div class="chips"><span class="chip ${spec?'':'on'}" data-s="">الكل</span>${specs.map(s=>`<span class="chip ${s===spec?'on':''}" data-s="${esc(s)}">${esc(s)}</span>`).join('')}</div><div class="grid" id="g"></div></div></section>
  <section class="sec" id="how"><div class="wrap"><div class="eyb">إزاي تحجز</div><h2>من البحث للحجز في أربع خطوات</h2>
  <div class="steps rv"><div class="step"><span class="n">01</span>${ico('search')}<h3>دوّر</h3><p>بالتخصص أو اسم الدكتور أو المدينة.</p></div><div class="step"><span class="n">02</span>${ico('cal')}<h3>اختار الميعاد</h3><p>الفرع واليوم والساعة من المواعيد الفاضية.</p></div><div class="step"><span class="n">03</span>${ico('user')}<h3>احجز</h3><p>اكتب اسمك وموبايلك وخلاص.</p></div><div class="step"><span class="n">04</span>${ico('chat')}<h3>تواصل مع العيادة</h3><p>للتعديل أو الإلغاء كلم العيادة وهتلاقي رقمها بعد الحجز.</p></div></div></div></section>
  <section class="sec alt" id="why"><div class="wrap why"><div><div class="eyb">ليه مرادك</div><h2>مواعيد واضحة، وخطوات بسيطة</h2><p class="lead">مرادك بيعرض مواعيد كل عيادة زي ما الدكتورة حاطاها، والتعديل والإلغاء بيتم مع العيادة مباشرة.</p></div>
  <div class="wcs rv"><div class="wc">${ico('clock','t')}<h3>مفيش حجز مزدوج</h3><p>الميعاد اللي يتحجز يختفي من عند باقي المرضى فورًا.</p></div><div class="wc">${ico('user','p')}<h3>من غير حساب</h3><p>كل اللي محتاجه اسمك ورقم موبايلك.</p></div><div class="wc">${ico('lock','t')}<h3>بياناتك في أمان</h3><p>بيانات حجزك بتظهر للعيادة اللي حجزت عندها بس.</p></div></div></div></section>
  <section class="sec" id="faq"><div class="wrap"><div style="text-align:center"><div class="eyb">أسئلة شائعة</div><h2>عندك سؤال؟</h2></div><div class="faq rv">
  <details><summary>لازم أعمل حساب؟</summary><p>لأ، بتحجز باسمك ورقم موبايلك بس.</p></details>
  <details><summary>إزاي أعدل أو ألغي حجزي؟</summary><p>كلم العيادة على الرقم اللي بيظهر بعد الحجز، وهي بتعدل أو تلغي لك.</p></details>
  <details><summary>فيه دفع أونلاين؟</summary><p>لأ، مفيش دفع أونلاين على مرادك.</p></details>
  <details><summary>هل مرادك شغال رسمي؟</summary><p>مرادك لسه في مرحلة التجربة، والعيادات بتتضاف تدريجيًا.</p></details></div></div></section>
  <section class="band" id="for"><div class="wrap"><div><h2>دكتور أو عندك عيادة؟</h2><p>صفحة حجز خاصة بعيادتك، ولوحة فيها حجوزاتك وإحصائياتك وتعديل مواعيدك وفروعك.</p></div><div class="row2"><a class="btn pk" href="${joinUrl}" target="_blank" rel="noopener">انضم معانا</a><a class="btn gh" href="/admin/">دخول العيادات</a></div></div></section>`;
  $('#q').oninput=e=>{q=e.target.value;list()};geoInit();$('#sb').onclick=()=>{list();$('#doctors').scrollIntoView({behavior:'smooth'})};$('#q').onkeydown=e=>{if(e.key==='Enter')$('#sb').click()};
  document.querySelectorAll('.chip').forEach(c=>c.onclick=()=>{spec=c.dataset.s;document.querySelectorAll('.chip').forEach(x=>x.classList.toggle('on',x===c));list()});list()
  setupSug(specs,cities);setupSpec();reveal();fillSlots()}
async function geoInit(){const g=$('#gv');if(!g)return;g.innerHTML=opts(await geoKids(null),'كل المحافظات',gv);
  const fill=async(id,par,ph,sel)=>{const el=$(id);if(!par){el.disabled=true;el.innerHTML=`<option value="">${ph}</option>`;return}const k=await geoKids(par);el.innerHTML=opts(k,ph,sel);el.disabled=!k.length};
  await fill('#mk',gv,'كل المراكز',mk);await fill('#lc',mk,'كل القرى والأحياء',lc);
  g.onchange=async()=>{gv=g.value;mk='';lc='';await fill('#mk',gv,'كل المراكز','');await fill('#lc','','كل القرى والأحياء','');list()};
  $('#mk').onchange=async e=>{mk=e.target.value;lc='';await fill('#lc',mk,'كل القرى والأحياء','');list()};
  $('#lc').onchange=e=>{lc=e.target.value;list()}}
function setGeo(o){gv=o.gov_id||'';mk=o.markaz_id||'';lc=o.local_id||'';geoInit();list()}
function reveal(){const io=new IntersectionObserver(es=>es.forEach(e=>{if(e.isIntersecting){e.target.classList.add('in');io.unobserve(e.target)}}),{threshold:.12});document.querySelectorAll('.rv').forEach((el,i)=>{el.style.transitionDelay=(i%4)*70+'ms';io.observe(el)})}
function setupSpec(){document.querySelectorAll('.spc').forEach(c=>c.onclick=()=>{spec=c.dataset.sp;document.querySelectorAll('.chip').forEach(x=>x.classList.toggle('on',x.dataset.s===spec));document.querySelectorAll('.spc').forEach(x=>x.classList.toggle('on',x===c));list();$('#doctors').scrollIntoView({behavior:'smooth'})})}
function setupSug(specs,cities){const inp=$('#q'),sg=$('#sg');let hl=-1;
  const items=()=>{const n=inp.value.trim();if(!n)return[];const o=[];CL.forEach(c=>{if((c.doctor_name+c.name).includes(n))o.push({t:c.doctor_name,k:'دكتور',s:c.specialty,go:'/'+c.slug})});specs.forEach(x=>{if(x.includes(n))o.push({t:x,k:'تخصص',sp:x})});cities.forEach(x=>{if(x.includes(n))o.push({t:x,k:'مدينة',ci:x})});return o.slice(0,7)};
  let gt;const draw=()=>{clearTimeout(gt);const n=inp.value.trim();if(n.length>=2)gt=setTimeout(async()=>{const r=await rpc('geo_search',{p_q:n}).catch(()=>[]);if(!Array.isArray(r)||inp.value.trim()!==n)return;const g=r.slice(0,5).map(x=>({t:x.name,k:'منطقة',s:x.path,geo:x}));if(!g.length)return;sg._it=(sg._it||[]).filter(x=>!x.geo).concat(g);sg.innerHTML=sg._it.map((x,i)=>`<div data-i="${i}"><i class="c">${x.k}</i>${esc(x.t)}${x.s?`<small>${esc(x.s)}</small>`:''}</div>`).join('');sg.classList.add('on')},250);const it=items();hl=-1;sg.innerHTML=it.map((x,i)=>`<div data-i="${i}"><i class="${x.k==='مدينة'?'c':''}">${x.k}</i>${esc(x.t)}${x.s?`<small>${esc(x.s)}</small>`:''}</div>`).join('');sg.classList.toggle('on',it.length>0);sg._it=it};
  const pick=i=>{const x=sg._it[i];if(!x)return;sg.classList.remove('on');if(x.go)return go(x.go);if(x.geo){inp.value='';q='';setGeo(x.geo);$('#doctors').scrollIntoView({behavior:'smooth'});return}if(x.sp){spec=x.sp;inp.value='';q=''}if(x.ci){city=x.ci;inp.value='';q=''}document.querySelectorAll('.chip').forEach(c=>c.classList.toggle('on',c.dataset.s===spec));list();$('#doctors').scrollIntoView({behavior:'smooth'})};
  inp.addEventListener('input',draw);inp.addEventListener('keydown',e=>{const n=(sg._it||[]).length;if(!n||!sg.classList.contains('on'))return;if(e.key==='ArrowDown'||e.key==='ArrowUp'){e.preventDefault();hl=(hl+(e.key==='ArrowDown'?1:-1)+n)%n;[...sg.children].forEach((c,i)=>c.classList.toggle('hl',i===hl))}else if(e.key==='Enter'&&hl>=0){e.preventDefault();e.stopImmediatePropagation();pick(hl)}});
  sg.addEventListener('mousedown',e=>{const d=e.target.closest('[data-i]');if(d){e.preventDefault();pick(+d.dataset.i)}});inp.addEventListener('blur',()=>setTimeout(()=>sg.classList.remove('on'),150))}
async function fillSlots(){const t=cairoNow(),to=addDays(t.date,6);const tk=await Promise.all(CL.map(c=>rpc('taken_slots',{p_clinic:c.id,p_from:t.date,p_to:to}).catch(()=>[])));TK={};CL.forEach((c,i)=>{TK[c.id]=Array.isArray(tk[i])?tk[i]:[]});document.querySelectorAll('.slr').forEach(el=>{const c=CL.find(x=>String(x.id)===el.dataset.c);if(c)el.innerHTML=nextSlots(c)})}
let TK={};
function slotList(c,days,takenFn,now,branchId,max){const t=now||cairoNow(),out=[],seen=new Set();for(let i=0;i<=days&&out.length<max;i++){const d=addDays(t.date,i),w=dow(d),day=[];
  (c.schedules||[]).forEach(s=>{if(s.weekday!==w||(branchId&&s.branch_id!==branchId))return;for(let m=tmin(s.start);m<tmin(s.end);m+=c.slot_minutes){if(i===0&&m<=t.min)continue;const x=tm(m);if(seen.has(d+' '+x)||takenFn(d,x))continue;seen.add(d+' '+x);day.push({d,x,m,i,b:s.branch_id})}});
  day.sort((a,b)=>a.m-b.m).forEach(o=>{if(out.length<max)out.push(o)})}return out}
const slotWord=o=>o.i===0?'النهاردة':o.i===1?'بكرة':DN[dow(o.d)];
function nextSlots(c){const tk=new Set((TK[c.id]||[]).map(r=>r.d+' '+r.t)),out=slotList(c,6,(d,x)=>tk.has(d+' '+x),null,null,2);
  if(!out.length)return'<em>مفيش مواعيد قريبة</em>';return'<em>أقرب مواعيد</em>'+out.map(o=>`<span>${slotWord(o)} ${t12(o.x)}</span>`).join('')}
function list(){const n=q.trim();const r=CL.filter(c=>(!spec||c.specialty===spec)&&(!city||c.city===city||c.branches.some(b=>b.city===city))&&(!(gv||mk||lc)||c.branches.some(bMatch))&&(!n||(c.name+c.doctor_name+c.specialty+c.city).includes(n)));
  if($('#cnt'))$('#cnt').textContent=CL.length?r.length+' من '+CL.length+' عيادات':'';
  $('#g').innerHTML=r.length?r.map((c,i)=>`<div class="card" style="animation-delay:${i*60}ms" onclick="go('/${c.slug}')"><div class="top"><div class="av">${esc(c.doctor_name.replace('د. ','')[0])}${avImg(c)}</div><div><h3>${esc(c.doctor_name)}</h3><div class="sp">${esc(c.specialty)}</div></div></div>
  <div class="meta"><span>📍 ${esc(((c.branches.find(bMatch)||c.branches[0])||{}).markaz_name||c.city)}${(()=>{const b=c.branches.find(bMatch)||c.branches[0]||{};return b.gov_name?'، '+esc(b.gov_name):''})()}${c.branches.length>1?' · '+c.branches.length+' فروع':''}</span><span>🕒 كشف كل ${c.slot_minutes} دقيقة</span></div><div class="slr" data-c="${c.id}">${TK[c.id]?nextSlots(c):''}</div><button class="btn">احجز</button></div>`).join(''):emptyG(n)}
function emptyG(n){if(!CL.length)return `<div class="emp2"><h3>بنجهّز أول دكاترة على مرادك</h3><p class="mut">العيادات بتتضاف تدريجيًا. لو أنت دكتور أو عندك عيادة، انضم معانا وهتظهر هنا.</p><a class="btn pk" href="${joinUrl}" target="_blank" rel="noopener">انضم معانا</a></div>`;if(gv||mk||lc){const near=[...new Map(CL.flatMap(c=>c.branches).filter(b=>b.markaz_id&&(!gv||b.gov_id===gv)&&b.markaz_id!==mk).map(b=>[b.markaz_id,b])).values()].slice(0,5);
  return `<div class="emp2"><h3>مفيش دكاترة في المنطقة دي لسه</h3><p class="mut">جرب منطقة قريبة أو اعرض كل المحافظات.</p>${near.length?'<div class="sgs">'+near.map(b=>`<span onclick="setGeo({gov_id:'${esc(b.gov_id)}',markaz_id:'${esc(b.markaz_id)}'})">${esc(b.markaz_name)}</span>`).join('')+'</div>':''}<button class="btn" onclick="setGeo({})">كل المحافظات</button></div>`}
  return '<p class="empty" style="grid-column:1/-1">مفيش نتايج. جرب كلمة تانية.</p>'}
let S={};
const SK='mrdk_prog',mapUrl=b=>'https://www.google.com/maps/search/?api=1&query='+encodeURIComponent([b.address,b.city,'مصر'].filter(Boolean).join(' '));
function saveP(){try{sessionStorage.setItem(SK,JSON.stringify({c:S.c.id,branch:S.branch,date:S.date,time:S.time,step:S.step,name:S.name,phone:S.phone,reason:S.reason}))}catch(e){}}
function loadP(c){try{const p=JSON.parse(sessionStorage.getItem(SK)||'null');return p&&p.c===c.id?p:null}catch(e){return null}}
async function fetchTaken(){const today=cairoNow().date;let tk;try{tk=await rpc('taken_slots',{p_clinic:S.c.id,p_from:today,p_to:addDays(today,30)})}catch(e){tk=null}if(!Array.isArray(tk))return false;S.taken={};tk.forEach(r=>{(S.taken[r.d]=S.taken[r.d]||new Set()).add(r.t)});return true}
const isTaken=(d,t)=>!!(S.taken[d]&&S.taken[d].has(t));
function slotsFor(d){const c=S.c,t=cairoNow(),w=dow(d),res=[];c.schedules.filter(s=>s.branch_id===S.branch&&s.weekday===w).forEach(s=>{for(let m=tmin(s.start);m<tmin(s.end);m+=c.slot_minutes){const x=tm(m);if(d===t.date&&m<=t.min)continue;res.push(x)}});return res.sort()}
const freeSlots=d=>slotsFor(d).filter(t=>!isTaken(d,t));
const winEnd=()=>{const p=cairoNow().date.split('-').map(Number),Y=p[0],M=p[1],ny=M===12?Y+1:Y,nm=M===12?1:M+1,dim=new Date(Date.UTC(ny,nm,0,12)).getUTCDate();return ny+'-'+String(nm).padStart(2,'0')+'-'+String(dim).padStart(2,'0')};
function availDays(){const t=cairoNow(),out=new Set();if(!S.branch)return out;const end=winEnd();for(let i=0;i<=62;i++){const d=addDays(t.date,i);if(d>end)break;if(freeSlots(d).length)out.add(d)}return out}
function drawSkel(){app.innerHTML='<div class="cl"><div class="sk" style="height:90px"></div></div><div class="bx"><div class="sk" style="height:46px;margin-bottom:12px"></div><div class="sk" style="height:220px"></div></div>'}
async function clinic(c){document.title=c.doctor_name+' | مرادك';const p=loadP(c);
  S={c,branch:c.branches.length===1?c.branches[0].id:(p&&c.branches.some(b=>b.id===p.branch)?p.branch:null),date:p?.date||null,time:p?.time||null,step:p?.step||null,name:p?.name||'',phone:p?.phone||'',reason:p?.reason||'',taken:{},month:null,err:'',busy:false,ok:null};
  drawSkel();const ok=await fetchTaken();
  if(!ok){app.innerHTML='<button class="back" onclick="go(\'/\')">← كل الدكاترة</button><div class="empty">مقدرناش نحمل المواعيد دلوقتي.<br><button class="btn" style="margin-top:12px" onclick="route()">جرّب تاني</button></div>';return}
  if(S.date&&(S.date<cairoNow().date||S.date>winEnd())){S.date=null;S.time=null}
  if(S.date&&S.time&&(!S.branch||!freeSlots(S.date).includes(S.time))){S.time=null;if(!S.branch||!availDays().has(S.date))S.date=null}
  const need=S.c.branches.length>1&&!S.branch?'branch':'when';
  if(!S.step||need==='branch'||(S.step==='info'&&!S.time)||(S.step==='review'&&(!S.time||S.name.length<2)))S.step=need==='branch'?'branch':(S.time&&(S.step==='info'||S.step==='review')?S.step:'when');
  drawClinic()}
function nearestTxt(){if(!S.c.branches.length)return'';const o=slotList(S.c,30,isTaken,null,null,1)[0];if(!o)return'';return (o.i===0?'النهاردة':o.i===1?'بكرة':dlabel(o.d))+' الساعة '+t12(o.x)}
function drawClinic(){const c=S.c,nt=nearestTxt();
  app.innerHTML=`<button class="back" onclick="go('/')">← كل الدكاترة</button>
  <div class="cl"><div class="top"><div class="av" style="width:64px;height:64px;font-size:28px">${esc(c.doctor_name.replace('د. ','')[0])}${avImg(c)}</div><div><h2>${esc(c.doctor_name)}</h2><div class="sp">${esc(c.specialty)}</div></div></div>
  <div class="cb"><span>📍 ${esc(c.city)}</span><span>🕒 كشف كل ${c.slot_minutes} دقيقة</span><span>🏥 ${c.branches.length} ${c.branches.length>1?'فروع':'فرع'}</span></div>
  ${nt?`<div class="nr"><b>أقرب ميعاد متاح:</b> ${esc(nt)}</div>`:''}
  ${c.bio?`<p class="bio">${esc(c.bio)}</p>`:''}
  ${c.branches.length===1?`<div class="brl">${c.branches.map(b=>`<div class="bri"><div><b>${esc(b.name)}</b><div class="mut">${esc(b.address||b.city||'')}</div>${bLoc(b)?`<div class="mut">${esc(bLoc(b))}</div>`:''}${S.near&&S.near[b.id]!=null?`<div class="mut">تقريبًا ${S.near[b.id].toFixed(0)} كم (بالتقريب من وسط المنطقة)</div>`:''}</div><a href="${mapUrl(b)}" target="_blank" rel="noopener">الخريطة</a></div>`).join('')}</div>`:''}
  <div class="meta"><span>📞 ${esc(c.phone)}</span></div></div>
  <div class="bx" id="bx" role="region" aria-label="حجز موعد"></div>
  <div class="stk" id="stk"><div><small>أقرب ميعاد</small><b>${esc(nt||'غير متاح')}</b></div><button class="btn pk" onclick="document.getElementById('bx').scrollIntoView({behavior:'smooth'})">احجز</button></div>`;
  if('IntersectionObserver' in window){new IntersectionObserver(es=>{const s=$('#stk');if(s)s.classList.toggle('hide',es[0].isIntersecting)},{threshold:.15}).observe($('#bx'))}
  drawWiz()}
function steps(){return S.c.branches.length>1?[['branch','الفرع'],['when','الموعد'],['info','بياناتك'],['review','تأكيد']]:[['when','الموعد'],['info','بياناتك'],['review','تأكيد']]}
function drawWiz(first){const bx=$('#bx');if(!bx)return;saveP();const c=S.c;
  if(!c.branches.length||!c.schedules.length){bx.innerHTML='<div class="empty">العيادة لسه ما حددتش مواعيد. جرّب تاني قريب أو كلمهم على '+esc(c.phone)+'</div>';return}
  const st=steps(),ix=st.findIndex(x=>x[0]===S.step);
  let h='<ol class="stp" aria-label="خطوات الحجز">'+st.map((x,i)=>`<li class="${i<ix?'dn':i===ix?'on':''}" ${i===ix?'aria-current="step"':''}><span>${i<ix?'✓':i+1}</span>${x[1]}</li>`).join('')+'</ol><div class="stb">';
  if(S.step==='branch'){if(S.near){c.branches=[...c.branches].sort((a,b)=>(S.near[a.id]??1e9)-(S.near[b.id]??1e9))}h+='<h3>اختار الفرع</h3>'+(c.branches.some(b=>b.lat!=null)?'<button class="near" data-act="near">📍 أقرب فرع ليا</button>'+(S.nearMsg?`<div class="gl">${esc(S.nearMsg)}</div>`:''):'')+'<div class="brs">'+c.branches.map(b=>`<div class="brc ${b.id===S.branch?'on':''}" role="button" tabindex="0" data-b="${b.id}"><div><b>${esc(b.name)}</b><div class="mut">${esc(b.address||b.city||'')}</div></div><a href="${mapUrl(b)}" target="_blank" rel="noopener" class="mp">الخريطة</a></div>`).join('')+'</div>'}
  if(S.step==='when'){const days=availDays();
    if(!S.month||S.date&&S.date.slice(0,7)!==S.month&&false)S.month=(S.date||[...days][0]||cairoNow().date).slice(0,7);
    const b=c.branches.find(x=>x.id===S.branch);
    h+=`<h3>اختار اليوم والساعة</h3>${c.branches.length>1&&b?`<div class="mut" style="margin:-6px 0 10px">الفرع: <b>${esc(b.name)}</b> <a class="lk" data-act="chbr">تغيير</a></div>`:''}`;
    if(!days.size){h+='<div class="empty">مفيش مواعيد متاحة في الأيام الجاية في الفرع ده.</div>'}
    else{
      const [Y,M]=S.month.split('-').map(Number),first=new Date(Date.UTC(Y,M-1,1,12)),dim=new Date(Date.UTC(Y,M,0,12)).getUTCDate(),off=(first.getUTCDay()+1)%7,t=cairoNow(),tm0=t.date.slice(0,7),lim=winEnd().slice(0,7);
      h+=`<div class="cal"><div class="calh"><button aria-label="الشهر اللي بعده" data-mv="1" ${S.month>=lim?'disabled':''}>›</button><b>${MN[M-1]} ${Y}</b><button aria-label="الشهر اللي قبله" data-mv="-1" ${S.month<=tm0?'disabled':''}>‹</button></div><div class="calg">${['س','ح','ن','ث','ر','خ','ج'].map(x=>`<i>${x}</i>`).join('')}`;
      for(let i=0;i<off;i++)h+='<span></span>';
      for(let d=1;d<=dim;d++){const ds=S.month+'-'+String(d).padStart(2,'0'),av=days.has(ds);h+=`<button class="cd ${av?'':'na'} ${ds===S.date?'on':''} ${ds===t.date?'td':''}" ${av?`data-d="${ds}"`:'disabled'} aria-label="${dlabel(ds)}">${d}</button>`}
      h+='</div></div>';
      if(S.date){const all=[...new Set(slotsFor(S.date))];const fs=all.filter(x=>!isTaken(S.date,x));
        if(!fs.length){h+='<div class="empty">اليوم ده اتحجز بالكامل. اختار يوم تاني.</div>'}
        else{const rows=new Map();all.forEach(x=>{const hr=Math.floor(tmin(x)/60);if(!rows.has(hr))rows.set(hr,[]);rows.get(hr).push(x)});
          const per=Math.max(1,...[...rows.values()].map(a=>a.length));
          h+=`<div class="lbl">${dlabel(S.date)}</div><div class="slgrid" style="--n:${per}">`;
          [...rows.keys()].sort((a,b)=>a-b).forEach(hr=>{h+=`<div class="sh">${t12(String(hr).padStart(2,'0')+':00').replace(':00','')}</div>`;
            rows.get(hr).forEach(x=>{const tk=isTaken(S.date,x);h+=`<button class="slot ${tk?'na':''} ${x===S.time?'on':''}" ${tk?'disabled aria-disabled="true" title="محجوز"':`data-t="${x}"`}>${t12(x).replace(/ [صم]$/,'')}</button>`})});
          h+='</div><div class="slg"><span><i></i>متاح</span><span><i class="bk"></i>محجوز</span><span><i class="pk"></i>اخترتيه</span></div>'}}
      else h+='<div class="mut" style="margin-top:10px">اختار يوم من الأيام المتاحة.</div>'}}
  if(S.step==='info'){h+=`<h3>بياناتك</h3><div class="f"><input id="nm" placeholder="الاسم" autocomplete="name" maxlength="60" value="${esc(S.name)}"><input id="ph" placeholder="رقم الموبايل (01xxxxxxxxx)" inputmode="tel" autocomplete="tel" maxlength="14" value="${esc(S.phone)}"><textarea id="rs" rows="2" placeholder="سبب الزيارة (اختياري)" maxlength="200">${esc(S.reason)}</textarea></div><p class="mut" style="font-size:13px;margin-top:8px">من غير حساب. بياناتك بتظهر للعيادة دي بس.</p>`}
  if(S.step==='review'){const b=c.branches.find(x=>x.id===S.branch)||{};h+=`<h3>راجع حجزك</h3><div class="rv2"><div><span>الدكتور</span><b>${esc(c.doctor_name)}</b></div><div><span>الفرع</span><b>${esc(b.name||'')}${b.address?' - '+esc(b.address):''}</b></div><div><span>الموعد</span><b>${dlabel(S.date)} الساعة ${t12(S.time)}</b></div><div><span>الاسم</span><b>${esc(S.name)}</b></div><div><span>الموبايل</span><b dir="ltr" style="text-align:right">${esc(S.phone)}</b></div></div><p class="mut" style="font-size:13px;margin-top:8px">للتعديل أو الإلغاء بعد الحجز كلموا العيادة على ${esc(c.phone)}.</p>`}
  h+=(S.step==='review'&&TS_KEY?'<div id="ts" style="margin:10px 0"></div>':'')+`<div class="err${S.err?' on':''}" id="er" role="alert">${esc(S.err)}</div></div><div class="stf">${ix>0?'<button class="btn gh" data-act="back">رجوع</button>':'<span></span>'}${S.step==='info'?'<button class="btn" data-act="next">مراجعة الحجز</button>':S.step==='review'?`<button class="btn pk" id="go" data-act="go" ${S.busy?'disabled':''}>${S.busy?'جاري الحجز...':'تأكيد الحجز'}</button>`:''}</div>`;
  bx.innerHTML=h;S.err='';bindW()}
function readInfo(){S.name=($('#nm')?.value||'').trim();S.phone=($('#ph')?.value||'').trim();S.reason=$('#rs')?.value||''}
function prevStep(){const st=steps().map(x=>x[0]),i=st.indexOf(S.step);S.step=st[Math.max(0,i-1)]}
function bindW(){const bx=$('#bx');
  bx.querySelectorAll('[data-b]').forEach(e=>{const pick=()=>{S.branch=e.dataset.b;S.date=null;S.time=null;S.month=null;S.step='when';drawWiz()};e.onclick=ev=>{if(ev.target.closest('a'))return;pick()};e.onkeydown=ev=>{if(ev.key==='Enter'||ev.key===' '){ev.preventDefault();pick()}}});
  bx.querySelectorAll('[data-mv]').forEach(e=>e.onclick=()=>{const [Y,M]=S.month.split('-').map(Number),n=new Date(Date.UTC(Y,M-1+ +e.dataset.mv,1,12));S.month=n.toISOString().slice(0,7);drawWiz()});
  bx.querySelectorAll('.cd[data-d]').forEach(e=>e.onclick=async()=>{S.date=e.dataset.d;S.time=null;await fetchTaken();drawWiz();$('.lbl')?.scrollIntoView({behavior:'smooth',block:'nearest'})});
  bx.querySelectorAll('.slot').forEach(e=>e.onclick=()=>{S.time=e.dataset.t;S.step='info';drawWiz();$('#bx').scrollIntoView({behavior:'smooth'})});
  bx.querySelectorAll('[data-act]').forEach(e=>e.onclick=()=>{const a=e.dataset.act;
    if(a==='back'){readInfo();prevStep();drawWiz()}
    else if(a==='chbr'){S.step='branch';drawWiz()}
    else if(a==='next'){readInfo();if(S.name.length<2){S.err=ERR.name;return drawWiz()}if(!/^(\+?20|0)?1\d{9}$/.test(S.phone.replace(/[^\d+]/g,''))){S.err=ERR.phone;return drawWiz()}S.step='review';drawWiz()}
    else if(a==='go')submit()})}
const ERR={name:'اكتب اسمك (حرفين على الأقل)',phone:'رقم الموبايل غلط، لازم يبدأ بـ 01 وفيه 11 رقم',taken:'الميعاد ده اتحجز لسه، اختار ميعاد تاني',slot:'الميعاد ده مش متاح',date:'الميعاد ده فات أو بعيد قوي',limit:'عندك 3 حجوزات جاية بالفعل على الرقم ده',clinic:'العيادة مش متاحة دلوقتي',captcha:'التحقق فشل، جرّب تاني',window:'الحجز متاح للشهر الحالي والشهر اللي بعده بس. اختار يوم من التقويم.',busy:'في ضغط على الحجز دلوقتي، جرّب بعد شوية'};
async function submit(){if(S.busy)return;S.busy=true;drawWiz();const c=S.c;
  if(TS_KEY&&!S.ts){S.busy=false;S.err='اتأكد الأول إنك مش روبوت';drawWiz();return}
  let r;try{const rs=await fetch('/api/book',{method:'POST',headers:await bhdr(),body:JSON.stringify({token:S.ts,p_clinic:c.id,p_branch:S.branch,p_name:S.name,p_phone:S.phone,p_reason:S.reason,p_date:S.date,p_time:S.time})});r=await rs.json()}catch(e){r={ok:false}}
  S.ts=null;
  S.busy=false;
  if(!r||!r.ok){S.err=(r&&r.msg)||ERR[r&&r.error]||'حصلت مشكلة في الاتصال، جرّب تاني';if(r&&r.error==='taken'){await fetchTaken();S.time=null;S.step='when'}else if(r&&r.error==='name'){S.step='info'}else if(r&&r.error==='phone'){S.step='info'}drawWiz();return}
  try{sessionStorage.removeItem(SK)}catch(e){}
  const b=c.branches.find(x=>x.id===S.branch)||{};const wa='https://wa.me/'+waNum(c.phone)+'?text='+encodeURIComponent('السلام عليكم، أنا '+S.name+' وعندي حجز يوم '+dlabel(S.date)+' الساعة '+t12(S.time)+(r.ref?' (رقم الحجز '+r.ref+')':''));
  const dt=S.date.replace(/-/g,'')+'T'+S.time.replace(':','')+'00',em=tm(tmin(S.time)+c.slot_minutes),de=S.date.replace(/-/g,'')+'T'+em.replace(':','')+'00';
  const ics='data:text/calendar;charset=utf-8,'+encodeURIComponent(['BEGIN:VCALENDAR','VERSION:2.0','PRODID:-//Moradak//AR','BEGIN:VEVENT','UID:'+(r.ref||dt)+'@moradak','DTSTAMP:'+new Date().toISOString().replace(/[-:]/g,'').slice(0,15)+'Z','DTSTART;TZID=Africa/Cairo:'+dt,'DTEND;TZID=Africa/Cairo:'+de,'SUMMARY:موعد عند '+c.doctor_name,'LOCATION:'+(b.address||b.name||''),'END:VEVENT','END:VCALENDAR'].join('\r\n'));
  $('#stk')?.remove();
  $('#bx').innerHTML=`<div class="ok"><div class="ck">✓</div><h3>تم تأكيد حجزك</h3>${r.ref?`<div class="rf"><small>رقم الحجز</small><b>${esc(r.ref)}</b></div>`:''}<div class="sum"><div><b>${esc(c.doctor_name)}</b></div><div>${dlabel(S.date)} الساعة ${t12(S.time)}</div><div>${esc(b.name||'')}${b.address?' - '+esc(b.address):''}</div></div>
  <p>احتفظ برقم الحجز. للتعديل أو الإلغاء كلموا العيادة على ${esc(c.phone)}</p>${sess()?'':'<div class="gl" style="margin:10px 0 4px">عايز تشوف حجوزاتك في أي وقت وتلاقيها على موبايلك؟ <a href="/me" onclick="event.preventDefault();go(\'/me\')" style="color:var(--teal);font-weight:700">سجّل بجوجل</a></div>'}<div class="row"><a class="btn" href="${wa}" target="_blank" rel="noopener">كلم العيادة واتساب</a><a class="btn gh" href="${ics}" download="moradak-booking.ics">أضف للتقويم</a>${b.address?`<a class="btn gh" href="${mapUrl(b)}" target="_blank" rel="noopener">الخريطة</a>`:''}<button class="btn gh" onclick="go('/')">الرئيسية</button></div></div>`;$('#bx').scrollIntoView({behavior:'smooth'})}
const BUILD='v107-20261212204642';
if('serviceWorker' in navigator)navigator.serviceWorker.register('/sw.js',{updateViaCache:'none'}).then(r=>{try{r.update()}catch(e){}}).catch(()=>{});
(function(){try{var now=Date.now(),last=0;try{last=parseInt(sessionStorage.getItem('mrdk.build.ts')||'0',10)||0}catch(e){last=0}fetch('/version.json',{cache:'no-store'}).then(function(r){return r.json()}).then(function(j){  if(!j||!j.build||j.build===BUILD)return;  if(now-last<600000)return;  try{sessionStorage.setItem('mrdk.build.ts',String(now))}catch(e){}  var done=function(){location.reload()};  var p=(window.caches&&caches.keys)?caches.keys().then(function(ks){return Promise.all(ks.map(function(k){return caches.delete(k)}))}):Promise.resolve();  p.then(function(){if(navigator.serviceWorker&&navigator.serviceWorker.getRegistrations){return navigator.serviceWorker.getRegistrations().then(function(rs){return Promise.all(rs.map(function(r){return r.unregister()}))})}}).catch(function(){}).then(done);}).catch(function(){})}catch(e){}})();
/* ---------- patient accounts: Google sign-in + my appointments ---------- */
const AUTH_KEY='mrdk.auth',PK_KEY='mrdk.pkce',REDIR=()=>location.origin+'/me';
function sess(){try{return JSON.parse(localStorage.getItem(AUTH_KEY)||'null')}catch(e){return null}}
function setSess(o){try{o?localStorage.setItem(AUTH_KEY,JSON.stringify(o)):localStorage.removeItem(AUTH_KEY)}catch(e){}}
const PF_KEY='mrdk.pf';
function pfCache(){try{const v=localStorage.getItem(PF_KEY)||'';const u=famUid()||'';const i=v.indexOf('|');const cu=i>0?v.slice(0,i):'';if(!u||cu!==u)return null;return JSON.parse(v.slice(i+1))}catch(e){return null}}
function pfSave(p){try{const u=famUid()||'';localStorage.setItem(PF_KEY,u+'|'+JSON.stringify(p||{}))}catch(e){}}
async function pfGet(){const c=pfCache();if(c)return c;
  const uid=await myUid();if(!uid)return null;
  try{const t=await token();const r=await fetch(SB+'/rest/v1/user_profiles?user_id=eq.'+uid+'&select=gender,full_name,age,phone,height_cm,marital,pregnant,onboarded_at,weight_goal',{headers:{apikey:KEY,authorization:'Bearer '+t}});
    const j=await r.json();if(Array.isArray(j)&&j[0]){pfSave(j[0]);return j[0]}}catch(e){}
  return null}
async function pfSet(patch){const uid=await myUid();if(!uid)return false;
  const body=patch||{};
  try{const t=await token();if(!t)return false;
    const H={apikey:KEY,authorization:'Bearer '+t,'content-type':'application/json',Prefer:'return=representation'};
    const up=await fetch(SB+'/rest/v1/user_profiles?user_id=eq.'+uid,{method:'PATCH',headers:H,body:JSON.stringify(body)});
    if(up.ok){let j=null;try{j=await up.json()}catch(e){}
      if(Array.isArray(j)&&j.length){pfSave(Object.assign(pfCache()||{},j[0]));return true}}
    const row=Object.assign({user_id:uid},body);
    if(!row.gender)return false;
    const ins=await fetch(SB+'/rest/v1/user_profiles',{method:'POST',headers:Object.assign({Prefer:'resolution=merge-duplicates,return=representation'},H),body:JSON.stringify(row)});
    if(!ins.ok)return false;
    let j2=null;try{j2=await ins.json()}catch(e){}
    pfSave(Object.assign(pfCache()||{},(Array.isArray(j2)&&j2[0])||row));return true}catch(e){return false}}
async function myUid(){const s=sess();if(!s)return null;if(s.uid)return s.uid;
  const t=await token();if(!t)return null;
  try{const r=await fetch(SB+'/auth/v1/user',{headers:{apikey:KEY,authorization:'Bearer '+t}});const j=await r.json();
    if(j&&j.id){const c=sess()||{};c.uid=j.id;if(!c.email&&j.email)c.email=j.email;setSess(c);return j.id}}catch(e){}
  return null}
async function getGender(){const p=await pfGet();return (p&&p.gender)||''}
async function setGender(g){if(g!=='male'&&g!=='female')return false;return await pfSet({gender:g})}
function genderHtml(){return '<div class="acc"><h1>قبل ما نكمل</h1>'
  +'<p class="sub">اختار مرة واحدة بس، وده اللي هيحدد الشاشات اللي تظهرلك.</p>'
  +'<div class="bk"><div class="t" style="margin:0 0 10px"><b>انت مين؟</b></div>'
  +'<div style="display:flex;gap:10px"><button class="btn gh" id="gn_m" style="flex:1">ذكر</button><button class="btn gh" id="gn_f" style="flex:1">أنثى</button></div>'
  +'<div class="err" id="gn_e"></div></div>'
  +'<div class="note">مش بنستخدم ده غير إننا نعرضلك الشاشات اللي تخصك. تقدر تطلب تغييره في أي وقت.</div></div>'}
async function genderBind(){const m=document.getElementById('gn_m'),f=document.getElementById('gn_f'),e=document.getElementById('gn_e');
  const pick=async g=>{m.disabled=f.disabled=true;
    const ok=await setGender(g);
    if(!ok){e.textContent='مش اتحفظ، جرّب تاني.';e.classList.add('on');m.disabled=f.disabled=false;return}
    me()};
  if(m)m.onclick=()=>pick('male'); if(f)f.onclick=()=>pick('female')}
function b64u(buf){let s='';const b=new Uint8Array(buf);for(let i=0;i<b.length;i++)s+=String.fromCharCode(b[i]);return btoa(s).replace(/\+/g,'-').replace(/\//g,'_').replace(/=+$/,'')}
async function token(){const s=sess();if(!s)return null;
  if(s.at&&s.exp&&s.exp>Date.now()+90000)return s.at;
  if(!s.rt){setSess(null);return null}
  try{const r=await fetch(SB+'/auth/v1/token?grant_type=refresh_token',{method:'POST',headers:{apikey:KEY,'content-type':'application/json'},body:JSON.stringify({refresh_token:s.rt})});const j=await r.json();
    if(!j||!j.access_token){setSess(null);return null}
    const n={at:j.access_token,rt:j.refresh_token||s.rt,exp:Date.now()+(j.expires_in||3600)*1000,email:(j.user&&j.user.email)||s.email||''};setSess(n);return n.at}catch(e){return null}}
async function bhdr(){const h={'apikey':KEY,'content-type':'application/json'};const t=await token();if(t)h.authorization='Bearer '+t;return h}
async function signIn(){const v=b64u(crypto.getRandomValues(new Uint8Array(32)));
  let q='?provider=google&redirect_to='+encodeURIComponent(REDIR());
  try{localStorage.setItem(PK_KEY,v);const h=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(v));q+='&code_challenge='+b64u(h)+'&code_challenge_method=s256'}catch(e){}
  location.href=SB+'/auth/v1/authorize'+q}
async function authReturn(){let err='';
  if(location.hash&&location.hash.indexOf('access_token=')>-1){const h=new URLSearchParams(location.hash.slice(1));
    if(h.get('access_token')){if(h.get('type')==='recovery')try{sessionStorage.setItem('mrdk.rec','1')}catch(e){}setSess({at:h.get('access_token'),rt:h.get('refresh_token')||'',exp:Date.now()+(+h.get('expires_in')||3600)*1000,email:''});history.replaceState(null,'','/me');return ''}}
  if(location.hash&&location.hash.indexOf('error_description=')>-1)err=new URLSearchParams(location.hash.slice(1)).get('error_description')||'error';
  const sp=new URLSearchParams(location.search);
  if(sp.get('error_description'))err=sp.get('error_description');
  if(sp.get('code')){const v=localStorage.getItem(PK_KEY)||'';
    try{const r=await fetch(SB+'/auth/v1/token?grant_type=pkce',{method:'POST',headers:{apikey:KEY,'content-type':'application/json'},body:JSON.stringify({auth_code:sp.get('code'),code_verifier:v})});const j=await r.json();
      if(j&&j.access_token){setSess({at:j.access_token,rt:j.refresh_token||'',exp:Date.now()+(j.expires_in||3600)*1000,email:(j.user&&j.user.email)||''});history.replaceState(null,'','/me');return ''}
      err=(j&&(j.msg||j.error_description))||'error'}catch(e){err='net'}}
  return err}
const EM_ERR=m=>{m=String(m||'').toLowerCase();return m.includes('not confirmed')?'لازم تأكدي الإيميل الأول من الرسالة اللي وصلتك.':m.includes('invalid login')||m.includes('invalid_credentials')?'الإيميل أو كلمة المرور غلط.':m.includes('already')?'الإيميل ده مسجل قبل كده. جرّبي تسجيل الدخول أو "نسيت كلمة المرور".':m.includes('rate')||m.includes('seconds')?'محاولات كتير. استني شوية وجرّبي تاني.':m.includes('password')?'كلمة المرور لازم تكون 8 حروف على الأقل.':'حصلت مشكلة. جرّبي تاني.'};

function mailModal(email){
  const old=document.getElementById('mrdk-mail'); if(old&&old.parentNode)old.parentNode.removeChild(old);
  const w=document.createElement('div'); w.id='mrdk-mail';
  w.innerHTML='<div class="card" role="dialog" aria-modal="true" aria-labelledby="mrdk-mail-t">'
    +'<h2 id="mrdk-mail-t">بعتنا لك رسالة تأكيد</h2>'
    +'<p style="font-size:13.5px;line-height:1.7;color:#1B2B45;margin:0 0 8px">افتح الإيميل واضغط على اللينك اللي فيه، وبعدها بياناتك هتتحفظ على حسابك تلقائي.</p>'
    +'<p style="font-size:13.5px;font-weight:800;color:#1B2B45;margin:0 0 8px;direction:ltr;word-break:break-all">'+esc(email||'')+'</p>'
    +'<p style="font-size:12.5px;line-height:1.7;color:#5b6b7a;margin:0">لو مجتش في الدقيقتين، بص في الـSpam أو ابعتها تاني من الشاشة اللي ورا.</p>'
    +'<button type="button" class="b" data-ok>تمام</button></div>';
  document.body.appendChild(w);
  const close=()=>{if(w.parentNode)w.parentNode.removeChild(w);document.removeEventListener('keydown',onkey)};
  const onkey=e=>{if(e.key==='Escape')close()};
  w.addEventListener('click',e=>{if(e.target===w||(e.target.closest&&e.target.closest('[data-ok]')))close()});
  document.addEventListener('keydown',onkey);
  const b=w.querySelector('[data-ok]'); if(b){try{b.focus({preventScroll:true})}catch(e){}}
}
window.mailModal=mailModal;
(function(){try{const el=document.getElementById('bstamp');if(el)el.textContent='نسخة '+BUILD;}catch(e){}
 setTimeout(function(){try{const el=document.getElementById('bstamp');if(el&&!el.textContent)el.textContent='نسخة '+BUILD;}catch(e){}},600);})();
async function emailAuth(kind,email,pw){const H={apikey:KEY,'content-type':'application/json'};
  try{if(kind==='in'){const r=await fetch(SB+'/auth/v1/token?grant_type=password',{method:'POST',headers:H,body:JSON.stringify({email,password:pw})});const j=await r.json();
      if(j&&j.access_token){setSess({at:j.access_token,rt:j.refresh_token||'',exp:Date.now()+(j.expires_in||3600)*1000,email:(j.user&&j.user.email)||email});return {ok:true}}const cd=String((j&&(j.error_code||j.msg||j.error_description))||'');return {ok:false,msg:EM_ERR(cd),bad:/invalid|credential/i.test(cd),needConfirm:/not confirmed|email_not_confirmed/i.test(cd)}}
    if(kind==='up'){const r=await fetch(SB+'/auth/v1/signup?redirect_to='+encodeURIComponent(REDIR()),{method:'POST',headers:H,body:JSON.stringify({email,password:pw})});const j=await r.json();
      if(j&&j.access_token){setSess({at:j.access_token,rt:j.refresh_token||'',exp:Date.now()+(j.expires_in||3600)*1000,email});return {ok:true}}
      if(j&&(j.id||(j.user&&j.user.id))&&!j.error_code)return {ok:true,confirm:true};return {ok:false,msg:EM_ERR(j&&(j.error_code||j.msg))}}
    if(kind==='rec'){const r=await fetch(SB+'/auth/v1/recover?redirect_to='+encodeURIComponent(REDIR()),{method:'POST',headers:H,body:JSON.stringify({email})});return r.ok?{ok:true}:{ok:false,msg:EM_ERR('rate')}}
  }catch(e){return {ok:false,msg:'مفيش اتصال بالإنترنت.'}}}
const EYE_OFF='<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>';
const EYE_ON='<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 3l18 18"/><path d="M10.6 5.2A9.7 9.7 0 0 1 12 5c6.4 0 10 7 10 7a17 17 0 0 1-3.2 4.2"/><path d="M6.6 6.6A17 17 0 0 0 2 12s3.6 7 10 7a9.9 9.9 0 0 0 4.3-.9"/><path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg>';
function emailBox(){return '<div class="bk" style="margin:14px 0"><div class="t" style="margin:0 0 8px"><b>أو بالإيميل وكلمة المرور</b></div><div style="display:grid;gap:10px">'
  +'<div><input id="ea_e" class="ei" type="email" placeholder="الإيميل" autocomplete="email" dir="ltr"><div class="err" id="ea_e_err"></div></div>'
  +'<div><div class="fld"><input id="ea_p" class="ei" type="password" placeholder="كلمة المرور" autocomplete="current-password" dir="ltr"><button class="eye" id="ea_eye" type="button" aria-label="إظهار كلمة المرور" aria-pressed="false">'+EYE_OFF+'</button></div><div class="err" id="ea_p_err"></div></div>'
  +'<button class="btn" id="ea_in">دخول</button>'
  +'<button class="btn gh" id="ea_rc" style="justify-self:start;font-size:13px">نسيت كلمة المرور</button>'
  +'<button class="btn gh" id="ea_rs" style="display:none">ابعتيلي رسالة التأكيد تاني</button>'
  +'<div class="note" id="ea_m" style="display:none"></div>'
  +'</div></div>'
  +'<p class="sub" style="text-align:center;margin:0 0 8px">مش معانا في مرادك؟ <a href="/join" onclick="event.preventDefault();go(\'/join\')" style="color:var(--teal);font-weight:800">اعمل حساب</a></p>'}
function emailBind(){
  const E=document.getElementById('ea_e'),P=document.getElementById('ea_p');
  const EE=document.getElementById('ea_e_err'),PE=document.getElementById('ea_p_err');
  const M=document.getElementById('ea_m'),RS=document.getElementById('ea_rs');
  const clr=()=>{EE.textContent='';EE.classList.remove('on');PE.textContent='';PE.classList.remove('on');E.classList.remove('bad');P.classList.remove('bad');M.style.display='none'};
  const eErr=t=>{EE.textContent=t;EE.classList.add('on');E.classList.add('bad');E.focus()};
  const pErr=t=>{PE.textContent=t;PE.classList.add('on');P.classList.add('bad');P.focus()};
  const note=t=>{M.style.display='';M.textContent=t};
  const val=()=>({e:E.value.trim(),p:P.value});
  const eye=document.getElementById('ea_eye');
  eye.onclick=()=>{const on=P.type==='password';P.type=on?'text':'password';eye.innerHTML=on?EYE_ON:EYE_OFF;eye.setAttribute('aria-pressed',on?'true':'false');eye.setAttribute('aria-label',on?'إخفاء كلمة المرور':'إظهار كلمة المرور');P.focus()};
  const left=()=>Math.max(0,60000-(Date.now()-(+(localStorage.getItem('mrdk.rcs')||0))));
  const rsTick=()=>{const w=left();if(w>0){RS.disabled=true;RS.textContent='ابعتيلي رسالة التأكيد تاني ('+Math.ceil(w/1000)+' ث)';setTimeout(rsTick,1000)}else{RS.disabled=false;RS.textContent='ابعتيلي رسالة التأكيد تاني'}};
  const showRs=e=>{RS.style.display='';RS.dataset.e=e;rsTick();try{RS.scrollIntoView({block:'center',behavior:'smooth'})}catch(x){}};
  RS.onclick=async()=>{if(left()>0)return;const e=RS.dataset.e||E.value.trim();if(!e)return eErr('اكتبي الإيميل');
    RS.disabled=true;
    try{const r=await fetch(SB+'/auth/v1/resend',{method:'POST',headers:{apikey:KEY,'content-type':'application/json'},body:JSON.stringify({type:'signup',email:e})});
      if(r.ok){localStorage.setItem('mrdk.rcs',String(Date.now()));note('بعتناها تاني على '+e+'. لو مش لاقياها بصي في الـ Spam.')}
      else{let j=null;try{j=await r.json()}catch(x){}note(EM_ERR(j&&(j.error_code||j.msg||j.error_description)))}
    }catch(x){note('مفيش اتصال بالإنترنت.')}
    rsTick()};
  document.getElementById('ea_in').onclick=async()=>{clr();const{e,p}=val();
    if(!e)return eErr('اكتبي الإيميل');
    if(!p)return pErr('اكتبي كلمة المرور');
    const b=document.getElementById('ea_in');b.disabled=true;const r=await emailAuth('in',e,p);b.disabled=false;
    if(r.ok)return go('/me');
    if(r.bad){pErr('الإيميل أو كلمة المرور غلط.');return}
    if(r.needConfirm){note(r.msg);return showRs(e)}
    note(r.msg)};
  document.getElementById('ea_rc').onclick=async()=>{clr();const{e}=val();if(!e)return eErr('اكتبي الإيميل الأول');
    const r=await emailAuth('rec',e);note(r.ok?'لو الإيميل ده مسجل عندنا، هتوصلك رسالة فيها رابط لتغيير كلمة المرور.':r.msg)};
}
function recoveryForm(){app.innerHTML='<div class="acc"><h1>كلمة مرور جديدة</h1><div style="display:grid;gap:8px;margin-top:12px"><input id="rp1" type="password" placeholder="كلمة المرور الجديدة (8 حروف على الأقل)" autocomplete="new-password" dir="ltr"><button class="btn" id="rp_b">حفظ</button><div class="note" id="rp_m" style="display:none"></div></div></div>';
  document.getElementById('rp_b').onclick=async()=>{const p=document.getElementById('rp1').value,m=document.getElementById('rp_m');m.style.display='';if(p.length<8){m.textContent='كلمة المرور 8 حروف على الأقل';return}
    const t=await token();try{const r=await fetch(SB+'/auth/v1/user',{method:'PUT',headers:{apikey:KEY,authorization:'Bearer '+t,'content-type':'application/json'},body:JSON.stringify({password:p})});if(r.ok){try{sessionStorage.removeItem('mrdk.rec')}catch(e){}me()}else m.textContent='مقدرناش نحفظها. اطلبي رابط جديد.'}catch(e){m.textContent='مفيش اتصال'}}}
async function urpc(fn,body){const t=await token();if(!t)return null;
  try{const r=await fetch(SB+'/rest/v1/rpc/'+fn,{method:'POST',headers:{apikey:KEY,authorization:'Bearer '+t,'content-type':'application/json'},body:JSON.stringify(body||{})});return await r.json()}catch(e){return null}}
const HURL=()=>SB+'/rest/v1/patient_health';
async function hcall(method,qs,body,extra){const t=await token();if(!t)return null;try{const r=await fetch(HURL()+(qs||''),{method,headers:Object.assign({apikey:KEY,authorization:'Bearer '+t,'content-type':'application/json'},extra||{}),body:body?JSON.stringify(body):undefined});if(!r.ok)return null;return r.status===204||r.status===201?[]:await r.json()}catch(e){return null}}
async function hget(){const j=await hcall('GET','?select=mode,last_period,cycle_len');return Array.isArray(j)?(j[0]||false):null}
const dfs=(a,b)=>Math.round((Date.parse(a+'T12:00:00Z')-Date.parse(b+'T12:00:00Z'))/864e5);
const HNOTE='<div class="note">معلومات استرشادية بس ومش بديل عن رأي الدكتورة. التواريخ تقديرية. بياناتك الصحية دي ليكي إنتي بس: مش بتتشارك مع أي عيادة ومحدش بيشوفها غيرك.</div>';

function ringSvg(w,days){const C=2*Math.PI*52,f=Math.max(.02,Math.min(1,days/280));
  return '<div class="pgc"><svg class="ring" viewBox="0 0 120 120" role="img" aria-label="الأسبوع '+w+' من 40"><defs><linearGradient id="rg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#2FBBBB"/><stop offset="1" stop-color="#E7708F"/></linearGradient></defs>'
  +'<circle cx="60" cy="60" r="52" fill="#F1FBFC" stroke="#D9EEF0" stroke-width="9"/>'
  +'<circle class="rp" cx="60" cy="60" r="52" fill="none" stroke="url(#rg)" stroke-width="9" stroke-linecap="round" stroke-dasharray="'+C.toFixed(1)+'" stroke-dashoffset="'+C.toFixed(1)+'" data-off="'+(C*(1-f)).toFixed(1)+'" transform="rotate(-90 60 60)"/>'
  +'<circle class="gl" cx="60" cy="40" r="26" fill="#FFF1F5"/>'
  +'<g class="bb"><path d="M42 66c2-8 10-12 18-12s16 4 18 12c-4 5-10 7-18 7s-14-2-18-7z" fill="#BFEAEA"/><path d="M46 63q14 8 28 0" fill="none" stroke="#2FBBBB" stroke-width="1.6" stroke-linecap="round"/>'
  +'<circle cx="60" cy="42" r="17" fill="#FFE2D2"/><path d="M56 25q4-5 9-1q-3 0-4 3q-3-2-5-2z" fill="#B8785A"/>'
  +'<path d="M52 42q2.5 2.5 5 0M63 42q2.5 2.5 5 0" fill="none" stroke="#5B3B30" stroke-width="1.6" stroke-linecap="round"/>'
  +'<circle cx="50.5" cy="47" r="2.8" fill="#F7A3B7" opacity=".8"/><circle cx="69.5" cy="47" r="2.8" fill="#F7A3B7" opacity=".8"/>'
  +'<path d="M56.5 49q3.5 3 7 0" fill="none" stroke="#C4577A" stroke-width="1.5" stroke-linecap="round"/></g>'
  +'<text x="60" y="91" text-anchor="middle" font-size="19" font-weight="800" fill="#1B2B45" font-family="inherit">'+w+'</text>'
  +'<text x="60" y="102" text-anchor="middle" font-size="7.5" font-weight="700" fill="#5C6F82" font-family="inherit">أسبوع من 40</text></svg></div>'}
function prepCard(){
  return '<div class="bk" style="margin-bottom:12px;border-color:#d9f2f2;background:linear-gradient(180deg,#F4FDFD,#fff)"><div class="h"><b>خطة استعداد للحمل</b><span class="tag">قبل الحمل</span></div>'
   +'<div class="t">• فوليك أسيد ٤٠٠ ميكروجرام يوميًا، واستشيري دكتورتك قبل أي مكمل.</div>'
   +'<div class="t">• سجّلي أول يوم في الدورة، والتواريخ تحت بتحسب أيام التبويض المتوقعة.</div>'
   +'<div class="t">• تحليل دم شامل وفيتامين د قبل ما تحاولي، لو مقدور عليه.</div>'
   +'<div class="t">• لو الدورة مش منتظمة أو بتتأخر، كلمي دكتورة نساء الأول.</div>'
   +'<p style="margin:10px 0 0"><button class="btn gh" data-hact="book">احجزي استشارة قبل الحمل</button></p></div>'}
function healthHtml(h,today){
  const prep=(PFN&&PFN.gender==='female'&&PFN.marital==='married'&&PFN.pregnant===false)?prepCard():'';
  const bookBtn='<p style="margin:12px 0 0"><button class="btn" data-hact="book">احجزي ميعاد متابعة</button></p>';
  const ed='<button class="btn gh" data-hact="edit" style="padding:6px 12px;font-size:13px">تعديل</button> <button class="btn gh" data-hact="del" style="padding:6px 12px;font-size:13px">امسحي بياناتي الصحية</button>';
  if(!h)return (IN_ME?'':'<h2>صحتي</h2>')+(IN_ME?'':wcard())+prep+'<div class="bk"><div class="t" style="margin:0 0 10px">تقدري تتابعي دورتك أو حملك هنا، وبتفضل خاصة بيكي إنتي بس.</div><div style="display:flex;gap:8px;flex-wrap:wrap"><button class="btn" data-hact="start" data-m="cycle">متابعة الدورة</button><button class="btn" data-hact="start" data-m="pregnancy">متابعة الحمل</button></div></div>'+HNOTE;
  const lp=h.last_period;let o='';
  if(h.mode==='pregnancy'){const days=dfs(today,lp),w=Math.floor(days/7),d=days%7,edd=addDays(lp,280);
    if(days<0||days>300)o='<div class="t">التاريخ اللي سجلتيه مش منطقي لمتابعة حمل. عدّليه.</div>';
    else{const tri=w<14?'الأول':w<28?'التاني':'التالت';const VW=[8,12,16,20,24,28,30,32,34,36,37,38,39,40];const nv=VW.find(x=>addDays(lp,x*7)>=today);
      o='<div class="pgr">'+ringSvg(w,days)+'<div class="pgt"><div class="h"><b>الحمل: الأسبوع '+w+(d?' و'+d+' أيام':'')+'</b><span class="tag">الثلث '+tri+'</span></div><div class="t">تاريخ الولادة المتوقع: '+dlabel(edd)+' ('+Math.max(0,dfs(edd,today))+' يوم فاضل)</div>'
        +(nv?'<div class="t">ميعاد المتابعة الجاي المقترح: تقريبًا الأسبوع '+nv+' ('+dlabel(addDays(lp,nv*7))+')</div>':'<div class="t">قربتي من الولادة. اتابعي مع دكتورتك بشكل أسبوعي.</div>')
        +'<div class="t">لو حسّيتي بنزيف أو ألم شديد أو قلّت حركة الجنين، اتصلي بدكتورتك أو روحي الطوارئ فورًا.</div>'+bookBtn+'</div></div>'}
  }else{const len=h.cycle_len||28;let nx=addDays(lp,len),late=false;if(dfs(today,lp)>len*3){o='<div class="t">آخر دورة مسجلة قديمة. سجّلي أول يوم في دورتك الأخيرة.</div>'}
    else{while(nx<today){nx=addDays(nx,len);late=true}const ov=addDays(nx,-14),f1=addDays(ov,-5),f2=addDays(ov,1),left=dfs(nx,today);
      const inF=today>=f1&&today<=f2;
      o='<div class="h"><b>متابعة الدورة</b>'+(inF?'<span class="tag">فترة الخصوبة المتوقعة</span>':left<=3?'<span class="tag">الدورة قربت</span>':'')+'</div>'
        +'<div class="t">الدورة الجاية متوقعة: '+dlabel(nx)+(left>0?' (بعد '+left+' يوم)':' (النهارده)')+'</div>'
        +'<div class="t">الإباضة المتوقعة: '+dlabel(ov)+'، وفترة الخصوبة من '+dlabel(f1)+' لـ '+dlabel(f2)+'</div>'
        +(late?'<div class="t">لو الدورة جت بالفعل، سجّلي أول يوم فيها من الزرار تحت.</div>':'')
        +'<div class="t">طول الدورة المحسوب: '+len+' يوم. أول يوم في آخر دورة: '+dlabel(lp)+'</div>'
        +'<p style="margin:12px 0 0"><button class="btn gh" data-hact="today">الدورة بدأت النهارده</button></p>'+bookBtn}}
  return (IN_ME?'':'<h2>صحتي</h2>'+wcard())+prep+'<div class="bk">'+o+'<div style="margin-top:12px">'+ed+'</div></div>'+HNOTE}
function healthForm(m,today,h){const pg=m==='pregnancy';
  return (IN_ME?'':'<h2>صحتي</h2>')+'<div class="bk"><div class="t" style="margin:0 0 8px"><b>'+(pg?'متابعة الحمل':'متابعة الدورة')+'</b></div><div class="t" style="margin:0 0 8px">'+(pg?'اكتبي تاريخ أول يوم في آخر دورة قبل الحمل.':'اكتبي تاريخ أول يوم في آخر دورة.')+'</div>'
  +'<div style="display:grid;gap:8px"><input type="date" id="h_d" max="'+today+'" min="'+addDays(today,pg?-300:-120)+'" value="'+esc(h&&h.last_period||'')+'" style="padding:10px;border:1px solid var(--line);border-radius:12px;font-family:inherit">'
  +(pg?'':'<label class="t" style="margin:0">طول الدورة بالأيام (عادةً 28)</label><input type="number" id="h_l" min="21" max="45" value="'+esc(h&&h.cycle_len||28)+'" style="padding:10px;border:1px solid var(--line);border-radius:12px;font-family:inherit">')
  +'<button class="btn" id="h_s" data-m="'+m+'">حفظ</button><button class="btn gh" data-hact="cancel">إلغاء</button><div id="h_m" class="t" style="margin:0"></div></div></div>'+HNOTE}
async function healthBind(box,h,today){
  requestAnimationFrame(()=>requestAnimationFrame(()=>box.querySelectorAll('.rp').forEach(e=>{e.style.strokeDashoffset=e.dataset.off})));
  const redraw=async()=>{const x=await hget();box.innerHTML=healthHtml(x,today);healthBind(box,x,today);const mb=document.getElementById('hmd');if(mb){if(x&&x.mode==='pregnancy'){const y=await mget();if(y!==null){const nw=cairoNow();mb.innerHTML=medsHtml(y,nw);medsBind(mb,nw)}}else mb.innerHTML=''}};
  const save=async(m,d,l)=>{const r=await hcall('POST','?on_conflict=user_id',{mode:m,last_period:d,cycle_len:l,updated_at:new Date().toISOString()},{Prefer:'resolution=merge-duplicates,return=minimal'});return r!==null};
  box.querySelectorAll('[data-hact]').forEach(b=>b.onclick=async()=>{const a=b.dataset.hact;
    if(a==='book')return go('/');
    if(a==='start'){box.innerHTML=healthForm(b.dataset.m,today,null);return healthBind(box,null,today)}
    if(a==='edit'){box.innerHTML=healthForm(h.mode,today,h);return healthBind(box,h,today)}
    if(a==='cancel')return redraw();
    if(a==='today'){b.disabled=true;await save('cycle',today,h.cycle_len||28);return redraw()}
    if(a==='del'){if(!confirm('هتمسحي كل بياناتك الصحية (الدورة والحمل والأدوية) نهائيًا؟ مش هينفع ترجعيها.'))return;b.disabled=true;await mcall('DELETE','?user_id=not.is.null');const r=await hcall('DELETE','?user_id=not.is.null');if(r===null){alert('مش حصل، جرّبي تاني');b.disabled=false;return}return redraw()}});
  const s=box.querySelector('#h_s');if(s)s.onclick=async()=>{const m=s.dataset.m,d=box.querySelector('#h_d').value,msg=box.querySelector('#h_m'),le=box.querySelector('#h_l');
    const lo=addDays(today,m==='pregnancy'?-300:-120);
    if(!d||d>today||d<lo){msg.textContent='اكتبي تاريخ صحيح (مش في المستقبل ولا قديم قوي)';return}
    let l=28;if(le){l=parseInt(le.value,10);if(!(l>=21&&l<=45)){msg.textContent='طول الدورة بين 21 و45 يوم';return}}
    s.disabled=true;if(await save(m,d,l))return redraw();s.disabled=false;msg.textContent='مش اتحفظ، جرّبي تاني'}}

async function mcall(method,qs,body){const t=await token();if(!t)return null;try{const r=await fetch(SB+'/rest/v1/patient_meds'+(qs||''),{method,headers:{apikey:KEY,authorization:'Bearer '+t,'content-type':'application/json',Prefer:'return=minimal'},body:body?JSON.stringify(body):undefined});if(!r.ok)return null;if(method==='GET')return await r.json();return[]}catch(e){return null}}
async function mget(){const j=await mcall('GET','?select=id,name,note,times,taken&order=created_at.asc');return Array.isArray(j)?j:null}
function medsHtml(ms,now){const today=now.date,nt=tm(now.min);const rows=[];
  ms.forEach(m=>m.times.slice().sort().forEach(t=>rows.push({m,t,k:today+'|'+t,done:(m.taken||[]).includes(today+'|'+t)})));rows.sort((a,b)=>a.t<b.t?-1:a.t>b.t?1:0);
  const od=rows.filter(r=>!r.done&&r.t<=nt);
  const ban=od.length?'<div class="t" style="background:#FFF4E5;border-radius:12px;padding:10px 12px;margin:0 0 10px"><b>تذكير:</b> فات ميعاد '+od.map(r=>esc(r.m.name)+' ('+t12(r.t)+')').join('، ')+'. لو خدتيه علّمي عليه تحت.</div>':'';
  const tl=rows.length?'<div class="t" style="margin:6px 0"><b>النهاردة</b></div>'+rows.map(r=>'<div class="h" style="margin:4px 0"><span>'+t12(r.t)+' - <b>'+esc(r.m.name)+'</b>'+(r.m.note?' <small style="color:var(--mut)">('+esc(r.m.note)+')</small>':'')+'</span><button class="btn '+(r.done?'':'gh')+'" data-md="tg" data-id="'+esc(r.m.id)+'" data-k="'+esc(r.k)+'" style="padding:5px 11px;font-size:12.5px">'+(r.done?'اتاخد ✓':(r.t<=nt?'خدته':'لسه'))+'</button></div>').join(''):'<div class="t">لسه مضفتيش حاجة.</div>';
  const lst=ms.length?'<div class="t" style="margin:12px 0 4px"><b>اللي ضفتيه</b></div>'+ms.map(m=>'<div class="h" style="margin:4px 0"><span>'+esc(m.name)+' <small style="color:var(--mut)">'+m.times.slice().sort().map(t12).join('، ')+'</small></span><button class="btn gh" data-md="rm" data-id="'+esc(m.id)+'" data-nm="'+esc(m.name)+'" style="padding:5px 11px;font-size:12.5px">مسح</button></div>').join(''):'';
  const chips=['حمض الفوليك','حديد','فيتامين د','كالسيوم'].map(x=>'<button class="btn gh" data-md="chip" data-n="'+x+'" style="padding:4px 10px;font-size:12px">'+x+'</button>').join(' ');
  const form=ms.length>=10?'<div class="t">وصلتي للحد الأقصى (10).</div>':'<div class="t" style="margin:14px 0 6px"><b>إضافة دوا أو فيتامين</b></div><div style="display:grid;gap:8px"><div>'+chips+'</div>'
    +'<input id="m_n" maxlength="60" placeholder="الاسم (زي ما دكتورتك كتبته)" style="padding:10px;border:1px solid var(--line);border-radius:12px;font-family:inherit">'
    +'<input id="m_o" maxlength="120" placeholder="ملحوظة من دكتورتك (اختياري، زي: بعد الفطار)" style="padding:10px;border:1px solid var(--line);border-radius:12px;font-family:inherit">'
    +'<div id="m_t"><input type="time" class="m_ti" value="09:00" style="padding:8px;border:1px solid var(--line);border-radius:12px;font-family:inherit"></div>'
    +'<div><button class="btn gh" data-md="addt" style="padding:5px 11px;font-size:12.5px">+ ميعاد تاني في اليوم</button></div>'
    +'<button class="btn" data-md="add">إضافة</button><div id="m_m" class="t" style="margin:0"></div></div>';
  return '<h2>أدويتي وفيتاميناتي</h2><div class="bk">'+ban+tl+lst+form+'</div><div class="note">اكتبي بس اللي دكتورتك قالتهولك. مرادك مش بيقترح أدوية ولا جرعات، وده مش بديل عن رأي الدكتورة. التنبيه بيظهر هنا لما تفتحي الصفحة، ومفيش إشعارات على الموبايل. بيانات الأدوية خاصة بيكي إنتي بس ومش بتتشارك مع أي عيادة.</div>'}
async function medsBind(box,now){
  const redraw=async()=>{const x=await mget();box.innerHTML=x===null?'':medsHtml(x,now);if(x!==null)medsBind(box,now)};
  const cur=await mget();if(cur===null)return;
  box.querySelectorAll('[data-md]').forEach(b=>b.onclick=async()=>{const a=b.dataset.md;
    if(a==='chip'){box.querySelector('#m_n').value=b.dataset.n;return}
    if(a==='addt'){const w=box.querySelector('#m_t');if(w.children.length<4){const i=document.createElement('input');i.type='time';i.className='m_ti';i.value='21:00';i.style.cssText='padding:8px;border:1px solid var(--line);border-radius:12px;font-family:inherit;margin-inline-start:6px';w.appendChild(i)}return}
    if(a==='tg'){b.disabled=true;const m=cur.find(x=>x.id===b.dataset.id);if(!m)return;const lim=addDays(now.date,-3);let tk=(m.taken||[]).filter(x=>x.slice(0,10)>=lim);const k=b.dataset.k;tk=tk.includes(k)?tk.filter(x=>x!==k):tk.concat(k);
      await mcall('PATCH','?id=eq.'+encodeURIComponent(m.id),{taken:tk});return redraw()}
    if(a==='rm'){if(!confirm('تمسحي '+b.dataset.nm+'؟'))return;b.disabled=true;await mcall('DELETE','?id=eq.'+encodeURIComponent(b.dataset.id));return redraw()}
    if(a==='add'){const n=box.querySelector('#m_n').value.trim(),o=box.querySelector('#m_o').value.trim(),msg=box.querySelector('#m_m');
      const ts=[...new Set([...box.querySelectorAll('.m_ti')].map(i=>i.value).filter(v=>/^\d\d:\d\d$/.test(v)))];
      if(!n){msg.textContent='اكتبي الاسم';return}if(!ts.length){msg.textContent='اختاري ميعاد';return}
      b.disabled=true;const r=await mcall('POST','',{name:n,note:o||null,times:ts});if(r===null){b.disabled=false;msg.textContent='مش اتحفظ، جرّبي تاني';return}return redraw()}});
}

const VAPID_PUB="BCsmaeG5aRUOh_NQV_fuacmS93jddRc5HzgCNfe6bYh0I05evur7_R8pTvmpn85jli_cDAu_SyroG6hPbSkakpQ";
const isIOS=/iPad|iPhone|iPod/.test(navigator.userAgent)||(navigator.platform==='MacIntel'&&navigator.maxTouchPoints>1);
const isStandalone=()=>!!(navigator.standalone||(window.matchMedia&&matchMedia('(display-mode: standalone)').matches));
const u8=s=>{s=s.replace(/-/g,'+').replace(/_/g,'/');while(s.length%4)s+='=';const b=atob(s),o=new Uint8Array(b.length);for(let i=0;i<b.length;i++)o[i]=b.charCodeAt(i);return o};
async function pushState(){
  if(isIOS&&!isStandalone())return 'ios';
  if(!('serviceWorker' in navigator)||!('PushManager' in window)||!('Notification' in window))return 'nosup';
  if(Notification.permission==='denied')return 'denied';
  try{const reg=await navigator.serviceWorker.ready;const sub=await reg.pushManager.getSubscription();if(sub&&Notification.permission==='granted')return 'on'}catch(e){}
  return 'off'}
async function pushBox(box){const st=await pushState();
  const msg={ios:'عشان توصلك التنبيهات على الآيفون: افتحي مرادك في Safari، اضغطي زرار المشاركة (Share)، اختاري «إضافة إلى الشاشة الرئيسية» (Add to Home Screen)، وبعدين افتحي مرادك من الأيقونة وفعّلي التنبيهات من هنا. (محتاجة iOS 16.4 أو أحدث.)',
   nosup:'المتصفح ده مش بيدعم التنبيهات. جرّبي Chrome أو Safari (بعد إضافة الموقع للشاشة الرئيسية على الآيفون).',
   denied:'التنبيهات متقفّلة لمرادك في إعدادات المتصفح. افتحي إعدادات الموقع وسمحي بالإشعارات وارجعي هنا.',
   off:'فعّلي التنبيهات وهتوصلك رسالة على موبايلك في ميعاد الدوا والفيتامين، وقبل مواعيد حجزك.',
   on:'التنبيهات شغالة على الجهاز ده. هتوصلك في ميعاد الدوا وقبل مواعيد الحجز.'}[st];
  box.innerHTML='<h2>التنبيهات</h2><div class="bk"><div class="t" style="margin:0 0 10px">'+msg+'</div>'
   +(st==='off'?'<button class="btn" data-ps="on">فعّلي التنبيهات</button>':'')
   +(st==='on'?'<button class="btn gh" data-ps="test" style="margin-inline-end:6px">إشعار تجريبي</button><button class="btn gh" data-ps="real" style="margin-inline-end:6px">جرّبي إشعار حقيقي</button><button class="btn gh" data-ps="off">إيقاف التنبيهات</button>':'')
   +'<div id="ps_m" class="t" style="margin:8px 0 0"></div></div><div class="note">التنبيه بيوصلك عن طريق خدمة الإشعارات بتاعة المتصفح، والمحتوى مشفّر. ممكن توقفيه في أي وقت.</div>';
  const m=box.querySelector('#ps_m');
  box.querySelectorAll('[data-ps]').forEach(b=>b.onclick=async()=>{const a=b.dataset.ps;b.disabled=true;
    try{const reg=await navigator.serviceWorker.ready;
      if(a==='on'){const perm=await Notification.requestPermission();if(perm!=='granted'){m.textContent='مفيش إذن، التنبيهات مش هتشتغل.';return pushBox(box)}
        const sub=await reg.pushManager.subscribe({userVisibleOnly:true,applicationServerKey:u8(VAPID_PUB)});const j=sub.toJSON();
        const t=await token();const r=await fetch(SB+'/rest/v1/push_subs?on_conflict=endpoint',{method:'POST',headers:{apikey:KEY,authorization:'Bearer '+t,'content-type':'application/json',Prefer:'resolution=merge-duplicates,return=minimal'},body:JSON.stringify({endpoint:j.endpoint,p256dh:j.keys.p256dh,auth:j.keys.auth})});
        if(!r.ok){await sub.unsubscribe();m.textContent='مش اتحفظ، جرّبي تاني.';b.disabled=false;return}
        return pushBox(box)}
      if(a==='off'){const sub=await reg.pushManager.getSubscription();if(sub){const t=await token();await fetch(SB+'/rest/v1/push_subs?endpoint=eq.'+encodeURIComponent(sub.endpoint),{method:'DELETE',headers:{apikey:KEY,authorization:'Bearer '+t}});await sub.unsubscribe()}return pushBox(box)}
      if(a==='real'){const r=await urpc('push_self_test',{});m.textContent=(r&&r.ok)?'اتبعت إشعار. قفلي الشاشة وشوفي وصل ولا لأ (من 5 ثواني لدقيقة).':(r&&r.error==='busy'?'استني دقيقة وجرّبي تاني.':'مفيش جهاز متسجل، فعّلي التنبيهات الأول.');b.disabled=false;return}
      if(a==='test'){await reg.showNotification('مرادك',{body:'كده التنبيهات شغالة على الجهاز ده.',icon:'/icon-192.png',dir:'rtl',lang:'ar',tag:'mrdk-test',data:{u:'/me?t=health'}});b.disabled=false}
    }catch(e){m.textContent='حصلت مشكلة، جرّبي تاني.';b.disabled=false}})}

function dataBox(box){
  box.innerHTML='<h2>بياناتك</h2><div class="bk"><div class="t" style="margin:0 0 10px">تقدري تنزّلي نسخة من بيانات الصحة بتاعتك أو تمسحيها نهائيًا في أي وقت. الحجوزات بتفضل عند العيادة لأنها سجل العيادة.</div><button class="btn gh" data-dx="dl" style="margin-inline-end:6px">تنزيل بياناتي</button><button class="btn gh" data-dx="del" style="color:#b3261e">مسح بيانات الصحة</button><div id="dx_m" class="t" style="margin:8px 0 0"></div></div>';
  const m=box.querySelector('#dx_m');
  box.querySelectorAll('[data-dx]').forEach(b=>b.onclick=async()=>{const a=b.dataset.dx;b.disabled=true;
    try{const t=await token();const H={apikey:KEY,authorization:'Bearer '+t};
      if(a==='dl'){const g=async n=>{const r=await fetch(SB+'/rest/v1/'+n+'?select=*',{headers:H});return r.ok?r.json():[]};
        const out={exported_at:new Date().toISOString(),patient_health:await g('patient_health'),patient_meds:await g('patient_meds')};
        const bl=new Blob([JSON.stringify(out,null,2)],{type:'application/json'}),u=URL.createObjectURL(bl),x=document.createElement('a');x.href=u;x.download='moradak-my-health-data.json';document.body.appendChild(x);x.click();x.remove();setTimeout(()=>URL.revokeObjectURL(u),2000);m.textContent='اتنزّل الملف.';b.disabled=false;return}
      if(a==='del'){if(!confirm('هتتمسح بيانات الدورة والحمل والأدوية والتنبيهات نهائيًا ومش هترجع. متأكدة؟')){b.disabled=false;return}
        try{const reg=await navigator.serviceWorker.ready;const sub=await reg.pushManager.getSubscription();if(sub)await sub.unsubscribe()}catch(e){}
        let ok=true;for(const n of ['patient_meds','push_subs','patient_health']){const r=await fetch(SB+'/rest/v1/'+n+'?user_id=not.is.null',{method:'DELETE',headers:H});if(!r.ok)ok=false}
        if(!ok){m.textContent='حصلت مشكلة، جرّبي تاني.';b.disabled=false;return}
        location.href='/me?t=health'}
    }catch(e){m.textContent='حصلت مشكلة، جرّبي تاني.';b.disabled=false}})}
async function myBookingsR(){const t=await token();if(!t)return{auth:true};
  try{const r=await fetch(SB+'/rest/v1/rpc/my_bookings',{method:'POST',headers:{apikey:KEY,authorization:'Bearer '+t,'content-type':'application/json'},body:'{}'});
    if(r.status===401||r.status===403)return{auth:true};
    let j=null;try{j=await r.json()}catch(e){return{net:true}}
    if(!r.ok)return{net:true};
    if(!j||j.ok!==true)return{net:true};
    return{list:Array.isArray(j.bookings)?j.bookings:[]}}catch(e){return{net:true}}}
async function myLinks(){const j=await urpc('my_link_requests',{});if(!j||j.ok!==true)return [];return Array.isArray(j.requests)?j.requests:[]}
function privacy(){document.title='مرادك | سياسة الخصوصية';app.className='';
 app.innerHTML='<div class="pv"><h1>سياسة الخصوصية</h1><p class="gl">آخر تحديث: 29 نوفمبر 2026</p>'
 +'<h2>إيه اللي بنجمعه</h2><p>لما تحجز ميعاد: اسمك، رقم موبايلك، الميعاد اللي اخترته، وسبب الزيارة لو كتبته. ولو سجلت دخول بحساب جوجل: بريدك الإلكتروني وصورة حسابك العامة، عشان نعرف إنك إنت.</p>'
 +'<h2>مين بيشوف بياناتك</h2><p>العيادة اللي انت حجزت عندها هي اللي بتشوف اسمك ورقمك والميعاد وسبب الزيارة، عشان تقدر تستقبلك وتتواصل معاك. حجوزاتك اللي بتعملها وانت داخل بحسابك بتظهر لك إنت بس في صفحة «مواعيدي»، ومحدش بيشوفها غيرك.</p>'
 +'<h2>متابعة الدورة والحمل</h2><p>لو استخدمتي متابعة الدورة أو الحمل في «مواعيدي»، بنحفظ تاريخ أول يوم في آخر دورة، وطول دورتك (لو اتكتب)، ونوع المتابعة (دورة أو حمل)، وأسماء الأدوية والفيتامينات ومواعيدها وملاحظاتها اللي بتضيفيها بنفسك في تذكيرات الحمل (إحنا مش بنقترح أدوية ولا جرعات). بنستخدمها بس عشان نحسب لك التواريخ المتوقعة ونعرضها لك.</p><p>البيانات دي خاصة بحسابك إنتي بس: قاعدة البيانات مقفولة بحيث ماحدش يقدر يقراها أو يعدلها غير حسابك إنتي وهو داخل. العيادات ولوحات التحكم بتاعتهم مالهمش أي وصول ليها، ومش بتتشارك مع أي حد. صاحب المنصة عنده وصول تقني لقاعدة البيانات بحكم إدارتها، لكنه مش بيطّلع على البيانات دي ومش بيستخدمها.</p><p>لو فعّلتي التنبيهات، بنحفظ عنوان الإشعار الخاص بمتصفحك ومفاتيحه المشفّرة على حسابك بس، وبنبعتلك رسالة تذكير (اسم الدوا اللي ضفتيه أو ميعاد حجزك) مشفّرة عن طريق خدمة الإشعارات بتاعة المتصفح (جوجل أو آبل أو موزيلا). الرسالة مشفّرة ومحدش من الخدمات دي يقدر يقراها. وتقدري توقفيها في أي وقت وبتتمسح.</p><p>تقدري تمسحيها نهائيًا في أي وقت من زرار «امسحي بياناتي الصحية» في «مواعيدي». ولو مسحتي حسابك كله، بنمسحها معاه. المعلومات اللي بتظهر لك استرشادية فقط ومش نصيحة طبية.</p>'
 +'<h2>الحجز من غير حساب</h2><p>تقدر تحجز من غير ما تعمل حساب خالص. الحساب اختياري، وبيخليك تلاقي حجوزاتك في أي وقت ومن أي موبايل.</p>'
 +'<h2>مش بنبيع بياناتك</h2><p>مفيش بيع أو تأجير لبياناتك، ومفيش إعلانات، ومفيش مشاركة مع أي طرف تالت غير اللي مكتوب هنا.</p>'
 +'<h2>حسابك ومسح بياناتك</h2><p>تقدر تخرج من حسابك في أي وقت. وفي تاب «الدورة والحمل» زرار «تنزيل بياناتي» وزرار «مسح بيانات الصحة» بيمسح الدورة والحمل والأدوية والتنبيهات نهائيًا. الحجوزات بتفضل عند العيادة لأنها سجلها. ولو عايز تمسح حسابك كله، كلمنا وهنمسحه. بنحتفظ بنسخة احتياطية مشفّرة من بيانات الصحة لحد 7 أيام عشان نحميها من الأعطال، وبتتمسح تلقائيًا.</p>'
 +'<h2>كلمنا</h2><p>لأي سؤال عن الخصوصية: <a href="https://wa.me/'+JOIN_WA+'" target="_blank" rel="noopener">كلمنا على واتساب</a>.</p>'
 +'<p style="margin-top:22px"><button class="btn gh" onclick="go(\'/\')">رجوع للرئيسية</button></p></div>'}
function signOut(){setSess(null);try{localStorage.removeItem(PK_KEY);localStorage.removeItem('mrdk.pf');localStorage.removeItem('mrdk.pending_gender');localStorage.removeItem('mrdk.pending_profile')}catch(e){}go('/me')}
function bookingsErr(s){document.title='مرادك | مواعيدي';app.className='';
  app.innerHTML='<div class="acc"><div class="top"><div class="who">'+esc(s.email||'داخل بحساب جوجل')+'</div><button class="btn gh" onclick="signOut()">خروج</button></div>'
   +'<h1>مواعيدي</h1><p class="sub">مش قادرين نجيب حجوزاتك دلوقتي.</p>'
   +'<div class="bk"><div class="t" style="margin:0 0 10px">غالبًا النت قطع في النص. حسابك لسه مسجل، جرّب تاني.</div><button class="btn" onclick="me()">جرّب تاني</button></div>'
   +'<p style="margin-top:16px"><button class="btn gh" onclick="go(\'/\')">الرئيسية</button></p></div>'}
function icsLink(b,c){const d=b.bdate,t=String(b.btime).slice(0,5),sm=(c&&c.slot_minutes)||30;
  const dt=d.replace(/-/g,'')+'T'+t.replace(':','')+'00',em=tm(tmin(t)+sm),de=d.replace(/-/g,'')+'T'+em.replace(':','')+'00';
  const loc=[b.branch,b.address].filter(Boolean).join(' - ');
  return 'data:text/calendar;charset=utf-8,'+encodeURIComponent(['BEGIN:VCALENDAR','VERSION:2.0','PRODID:-//Moradak//AR','BEGIN:VEVENT','UID:'+(b.ref||dt)+'@moradak','DTSTAMP:'+new Date().toISOString().replace(/[-:]/g,'').slice(0,15)+'Z','DTSTART;TZID=Africa/Cairo:'+dt,'DTEND;TZID=Africa/Cairo:'+de,'SUMMARY:موعد عند '+(b.doctor_name||b.clinic||''),'LOCATION:'+loc,'END:VEVENT','END:VCALENDAR'].join('\r\n'))}
function joinPage(){document.title='مرادك | اعمل حساب';app.className='';document.body.classList.add('on-me');
  app.innerHTML='<div class="acc"><h1>اعمل حساب</h1><p class="sub">حساب واحد يجمع حجوزاتك، ويفتحلك متابعة صحتك.</p>'
   +'<div class="bk"><div style="display:grid;gap:10px">'
   +'<div><input id="j_n" class="ei" placeholder="الاسم" autocomplete="name"><div class="err" id="j_n_err"></div></div>'
   +'<div><input id="j_e" class="ei" type="email" placeholder="الإيميل" autocomplete="email" dir="ltr"><div class="err" id="j_e_err"></div></div>'
   +'<div><div class="fld"><input id="j_p" class="ei" type="password" placeholder="كلمة المرور (8 حروف على الأقل)" autocomplete="new-password" dir="ltr"><button class="eye" id="j_eye" type="button" aria-label="إظهار كلمة المرور" aria-pressed="false">'+EYE_OFF+'</button></div><div class="err" id="j_p_err"></div></div>'
   +'<div><div class="t" style="margin:0 0 6px"><b>انت مين؟</b></div><div style="display:flex;gap:8px"><button class="btn gh" id="j_gm" type="button" style="flex:1">ذكر</button><button class="btn gh" id="j_gf" type="button" style="flex:1">أنثى</button></div><div class="err" id="j_g_err"></div></div>'
   +'<div><input id="j_a" class="ei" type="number" inputmode="numeric" min="10" max="120" placeholder="السن" dir="ltr"><div class="err" id="j_a_err"></div></div>'
   +'<div><input id="j_ph" class="ei" type="tel" inputmode="tel" placeholder="الموبايل (اختياري)" dir="ltr"><div class="err" id="j_ph_err"></div></div>'
   +'<button class="btn" id="j_go">إنشاء الحساب</button>'
   +'<button class="btn gh" id="j_rs" style="display:none">ابعتيلي رسالة التأكيد تاني</button>'
   +'<div class="note" id="j_m" style="display:none"></div>'
   +'</div></div>'
   +'<p class="sub" style="text-align:center;margin:14px 0 0">عندك حساب بالفعل؟ <a href="/me" onclick="event.preventDefault();go(\'/me\')" style="color:var(--teal);font-weight:800">ادخل</a></p></div>';
  joinBind()}
function joinBind(){
  const N=document.getElementById('j_n'),E=document.getElementById('j_e'),P=document.getElementById('j_p'),
        A=document.getElementById('j_a'),PH=document.getElementById('j_ph');
  const NE=document.getElementById('j_n_err'),EE=document.getElementById('j_e_err'),PE=document.getElementById('j_p_err'),
        GE=document.getElementById('j_g_err'),AE=document.getElementById('j_a_err'),PHE=document.getElementById('j_ph_err');
  const M=document.getElementById('j_m'),RS=document.getElementById('j_rs');
  let G='';
  const clr=()=>{[NE,EE,PE,GE,AE,PHE].forEach(x=>{x.textContent='';x.classList.remove('on')});M.style.display='none'};
  const err=(el,t)=>{el.textContent=t;el.classList.add('on');};
  const gSel=(id,g)=>{const b=document.getElementById(id);if(!b)return;
    b.onclick=()=>{G=g;GE.textContent='';GE.classList.remove('on');
      const m=document.getElementById('j_gm'),f=document.getElementById('j_gf');
      m.className='btn gh';f.className='btn gh';m.style.flex='1';f.style.flex='1';
      b.className='btn';b.style.flex='1'}};
  gSel('j_gm','male');gSel('j_gf','female');
  const eye=document.getElementById('j_eye');
  eye.onclick=()=>{const on=P.type==='password';P.type=on?'text':'password';eye.innerHTML=on?EYE_ON:EYE_OFF;eye.setAttribute('aria-pressed',on?'true':'false');eye.setAttribute('aria-label',on?'إخفاء كلمة المرور':'إظهار كلمة المرور');P.focus()};
  const left=()=>Math.max(0,60000-(Date.now()-(+(localStorage.getItem('mrdk.rcs')||0))));
  const rsTick=()=>{const w=left();if(w>0){RS.disabled=true;RS.textContent='ابعتيلي رسالة التأكيد تاني ('+Math.ceil(w/1000)+' ث)';setTimeout(rsTick,1000)}else{RS.disabled=false;RS.textContent='ابعتيلي رسالة التأكيد تاني'}};
  RS.onclick=async()=>{if(left()>0)return;const e=E.value.trim();if(!e)return err(EE,'اكتب الإيميل');
    RS.disabled=true;
    try{const r=await fetch(SB+'/auth/v1/resend',{method:'POST',headers:{apikey:KEY,'content-type':'application/json'},body:JSON.stringify({type:'signup',email:e})});
      if(r.ok){localStorage.setItem('mrdk.rcs',String(Date.now()));M.style.display='';M.textContent='بعتناها تاني على '+e+'. لو مش لاقيها بص في الـ Spam.'}
      else{let j=null;try{j=await r.json()}catch(x){}M.style.display='';M.textContent=EM_ERR(j&&(j.error_code||j.msg||j.error_description))}
    }catch(x){M.style.display='';M.textContent='مفيش اتصال بالإنترنت.'}
    rsTick()};
  document.getElementById('j_go').onclick=async()=>{clr();
    const n=N.value.trim(),e=E.value.trim(),p=P.value,a=A.value.trim(),ph=PH.value.trim();
    if(n.length<2)return err(NE,'اكتب اسمك');
    if(!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(e))return err(EE,'اكتب إيميل صحيح');
    if(p.length<8)return err(PE,'كلمة المرور 8 حروف على الأقل');
    if(!G)return err(GE,'اختار ذكر ولا أنثى');
    const age=parseInt(a,10);
    if(!isFinite(age)||age<10||age>120)return err(AE,'اكتب سن صحيح (من ١٠ لـ١٢٠)');
    if(ph&&!/^01[0-9]{9}$/.test(ph))return err(PHE,'رقم الموبايل ١١ رقم ويبدأ بـ01');
    const prof={gender:G,full_name:n,age:age};if(ph)prof.phone=ph;
    try{localStorage.setItem('mrdk.pending_profile',JSON.stringify(prof))}catch(x){}
    const b=document.getElementById('j_go');b.disabled=true;const r=await emailAuth('up',e,p);b.disabled=false;
    if(!r.ok){if(/مسجل قبل/.test(r.msg))return err(EE,r.msg);return err(PE,r.msg)}
    if(r.confirm){mailModal(e);RS.style.display='';rsTick();return}
    const ok=await pfSet(prof);
    if(!ok){M.style.display='';M.textContent='الحساب اتعمل بس البيانات مش اتحفظت. جرّب تدخل وتبعتلنا.';return}
    try{localStorage.removeItem('mrdk.pending_profile')}catch(x){}
    go('/me')};
}

let PFN=null,WLATEST=null,WROWS=[],IN_ME=false;
async function wget(){const j=await famTable('health_metrics?kind=eq.weight&order=measured_at.desc&limit=60');return Array.isArray(j)?j:[]}
function wmonths(){const m={};WROWS.forEach(r=>{const k=String(r.measured_at).slice(0,7);if(!m[k])m[k]={k:k,v:parseFloat(r.v1)}});
  return Object.values(m).sort((a,b)=>a.k<b.k?-1:1).slice(-6)}
function wchart(){const ms=wmonths();if(ms.length<2)return '';
  const goal=PFN&&PFN.weight_goal?parseFloat(PFN.weight_goal):null;
  const vals=ms.map(x=>x.v).concat(goal?[goal]:[]);
  const hi=Math.max.apply(null,vals)+1,lo=Math.min.apply(null,vals)-2,sp=hi-lo||1;
  const W=300,H=104,pad=6,step=(W-pad*2)/(ms.length-1||1);
  const Y=v=>pad+(hi-v)/sp*(H-pad*2);
  const pts=ms.map((x,i)=>(pad+i*step).toFixed(1)+','+Y(x.v).toFixed(1)).join(' ');
  const dots=ms.map((x,i)=>'<circle cx="'+(pad+i*step).toFixed(1)+'" cy="'+Y(x.v).toFixed(1)+'" r="3.2" fill="#2FBBBB"/>').join('');
  const labels=ms.map((x,i)=>{const mm=+x.k.slice(5,7);const nm=['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر'][mm-1]||'';
    return '<text x="'+(pad+i*step).toFixed(1)+'" y="'+(H+13)+'" font-size="8.5" fill="#8a9aa9" text-anchor="middle" font-family="Cairo,sans-serif">'+nm+'</text>'}).join('');
  const gl=goal?'<line x1="'+pad+'" x2="'+(W-pad)+'" y1="'+Y(goal).toFixed(1)+'" y2="'+Y(goal).toFixed(1)+'" stroke="#E7708F" stroke-width="1.4" stroke-dasharray="4 4"/>'
    +'<text x="'+(W-pad)+'" y="'+(Y(goal)-4).toFixed(1)+'" font-size="8.5" fill="#E7708F" text-anchor="end" font-family="Cairo,sans-serif">هدفك '+goal+'</text>':'';
  return '<div style="margin:10px 0 0"><svg viewBox="0 0 '+W+' '+(H+20)+'" width="100%" height="118" role="img" aria-label="شارت الوزن">'
   +'<polyline points="'+pts+'" fill="none" stroke="#2FBBBB" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/>'+dots+gl+labels+'</svg></div>'}
function wdelta(){const ms=wmonths();if(ms.length<2)return '';
  const a=ms[ms.length-2].v,b=ms[ms.length-1].v,d=+(b-a).toFixed(1);
  const t=d===0?'وزنك ثابت الشهر ده':(d<0?('نزلت '+Math.abs(d)+' كجم الشهر ده'):('زودت '+d+' كجم الشهر ده'));
  const c=d<0?'#12797a':(d>0?'#E7708F':'#8a9aa9');
  return '<div class="t" style="color:'+c+';font-weight:700;margin:4px 0 0">'+t+'</div>'}
function wd(iso){try{return dlabel(String(iso).slice(0,10))}catch(e){return String(iso||'').slice(0,10)}}
function wcard(){if(!WLATEST&&!IN_ME)return '';
  const today=(()=>{try{return cairoNow().date}catch(e){return new Date().toISOString().slice(0,10)}})();
  const hist=WROWS.slice(1,6).map(r=>'<div class="h" style="margin:4px 0"><span>'+esc(wd(r.measured_at))+'</span><b>'+esc(String(r.v1))+' كجم</b></div>').join('');
  return '<div class="bk" id="wcard" style="margin-bottom:12px"><div class="h"><b>وزني</b><span class="tag">آخر قياس</span></div>'
   +(WLATEST?'<div style="font-size:30px;font-weight:800;color:var(--navy);margin:2px 0 2px;white-space:nowrap">'+esc(String(WLATEST.v1))+' <span style="font-size:15px;font-weight:700;color:var(--mut)">كجم</span></div>'
      +'<div class="t">آخر تحديث: '+esc(wd(WLATEST.measured_at))+'</div>'
      +(()=>{const ms=wmonths();if(ms.length<2)return '<div class="vd ok"><span class="ck">✓</span>الوزن متسجل</div><div class="why">سجّل'+((PFN&&PFN.gender==='male')?'':'ي')+' قياس تاني عشان نقارن ونقولك الاتجاه.</div>';
        const d=+(ms[ms.length-1].v-ms[ms.length-2].v).toFixed(1),prev=ms[ms.length-2];
        if(d===0)return '<div class="vd ok"><span class="ck">✓</span>الوزن ثابت الشهر ده</div><div class="why">مقارنة بـ '+esc(wd(prev.k+'-01'))+'.</div>';
        return '<div class="vd ok"><span class="ck">✓</span>الوزن '+(d<0?'نازل ':'زايد ')+Math.abs(d)+' كجم</div><div class="why">مقارنة بقياس '+esc(wd(prev.k+'-01'))+'.</div>'})()
     :'<div class="t">لسه مفيش وزن مسجل.</div>')
   +'<div style="display:grid;gap:8px;margin-top:12px"><div style="display:flex;gap:8px;flex-wrap:wrap">'
   +'<input type="date" id="w_d" max="'+today+'" value="'+today+'" style="flex:1;min-width:130px;padding:10px;border:1px solid var(--line);border-radius:12px;font-family:inherit">'
   +'<input type="number" id="w_v" inputmode="decimal" placeholder="الوزن (كجم)" style="flex:1;min-width:110px;padding:10px;border:1px solid var(--line);border-radius:12px;font-family:inherit">'
   +'</div><button class="btn" id="w_save">سجّل الوزن</button><div class="t" id="w_msg" style="margin:0"></div></div>'
   +((wmonths().length>1||WROWS.length>1)?'<details class="adv"><summary>التفاصيل والرسم البياني</summary>'+wdelta()+wchart():'<div>')
   +'<div style="display:flex;gap:8px;align-items:center;margin-top:10px;flex-wrap:wrap">'
   +'<input type="number" id="w_g" inputmode="decimal" placeholder="هدفك (كجم)" value="'+(PFN&&PFN.weight_goal?esc(String(PFN.weight_goal)):'')+'" style="flex:1;min-width:110px;padding:9px;border:1px solid var(--line);border-radius:12px;font-family:inherit">'
   +'<button class="btn gh" id="w_gs" style="padding:9px 14px;font-size:13px">حفظ الهدف</button></div>'
   +(hist?(WROWS.length-1>3
      ?'<details style="margin-top:12px"><summary style="cursor:pointer;font-size:13px;font-weight:700;color:var(--teal)">السجل ('+(WROWS.length-1)+' قياس قديم)</summary><div style="margin-top:6px">'+hist+'</div></details>'
      :'<div style="margin-top:12px"><div class="t" style="margin:0 0 4px"><b>السجل</b></div>'+hist+'</div>'):'')
   +((wmonths().length>1||WROWS.length>1)?'</details>':'')+'</div>'}
function wbind(){const b=document.getElementById('w_save');if(!b)return;
  b.onclick=async()=>{const d=(document.getElementById('w_d')||{}).value,v=parseFloat((document.getElementById('w_v')||{}).value),m=document.getElementById('w_msg');
    if(!d||d>cairoNow().date){m.textContent='اختار تاريخ صحيح';return}
    if(!isFinite(v)||v<20||v>300){m.textContent='اكتب وزن بين ٢٠ و٣٠٠ كجم';return}
    const uid=famUid();if(!uid){m.textContent='سجّل دخول الأول';return}
    b.disabled=true;
    const r=await famTable('health_metrics',{method:'POST',headers:{Prefer:'return=minimal'},body:JSON.stringify({user_id:uid,kind:'weight',v1:v,measured_at:d+'T12:00:00'})});
    if(r.__err){m.textContent=r.__err;b.disabled=false;return}
    WROWS=await wget();WLATEST=WROWS[0]||null;
    const c=document.getElementById('wcard');if(c){c.outerHTML=wcard();const nc=document.getElementById('wcard');if(nc)nc.classList.add('pop');wbind()}}
  const gb=document.getElementById('w_gs');
  if(gb)gb.onclick=async()=>{const gv=parseFloat((document.getElementById('w_g')||{}).value),m=document.getElementById('w_msg');
    if(!isFinite(gv)||gv<20||gv>300){m.textContent='اكتب هدف بين ٢٠ و٣٠٠ كجم';return}
    gb.disabled=true;const ok=await pfSet({weight_goal:gv});
    if(!ok){m.textContent='مش اتحفظ، جرّب تاني';gb.disabled=false;return}
    PFN=pfCache()||PFN;const c=document.getElementById('wcard');if(c){c.outerHTML=wcard();wbind()}}}
const OB={g:'',k:'intro',w:'',h:'',lp:'',preg:'',mar:'',len:'28'};
function obSeq(){const b=['intro','w'];if(OB.g!=='female')return b;
  const f=b.concat(['lp','mar']);
  if(OB.mar==='married')f.push('preg');
  if(OB.mar==='married'&&OB.preg==='no')f.push('len');
  return f}
function obDots(){const sq=obSeq(),i=Math.max(0,sq.indexOf(OB.k));
  return '<div class="obdots">'+sq.map((x,j)=>'<i class="'+(j<=i?'on':'')+'"></i>').join('')+'</div>'}
function obBody(){
  const k=OB.k,sq=obSeq(),last=sq[sq.length-1]===k,next=last?'تم':'التالي';
  const head=(t,s)=>'<div class="obt">'+t+'</div><div class="obs">'+s+'</div>';
  let b='';
  if(k==='intro'){
    b='<div class="obhero"><div class="ic2"><svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.5A4 4 0 0 1 19 10c0 5.6-7 10-7 10z"/></svg></div>'
     +'<div class="obt" style="font-size:22px">خلينا نعرفك</div><div class="obs">دقيقتين بس، وبعدها كل حاجة تخصك تبقى جاهزة.</div></div>'
     +'<div class="obgo"><button class="btn" id="ob_n">يلا نبدأ</button></div>';}
  else if(k==='w'){
    b=head('وزنك كام؟','بنستخدمه عشان تتابع التغيير مع الوقت.')+'<div class="obn"><input id="ob_w" type="number" inputmode="decimal" placeholder="00" value="'+esc(OB.w)+'"><span>كجم</span></div>'
     +'<div class="err" id="ob_e"></div><div class="obgo"><button class="btn" id="ob_n">'+next+'</button></div>';}
  else if(k==='lp'){
    b=head('آخر دورة جت امتى؟','أول يوم في آخر دورة. ده اللي بنحسب منه الدورة الجاية والتبويض.')+'<div style="margin:6px 0 0"><input id="ob_lp" type="date" max="'+cairoNow().date+'" value="'+esc(OB.lp)+'" style="width:100%;padding:14px;border:1px solid var(--line);border-radius:16px;font-family:inherit;font-size:16px"></div>'
     +'<div class="err" id="ob_e"></div><div class="obgo"><button class="btn" id="ob_n">'+next+'</button></div>';}
  else if(k==='preg'){
    b=head('هل انتي حامل دلوقتي؟','على حسب إجابتك بنعرضلك المتابعة المناسبة.')+'<div class="obk"><button data-v="yes" class="'+(OB.preg==='yes'?'on':'')+'">نعم</button><button data-v="no" class="'+(OB.preg==='no'?'on':'')+'">لا</button></div>'
     +'<div class="obgo"><button class="btn" id="ob_n" '+(OB.preg?'':'disabled')+'>'+next+'</button></div>';}
  else if(k==='mar'){
    b=head('حالتك الاجتماعية؟','عشان نعرف نعرضلك خطة الاستعداد للحمل ولا متابعة الدورة بس.')+'<div class="obk"><button data-v="married" class="'+(OB.mar==='married'?'on':'')+'">متزوجة</button><button data-v="single" class="'+(OB.mar==='single'?'on':'')+'">عزباء</button></div>'
     +'<div class="obgo"><button class="btn" id="ob_n" '+(OB.mar?'':'disabled')+'>'+next+'</button></div>';}
  else if(k==='len'){
    b=head('طول دورتك عادةً؟','اختياري. لو مش عارفة سيبها ٢٨ يوم.')+'<div class="obn"><input id="ob_len" type="number" inputmode="numeric" min="21" max="45" value="'+esc(OB.len||'28')+'"><span>يوم</span></div>'
     +'<div class="err" id="ob_e"></div><div class="obgo"><button class="btn" id="ob_n">تم</button></div>';}
  return obDots()+b;
}
function obRender(){app.className='';document.body.classList.add('on-me');
  app.innerHTML='<div class="acc"><div class="obw"><div class="obc" id="obc">'+obBody()+'</div></div></div>';obBind()}
function obNext(){const sq=obSeq(),i=sq.indexOf(OB.k);const nx=sq[i+1];if(!nx)return obSave();OB.k=nx;obRender()}
function obSaving(){const c=document.getElementById('obc');if(!c)return;
  c.innerHTML='<div class="obsave"><div class="obspin"></div><div class="obt" style="font-size:19px">جاري إنشاء ملفك الطبي…</div>'
   +'<div class="obs">ثواني بس وكل حاجة تبقى جاهزة.</div><div class="obbar"><i></i></div></div>'}
async function obSave(){
  const T0=Date.now();
  obSaving();
  const g=OB.g,patch={onboarded_at:new Date().toISOString()};
  if(g==='female'){patch.marital=OB.mar||null;patch.pregnant=(OB.preg==='yes')}
  const ok=await pfSet(patch);
  if(!ok){OB.k=obSeq().indexOf(OB.k)>=0?OB.k:'mar';obRender();
    const e=document.getElementById('ob_e');if(e){e.textContent='مش اتحفظ، جرّب تاني.';e.classList.add('on')}
    else{alert('مش اتحفظ، جرّب تاني')}return}
  const w=parseFloat(OB.w);
  if(isFinite(w)){const uid=await myUid();
    if(uid)await famTable('health_metrics',{method:'POST',headers:{Prefer:'return=minimal'},body:JSON.stringify({user_id:uid,kind:'weight',v1:w})});}
  if(g==='female'&&OB.lp){const len=parseInt(OB.len,10)||28;
    await hcall('POST','?on_conflict=user_id',{mode:(OB.preg==='yes'?'pregnancy':'cycle'),last_period:OB.lp,cycle_len:len,updated_at:new Date().toISOString()},{Prefer:'resolution=merge-duplicates,return=minimal'});}
  const wait=Math.max(0,1100-(Date.now()-T0));if(wait)await new Promise(r=>setTimeout(r,wait));
  go('/me')}
function obBind(){
  const n=document.getElementById('ob_n');if(!n)return;
  const E=()=>document.getElementById('ob_e');
  n.onclick=()=>{
    if(OB.k==='w'){const v=parseFloat((document.getElementById('ob_w')||{}).value);
      if(!isFinite(v)||v<20||v>300){const e=E();if(e){e.textContent='اكتب وزن بين ٢٠ و٣٠٠ كجم';e.classList.add('on')}return}
      OB.w=String(v);return obNext()}
    if(OB.k==='lp'){const v=(document.getElementById('ob_lp')||{}).value;
      if(!v||v>cairoNow().date){const e=E();if(e){e.textContent='اختار تاريخ صحيح';e.classList.add('on')}return}
      OB.lp=v;return obNext()}
    if(OB.k==='len'){const v=parseInt((document.getElementById('ob_len')||{}).value,10);
      if(!(v>=21&&v<=45)){const e=E();if(e){e.textContent='طول الدورة بين ٢١ و٤٥ يوم';e.classList.add('on')}return}
      OB.len=String(v);return obSave()}
    if(OB.k==='preg'&&!OB.preg)return;
    if(OB.k==='mar'&&!OB.mar)return;
    if(OB.k!=='intro'&&OB.k!=='preg'&&OB.k!=='mar'&&OB.k!=='len')return;
    obNext()};
  document.querySelectorAll('.obk button[data-v]').forEach(b=>b.onclick=()=>{
    const v=b.dataset.v;
    if(OB.k==='preg')OB.preg=v;
    else if(OB.k==='mar'){OB.mar=v;if(v!=='married')OB.preg=''}
    obRender()});
}


(function(){const h=location.hash||'',q=location.search||'';
 if(location.pathname.replace(/\/$/,'')!=='/me'&&(h.indexOf('access_token=')>-1||/[?&]code=/.test(q))){authReturn().then(()=>go('/me'))}})();
load();
/* ---- v104 loading system: branded boot overlay + per-screen skeletons ---- */
let __booted=false;
function bootDone(){if(__booted)return;__booted=true;
  try{const b=document.getElementById('boot');
    if(b){b.classList.add('out');setTimeout(function(){try{b.remove()}catch(e){}},420)}
    document.body.classList.add('booted');}catch(e){}}
function skel(t){
  const L=(w,h)=>'<div class="sk" style="height:'+h+'px;'+(w?'width:'+w+';':'')+'"></div>';
  if(t==='app')return '<div class="skh">'+L('120px',18)+'</div>'+L('',92)+L('',92)+L('',92);
  if(t==='health')return '<div class="skh">'+L('110px',18)+'</div><div class="skrow">'+L('48%',64)+L('48%',64)+'</div>'+L('',120)+L('',88);
  if(t==='acc')return '<div class="skh">'+L('90px',18)+'</div>'+L('',72)+L('',72)+L('',56);
  return '<div class="skh">'+L('140px',20)+'</div>'+L('',150)+L('',88)+L('',110);
}
try{const __r0=route;route=function(){const r=__r0.apply(this,arguments);
  requestAnimationFrame(function(){try{if(app&&app.innerHTML&&app.innerHTML.length>40)bootDone()}catch(e){}});
  return r}}catch(e){}
try{window.addEventListener('error',function(){bootDone()});
  window.addEventListener('load',function(){setTimeout(function(){bootDone()},1400)});}catch(e){}
