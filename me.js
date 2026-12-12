/* Moradak patient area (me) - loaded on demand */
async function me(){try{document.body.classList.add('mepg')}catch(e){}const FORCE_LOGIN=/[?&]login=1/.test(location.search);
  document.title=FORCE_LOGIN?'مرادك | دخول المرضى':'مرادك | مواعيدي';app.className='';
  const TO=(p,ms,fb)=>Promise.race([Promise.resolve(p).catch(()=>fb),new Promise(r=>setTimeout(()=>r(fb),ms))]);
  const WD=setTimeout(()=>{try{if(app.innerText.indexOf('بنجهز')>-1&&!document.querySelector('.acc .bk')&&(Date.now()-(window.__lastNet||0))>12000){
    app.innerHTML='<div class="acc"><h1>مواعيدي</h1><p class="sub">التحميل واخد وقت أطول من المعتاد.</p>'
      +'<div class="bk"><div class="t">اتأكد إن النت شغال وجرب تاني.</div><p style="margin:10px 0 0;display:flex;gap:8px;flex-wrap:wrap">'
      +'<button class="btn" onclick="me()">جرب تاني</button>'
      +'<button class="btn gh" onclick="go(\'/\')">رجوع للرئيسية</button></p></div></div>'}}catch(e){}},45000);
  const hasRet=/[#?&](code|access_token|error_description)=/.test(location.search+location.hash);
  const err=hasRet?await TO(authReturn(),8000,''):'';
  const s=sess();
  if(s&&!FORCE_LOGIN&&sessionStorage.getItem('mrdk.rec')==='1')return recoveryForm();
  const loginScreen=function(err){app.innerHTML='<div class="acc"><h1>دخول المرضى</h1><p class="sub">سجّل بجوجل بضغطة واحدة وشوف كل حجوزاتك اللي عملتها وانت داخل بحسابك، من أي موبايل.</p>'
    +(s?'<div class="note" style="margin-bottom:12px">انت داخل بالفعل'+ (s.email?' ('+esc(s.email)+')':'') +'. <a href="/me" onclick="event.preventDefault();go(\'/me\')" style="color:var(--teal);font-weight:800">افتح صفحتي</a></div>':'')
    +(err?'<div class="note" style="margin-bottom:14px">الدخول محصلش. جرّب تاني، ولو المشكلة فضلت كلمنا.</div>':'')
    +'<button class="gsi" id="gsi"><svg class="glogo" viewBox="0 0 48 48" aria-hidden="true"><path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/><path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/><path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/><path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/></svg> الدخول بحساب جوجل</button>'+emailBox()
    +'<div class="note">الحجز من غير حساب شغال عادي ومش هيتغير. الحساب بس بيخليك تلاقي حجوزاتك في أي وقت.</div>'
    +'<p style="margin-top:18px"><button class="btn gh" onclick="go(\'/\')">اختار دكتور واحجز</button></p></div>';
    const _g=document.getElementById('gsi');if(_g)_g.onclick=signIn;emailBind();};
  const _s0=sess();
  if(!_s0&&!/[#?&](code|access_token|error_description)=/.test(location.search+location.hash)){return loginScreen('')}
  app.innerHTML='<div class="acc">'+skel((new URLSearchParams(location.search).get('t')||'home'))+'</div>';
  if(FORCE_LOGIN||!s){return loginScreen(err)}
  const pProf=TO(pfGet(),9000,pfCache());
  const pBook=TO(myBookingsR(),15000,{net:true});
  const pLinks=TO(myLinks(),12000,{ok:true,requests:[],clinics:[]});
  const pHealth=TO(hget(),12000,null);
  const pWeight=TO(wget(),12000,[]);
  let pf=await pProf;
  if(!pf||!pf.gender){
    let pend=null;try{pend=JSON.parse(localStorage.getItem('mrdk.pending_profile')||'null')}catch(e){}
    if(pend&&pend.gender&&await pfSet(pend)){try{localStorage.removeItem('mrdk.pending_profile')}catch(e){}pf=pend}
  }
  const g=(pf&&pf.gender)||'';
  if(!g){app.innerHTML=genderHtml();genderBind();return}
  PFN=pf;
  if(!pf.onboarded_at){OB.g=g;OB.k='intro';OB.w='';OB.h='';OB.lp='';OB.preg='';OB.mar='';OB.len='28';return obRender()}
  {const nl=document.getElementById('nv_hl');if(nl&&g==='male')nl.style.display='none'}
  const TB=new URLSearchParams(location.search).get('t')||'home';
  const needH=(TB==='home'||TB==='health'),needL=(TB==='home'||TB==='acc');
  const TOO=(p,ms,fb)=>Promise.race([Promise.resolve(p).catch(()=>fb),new Promise(r=>setTimeout(()=>r(fb),ms))]);
  const [rb,reqs,hlt,wgt]=await Promise.all([pBook,needL?pLinks:Promise.resolve({ok:true,requests:[],clinics:[]}),needH?pHealth:Promise.resolve(null),needH?pWeight:Promise.resolve([])]);
  IN_ME=true;WROWS=wgt;WLATEST=wgt[0]||null;
  if(rb.auth){setSess(null);return me()}
  if(rb.net)return bookingsErr(s);
  const list=rb.list;
  const tabH=new URLSearchParams(location.search).get('t')==='health';
  if(!Array.isArray(CL)||!CL.length){try{const x=await rpc('list_clinics');if(Array.isArray(x))CL=x}catch(e){}}
  const now=cairoNow(),nowk=now.date+'T'+tm(now.min);
  const key=b=>b.bdate+'T'+String(b.btime).slice(0,8);
  const isUp=b=>key(b)>=nowk&&!/cancel/i.test(b.status||'');
  const up=list.filter(isUp).sort((a,b)=>key(a)<key(b)?-1:1);
  const pa=list.filter(b=>!isUp(b)).sort((a,b)=>key(a)>key(b)?-1:1);
  const bActs=b=>{const c=(CL||[]).find(x=>x.id===b.clinic_id)||{},ph=waNum(c.phone||''),dt=dlabel(b.bdate)+' الساعة '+t12(String(b.btime).slice(0,5)),rf=b.ref?' (رقم الحجز '+b.ref+')':'';
    const w=t=>'https://wa.me/'+ph+'?text='+encodeURIComponent(t),map=b.address?mapUrl({address:b.address,city:''}):'';
    return '<div class="bact">'
      +(ph?'<a class="btn gh" href="'+w('السلام عليكم، عايز ألغي حجز يوم '+dt+rf+'. ممكن تأكدوا الإلغاء؟')+'" target="_blank" rel="noopener">اطلب إلغاء</a>':'')
      +(ph?'<a class="btn gh" href="'+w('السلام عليكم، عندي حجز يوم '+dt+rf+' وحابب أستفسر.')+'" target="_blank" rel="noopener">كلم العيادة</a>':'')
      +'<a class="btn gh" href="'+icsLink(b,c)+'" download="moradak-booking.ics">أضف للتقويم</a>'
      +(map?'<a class="btn gh" href="'+map+'" target="_blank" rel="noopener">الخريطة</a>':'')
      +'</div>'};
  const card=(b,past)=>'<div class="bk"'+(past?' style="opacity:.72"':'')+'><div class="h"><b>'+esc(b.doctor_name||b.clinic||'')+'</b>'
    +(/cancel/i.test(b.status||'')?'<span class="tag off">ملغي</span>':'<span class="tag">مؤكد</span>')+'</div>'
    +'<div class="t">'+esc(b.clinic||'')+(b.branch?' - '+esc(b.branch):'')+(b.address?' ('+esc(b.address)+')':'')+'</div>'
    +'<div class="t">'+dlabel(b.bdate)+' الساعة '+t12(String(b.btime).slice(0,5))+'</div>'
    +(b.reason?'<div class="t">سبب الزيارة: '+esc(b.reason)+'</div>':'')
    +'<div class="rf"><small>رقم الحجز</small><b>'+esc(b.ref||'')+'</b></div>'
    +(past||/cancel/i.test(b.status||'')?'':bActs(b))+'</div>';
  const lks=[...new Map(list.filter(b=>b.clinic_id).map(b=>[b.clinic_id,{id:b.clinic_id,name:b.clinic}])).values()];
  const ST={pending:'مستني موافقة العيادة',denied:'العيادة رفضت الطلب'};
  const male=g==='male', SFX=male?'':'ي', PR=male?'انت':'انتي';
  const T=g==='male'?'احجز':'احجزي';
  const cOf=b=>(CL||[]).find(x=>x.id===b.clinic_id)||{};
  const phOf=b=>waNum(cOf(b).phone||'');
  const waLink=(b,txt)=>{const ph=phOf(b);return ph?('https://wa.me/'+ph+'?text='+encodeURIComponent(txt)):''};
  const dtOf=b=>dlabel(b.bdate)+' الساعة '+t12(String(b.btime).slice(0,5));
  const nxt=up[0]||null, lastVisit=pa[0]||null;
  const reqHtml=reqs.length?'<div class="bk"><div class="h"><b>طلبات الربط اللي بعتّيها</b></div>'+reqs.map(r=>'<div class="h" style="margin:6px 0"><span>'+esc(r.clinic||'')+'</span><span class="tag'+(r.status==='denied'?' off':'')+'">'+(ST[r.status]||'')+'</span></div>').join('')+'</div>':'';
  const reqForm='<div class="bk"><div class="t" style="margin:0 0 8px"><b>اربط'+SFX+' حجوزاتك القديمة بعيادة</b></div><div class="t" style="margin:0 0 8px">اختار'+SFX+' العيادة واكتب'+SFX+' رقم الموبايل اللي حجزت'+SFX+' بيه. العيادة هتراجع الطلب وتوافق.</div>'
    +'<div style="display:grid;gap:8px"><select id="lk_c" style="padding:10px;border:1px solid var(--line);border-radius:12px;font-family:inherit"><option value="">اختار'+SFX+' العيادة</option>'+(CL||[]).map(c=>'<option value="'+esc(c.id)+'">'+esc(c.name)+(c.doctor_name?' - '+esc(c.doctor_name):'')+'</option>').join('')+'</select>'
    +'<input id="lk_p" dir="ltr" inputmode="tel" placeholder="رقم الموبايل اللي حجزت'+SFX+' بيه" style="padding:10px;border:1px solid var(--line);border-radius:12px;font-family:inherit"><button class="btn" id="lk_s">ابع'+SFX+' طلب الربط</button><div id="lk_m" class="t" style="margin:0"></div></div></div>';
  const lkHtml=lks.length?lks.map(c=>'<div class="bk"><div class="h"><b>'+esc(c.name||'')+'</b><button class="btn gh ul" data-cl="'+esc(c.id)+'" data-nm="'+esc(c.name||'')+'" style="padding:5px 11px;font-size:12.5px">فصل الربط</button></div><div class="t">حجوزاتك عند العيادة دي ظاهرة لحسابك بس.</div></div>').join(''):'<div class="bk"><div class="t">لسه مفيش عيادة مربوطة بحسابك.</div></div>';

  // ---------- card builders ----------
  const CF_ON=false,CANCEL_ON=true;
  const apptActions=(b,pri)=>{const ph=phOf(b),map=b.address?mapUrl({address:b.address,city:''}):'';
    return '<div class="bact">'
      +(b.patient_confirmed_at?'<span class="tag">تم التأكيد ✓</span>':(CF_ON?'<button class="btn'+(pri?'':' gh')+'" data-cf="'+esc(b.ref||'')+'">تأكيد الحضور</button>':''))
      +(CANCEL_ON&&b.ref?'<button class="btn gh" data-cxl="'+esc(b.ref)+'">إلغاء الميعاد</button>':'')
      +(CANCEL_ON&&b.ref?'<button class="btn gh" data-mv="'+esc(b.ref)+'">تأجيل</button>':'')
      +((!CANCEL_ON)&&ph?'<a class="btn gh" href="'+waLink(b,'السلام عليكم، عايز أأجل حجز يوم '+dtOf(b)+(b.ref?' (رقم الحجز '+b.ref+')':''))+'">تأجيل</a>':'')
      +(map?'<a class="btn gh" href="'+map+'" target="_blank" rel="noopener">اتجاهات</a>':'')
      +(ph?'<a class="btn gh" href="'+waLink(b,'السلام عليكم، عندي حجز يوم '+dtOf(b)+(b.ref?' (رقم الحجز '+b.ref+')':''))+'">كلم'+SFX+' العيادة</a>':'')
      +'</div>'};
  const apptCard=(b,big,pri,acts,noCf)=>{const c=cOf(b);
    return '<div class="bk"'+(big?' style="border-color:#cdeeee;box-shadow:0 10px 26px rgba(12,60,60,.07)"':' style="opacity:.9"')+'>'
      +'<div class="h"><b>'+esc(b.doctor_name||b.clinic||'')+'</b>'+(/cancel/i.test(b.status||'')?'<span class="tag off">ملغي</span>':'<span class="tag">'+(noCf?'مؤكد':(b.patient_confirmed_at?'مؤكد':'مستني تأكيدك'))+'</span>')+'</div>'
      +(big?'<div style="font-size:20px;font-weight:800;color:var(--navy);margin:6px 0 2px">'+esc(dtOf(b))+'</div>':'<div class="t">'+esc(dtOf(b))+'</div>')
      +'<div class="t">'+esc(b.clinic||'')+(b.branch?' - '+esc(b.branch):'')+'</div>'
      +(big&&c.specialty?'<div class="t">'+esc(c.specialty)+'</div>':'')
      +(b.ref?'<div class="rf"><small>رقم الحجز</small><b>'+esc(b.ref)+'</b></div>':'')
      +((big||acts)?apptActions(b,pri):'')+'</div>'};
  const bookCard='<div class="bk"><div class="h"><b>'+T+' ميعاد جديد</b></div><div class="t">اختار'+SFX+' الدكتور والفرع والميعاد المتاح في دقيقة.</div><p style="margin:10px 0 0"><button class="btn" onclick="go(\'/\')">'+T+' ميعاد</button></p></div>';
  const clinicRow=lks.length?('<div class="bk" data-goto="acc" style="cursor:pointer"><div class="h"><b>العيادات المرتبطة</b><span class="tag">'+lks.length+'</span></div><div class="t">'+esc(lks.map(c=>c.name).join(' · '))+'</div></div>')
    :('<div class="bk"><div class="h"><b>العيادات المرتبطة</b></div><div class="hm-empty">'
      +'<div class="hm-ico"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 21h18"/><path d="M5 21V8l7-5 7 5v13"/><path d="M10 21v-6h4v6"/></svg></div>'
      +'<p>لسه مفيش عيادة مربوطة بحسابك</p><small>لما تحجز'+SFX+' عند دكتورة، حجوزاتك وتقاريرك تظهر هنا.</small>'
      +'<button class="hm-btn" onclick="go(\'/\')">اكتشف'+SFX+' الأطباء واحجز'+SFX+' موعدك</button></div></div>');

  // ---------- today status line ----------
  let statusCard='';
  if(!male){
    if(hlt&&hlt.mode==='pregnancy'&&hlt.last_period){const d=dfs(now.date,hlt.last_period),w=Math.floor(d/7),left=Math.max(0,280-d);
      const edd=addDays(hlt.last_period,280),pct=Math.min(100,Math.round(d/280*100));
      statusCard='<div class="bk hm-pri" data-goto="health" style="cursor:pointer"><div class="hm-h"><b>متابعة الحمل</b><span class="hm-tag">الأسبوع '+w+'</span></div>'
        +'<div class="hm-week"><b>'+w+'</b><span>من 40 أسبوع</span></div>'
        +'<div class="hm-bar"><i style="width:'+pct+'%"></i></div>'
        +'<div class="hm-bar-lbl"><span>بداية الحمل</span><span>فاضل '+left+' يوم</span></div>'
        +'<div class="hm-rows">'
        +'<div class="hm-row"><span>الولادة المتوقعة</span><b>'+dlabel(edd)+' '+edd.slice(0,4)+'</b></div>'
        +'<div class="hm-row"><span>حالة المتابعة</span><span class="hm-ok"><i>✓</i>متابعة الحمل ماشية</span></div>'
        +(nxt?'<div class="hm-row"><span>الميعاد الجاي</span><b>'+dlabel(nxt.bdate)+' · '+t12(String(nxt.btime).slice(0,5))+'</b></div>':'')
        +'</div></div>'}
    else if(hlt&&hlt.last_period){const len=hlt.cycle_len||28,d=dfs(now.date,hlt.last_period),day=(d%len)+1,late=d>len?d-len:0;
      statusCard='<div class="bk" data-goto="health" style="cursor:pointer"><div class="h"><b>حالتك النهاردة</b><span class="tag">الدورة</span></div>'
        +'<div style="font-size:19px;font-weight:800;color:var(--navy);margin:4px 0 0">يوم '+day+' من دورتك</div>'
        +(late?'<div class="vd warn"><span class="ck">!</span>الدورة متأخرة '+late+' يوم</div>':'<div class="vd ok"><span class="ck">✓</span>الدورة في ميعادها</div>')
        +'<div class="why">طول دورتك '+len+' يوم، وآخر دورة بدأت '+dlabel(hlt.last_period)+'.</div>'
        +'<div class="esc">لو الدورة مش منتظمة كلم'+SFX+' دكتورة.</div></div>'}
    else statusCard='<div class="bk" data-goto="health" style="cursor:pointer"><div class="h"><b>حالتك النهاردة</b></div><div class="t">سجّل'+SFX+' أول يوم في دورتك عشان نتابع معاك.</div></div>';
  }

  // ---------- محتاج منك (due today only, max 3) ----------
  const dueRows=[];
  const DISM=(()=>{try{return JSON.parse(localStorage.getItem('mrdk.dismiss')||'{}')}catch(e){return {}}})();
  const todayKey=now.date;
  if(CF_ON&&nxt&&!nxt.patient_confirmed_at&&nxt.bdate<=addDays(now.date,3)&&nxt.bdate>=now.date)
    dueRows.push('<div class="h" style="margin:6px 0"><span>أكد'+SFX+' حضورك لميعاد '+dlabel(nxt.bdate)+'</span><button class="btn gh" data-cf="'+esc(nxt.ref||'')+'" style="padding:6px 12px;font-size:12.5px">تأكيد</button></div>');
  let REMS=[];
  try{
    const rr=(TB==='home'||TB==='health')?await famTable('health_reminders?order=created_at.asc'):[];
    if(Array.isArray(rr))REMS=rr.filter(r=>r.enabled);
    if(Array.isArray(rr))rr.filter(r=>r.enabled&&!DISM['rem:'+r.id+':'+todayKey]).slice(0,2).forEach(r=>{
      dueRows.push('<div class="h" style="margin:6px 0"><span>تذكير: '+esc(r.title||'')+(r.at_time?' الساعة '+t12(String(r.at_time).slice(0,5)):'')+'</span><button class="btn gh" data-dm="rem:'+esc(r.id)+':'+todayKey+'" style="padding:6px 12px;font-size:12.5px">تمام</button></div>')});
  }catch(e){}
  if(!WLATEST||dfs(now.date,String(WLATEST.measured_at).slice(0,10))>7)
    dueRows.push('<div class="h" style="margin:6px 0"><span>'+(WLATEST?'فات أسبوع على آخر وزن':'لسه مسجلت'+SFX+'ش وزنك')+'</span><button class="btn gh" data-goto="health" style="padding:6px 12px;font-size:12.5px">سجّل'+SFX+'</button></div>');
  const dueCard=dueRows.length?('<div class="bk"><div class="h"><b>محتاج منك</b><span class="tag">النهاردة</span></div>'+dueRows.slice(0,3).join('')+'</div>'):'';

  // ---------- آخر وزن (compact + sparkline) ----------
  const sparkRows=(WROWS||[]).slice(0,6).slice().reverse();
  const spark=(()=>{const W=76,H=30,pad=4;
    if(!sparkRows.length)return '';
    if(sparkRows.length===1)return '<svg width="'+W+'" height="'+H+'" viewBox="0 0 '+W+' '+H+'" aria-hidden="true"><circle cx="'+(W-6)+'" cy="'+(H/2)+'" r="3.4" fill="#159E9B"/></svg>';
    const vs=sparkRows.map(r=>Number(r.v1)).filter(v=>isFinite(v));
    if(vs.length<2)return '';
    const hi=Math.max.apply(null,vs),lo=Math.min.apply(null,vs),sp=(hi-lo)||1;
    const pts=vs.map((v,i)=>((i*(W-2*pad)/(vs.length-1))+pad).toFixed(1)+','+(H-pad-((v-lo)/sp)*(H-2*pad)).toFixed(1)).join(' ');
    const lx=(W-pad).toFixed(1),ly=(H-pad-((vs[vs.length-1]-lo)/sp)*(H-2*pad)).toFixed(1);
    return '<svg width="'+W+'" height="'+H+'" viewBox="0 0 '+W+' '+H+'" aria-hidden="true"><polyline points="'+pts+'" fill="none" stroke="#159E9B" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/><circle cx="'+lx+'" cy="'+ly+'" r="2.6" fill="#159E9B"/></svg>'})();
  const wDelta=(()=>{const ms=wmonths();if(ms.length<2)return '';const d=+(ms[ms.length-1].v-ms[ms.length-2].v).toFixed(1);
    if(d===0)return 'ثابت الشهر ده';return d<0?('نزلت '+Math.abs(d)+' كجم'):('زودت '+d+' كجم')})();
  const wPrev=(WROWS&&WROWS[1])?WROWS[1]:null;
  const wDiff=(WLATEST&&wPrev&&WLATEST.v1!=null&&wPrev.v1!=null)?+(Number(WLATEST.v1)-Number(wPrev.v1)).toFixed(1):null;
  const wDiffTxt=wDiff===null?'':(wDiff===0?'زي القياس اللي قبله بالظبط':(wDiff<0?'نازل'+SFX+' <b>'+Math.abs(wDiff)+' كجم</b> عن القياس اللي قبله':'زودت'+SFX+' <b>'+wDiff+' كجم</b> عن القياس اللي قبله'));
  const wMini=WLATEST?('<div class="bk"><div class="hm-h"><b>آخر وزن</b><span class="hm-tag">'+esc(wd(WLATEST.measured_at))+'</span></div>'
    +'<div class="hm-w"><div><div class="hm-wv">'+esc(String(WLATEST.v1))+'<small>كجم</small></div>'
    +(wDiffTxt?'<div class="hm-delta">'+wDiffTxt+'</div>':'')
    +'</div>'+spark+'</div>'
    +'<button class="hm-btn gh" onclick="history.replaceState(null,\'\',\'/me?t=health\');me();setTimeout(function(){var e=document.getElementById(\'wcard\');if(e)e.scrollIntoView({block:\'start\'})},700)">سجّل'+SFX+' قياس جديد</button></div>'):'';

  // ---------- tabs ----------
  const TAB=new URLSearchParams(location.search).get('t')||'home';
  const isPreg=(!male&&hlt&&hlt.mode==='pregnancy'&&hlt.last_period)?1:0;
  const isCycle=(!male&&hlt&&hlt.last_period&&hlt.mode!=='pregnancy')?1:0;
  const fname=(PFN&&PFN.full_name)?String(PFN.full_name).trim().split(' ')[0]:'';
  const secT=t=>'<div class="hm-sec">'+t+'</div>';
  // 1) welcome
  const secWelcome='<div class="hm-hello"><b>'+(fname?'أهلاً '+esc(fname):'أهلاً بيك'+SFX)+'</b><span>يارب تكون'+SFX+' بخير النهاردة · '+dlabel(now.date)+'</span></div>';
  // 2) main card by account state
  const generalCard='<div class="bk hm-pri"><div class="hm-h"><b>حالتك الصحية</b><span class="hm-tag">متابعة عامة</span></div>'
    +'<div class="t" style="margin:8px 0 0">لسه مفيش متابعة مسجلة على حسابك. سجّل'+SFX+' وزنك أو ابدأ'+SFX+' متابعة الدورة من «صحتي» ونعرض'+SFX+' هنا ملخص واضح.</div>'
    +'<button class="hm-btn gh" onclick="history.replaceState(null,\'\',\'/me?t=health\');me()">افتح'+SFX+' صحتي</button></div>';
  const mainCard=isPreg?statusCard:(isCycle?statusCard:generalCard);
  // 3) next follow-up
  const secNext=secT('الميعاد الجاي')+(nxt?apptCard(nxt,1,1,0,1):bookCard);
  // 4) health summary + shortcuts
  const shortcuts='<div class="hm-links">'
    +'<button class="hm-link" onclick="history.replaceState(null,\'\',\'/me?t=health\');me()">صحتي<small>الوزن والدورة</small></button>'
    +'<button class="hm-link" onclick="go(\'/report\')">تقرير للدكتورة<small>صفحة واحدة</small></button>'
    +'</div>';
  const secSummary=(WLATEST||isCycle)?(secT('ملخصك الصحي')+(WLATEST?wMini:'')+shortcuts):'';
  // 5) doctors and clinics
  const secClinics=secT('العيادة والدكاترة')+clinicRow;
  const homeHtml=secWelcome+mainCard+secNext+secSummary+dueCard+secClinics;
  const appHtml='<h1>مواعيدي</h1><p class="sub">'+(up.length?'عندك '+up.length+' ميعاد جاي':'لسه مفيش مواعيد جاية')+'</p>'
    +((nxt&&dfs(String(nxt.bdate).slice(0,10),now.date)>=0&&dfs(String(nxt.bdate).slice(0,10),now.date)<=3)?'<div class="bk"><div class="h"><b>ميعادك قرّب</b><span class="tag">'+(dfs(String(nxt.bdate).slice(0,10),now.date)===0?'النهاردة':(dfs(String(nxt.bdate).slice(0,10),now.date)===1?'بكرة':'بعد '+dfs(String(nxt.bdate).slice(0,10),now.date)+' يوم'))+'</span></div><div class="t">'+esc(dtOf(nxt))+' — '+esc(nxt.clinic||'')+'</div><div class="esc">لو مش هتقدري تجي، الغيه من تحت عشان الميعاد يفضى لحد تاني.</div></div>':'')
    +'<div class="tabs" role="tablist" style="margin-bottom:12px"><button class="tb seg on" data-seg="up" role="tab">الجاية</button><button class="tb seg" data-seg="pa" role="tab">الفاتتة</button></div>'
    +'<div id="segUp">'+(up.length?up.map((b,i)=>apptCard(b,i===0,0,true)).join(''):'<div class="bk"><div class="t">مفيش مواعيد جاية.</div></div>')
    +bookCard+'</div>'
    +'<div id="segPa" hidden>'+(pa.length?pa.map(b=>apptCard(b,0,0)).join(''):'<div class="bk"><div class="t">مفيش مواعيد فاتتة.</div></div>')
    +(lastVisit?('<div class="bk"><div class="h"><b>آخر زيارة</b></div><div class="t">'+esc(dtOf(lastVisit))+'</div><p style="margin:10px 0 0"><button class="btn gh" onclick="go(\'/\')">'+T+' تاني</button></p></div>'):'')+'</div>';

  // ---------- ملخص الأسبوع + شارة الاستمرارية ----------
  const wkNum=ds=>{const t=new Date(String(ds).slice(0,10)+'T00:00:00Z');const dow=(t.getUTCDay()+6)%7;t.setUTCDate(t.getUTCDate()-dow);
    const y=t.getUTCFullYear(),jan1=new Date(Date.UTC(y,0,1));return y+'-'+Math.floor((t-jan1)/86400000/7)};
  const wKeys=[...new Set(WROWS.map(r=>wkNum(r.measured_at)))];
  const streak=(()=>{let d=new Date(now.date+'T00:00:00Z');const dow=(d.getUTCDay()+6)%7;d.setUTCDate(d.getUTCDate()-dow);
    const back=[];for(let i=0;i<9;i++){back.push(wkNum(d.toISOString().slice(0,10)));d.setUTCDate(d.getUTCDate()-7)}
    let i=wKeys.indexOf(back[0])<0?1:0,n=0;for(;i<back.length;i++){if(wKeys.indexOf(back[i])>-1)n++;else break}return n})();
  const wkW=WROWS.filter(r=>wkNum(r.measured_at)===wkNum(now.date));
  const wkDelta=(()=>{const ms=wmonths();if(ms.length<2)return null;return +(ms[ms.length-1].v-ms[ms.length-2].v).toFixed(1)})();
  const wkApt=(()=>{if(!nxt)return null;const d=dfs(String(nxt.bdate).slice(0,10),now.date);return d>=0&&d<=7?d:null})();
  const wkRows=[];
  wkRows.push('<div class="h" style="margin:6px 0"><span>الوزن</span><b>'+(wkW.length?('سجلت'+SFX+' '+wkW.length+' مرة'):'مفيش قياس الأسبوع ده')+'</b></div>');
  if(wkDelta!==null)wkRows.push('<div class="h" style="margin:6px 0"><span>الاتجاه</span><b>'+(wkDelta===0?'ثابت':(wkDelta<0?'نازل ':'زايد ')+Math.abs(wkDelta)+' كجم')+'</b></div>');
  wkRows.push('<div class="h" style="margin:6px 0"><span>المواعيد</span><b>'+(wkApt===null?'مفيش ميعاد الأسبوع ده':(wkApt===0?'ميعادك النهاردة':(wkApt===1?'ميعادك بكرة':'ميعادك بعد '+wkApt+' يوم')))+'</b></div>');
  wkRows.push('<div class="h" style="margin:6px 0"><span>التذكيرات</span><b>'+(REMS.length?REMS.length+' تذكير شغال':'مفيش تذكيرات')+'</b></div>');
  const wkCard='<div class="bk"><div class="h"><b>ملخص الأسبوع</b>'+(streak>1?'<span class="tag">'+streak+' أسابيع متواصلة ✓</span>':'')+'</div>'+wkRows.join('')
    +'<div class="why">الحساب من بياناتك إنت'+SFX+'، من غير أي مشاركة مع حد.</div></div>';

  const healthHtmlTab='<h1>صحتي</h1><p class="sub">أرقامك ومتابعتك، كلها خاصة بيك'+SFX+' بس.</p>'
    +(male?'':'<div id="wtop">'+wcard()+'</div>')
    +wkCard
    +(male?'<div id="mhl">'+await famHealth()+'</div>':'<div id="hlt">'+healthHtml(hlt,now.date)+'</div><div id="hmd"></div>')
    +'<div class="bk" data-goto="report" style="cursor:pointer"><div class="h"><b>تقرير جاهز للدكتورة</b><span class="tag">PDF</span></div><div class="t">ملخص الوزن والدورة والمواعيد في صفحة واحدة تاخد'+SFX+'ها معاك'+SFX+'.</div></div>'
    +'<div class="bk"><div class="h"><b>بياناتك الصحية</b></div><div class="t" style="opacity:.75">تقدر'+SFX+' تمسح'+SFX+' بياناتك الصحية في أي وقت. الحذف نهائي ومش بيرجع.</div><div id="dxbox" style="margin-top:8px"></div></div>';
  const accHtml='<h1>حسابي</h1><p class="sub">'+esc(s.email||'داخل بحساب جوجل')+'</p>'
    +'<div class="bk"><div class="h"><b>الملف</b></div>'
    +'<div class="t">النوع: '+(male?'ذكر':'أنثى')+(PFN&&PFN.full_name?' · '+esc(PFN.full_name):'')+(PFN&&PFN.age?' · '+esc(String(PFN.age))+' سنة':'')+(PFN&&PFN.phone?' · '+esc(PFN.phone):'')+'</div></div>'
    +'<div class="bk" data-goto="family" style="cursor:pointer"><div class="h"><b>حساب العيلة</b></div><div class="t">اربط'+SFX+' حسابك بشريكك، واختار'+SFX+' اللي يتشارك.</div></div>'
    +'<h2>العيادات المرتبطة</h2>'+lkHtml+reqHtml+reqForm
    +'<h2>الإعدادات</h2><div class="bk"><div class="h"><b>التنبيهات</b></div><div id="pshbox"></div></div>'
    +'<div class="bk"><button class="btn gh" style="width:100%" onclick="signOut()">تسجيل خروج</button></div>';
  const body=TAB==='app'?appHtml:TAB==='health'?healthHtmlTab:TAB==='acc'?accHtml:homeHtml;
  const navIt=(k,label,icon)=>'<button class="'+(TAB===k?'on':'')+'" data-tab2="'+k+'"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'+icon+'</svg><span>'+label+'</span></button>';
  app.innerHTML='<div class="acc'+(TAB==='home'?' hmhome':'')+'">'+body
    +'<nav class="pnav">'
    +navIt('home','الرئيسية','<path d="M3 11l9-8 9 8"/><path d="M5 10v10h14V10"/>')
    +navIt('app','مواعيدي','<rect x="3" y="5" width="18" height="16" rx="3"/><path d="M8 3v4M16 3v4M3 10h18"/>')
    +navIt('health','صحتي','<path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.5A4 4 0 0 1 19 10c0 5.6-7 10-7 10z"/>')
    +navIt('acc','حسابي','<circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 4-6 8-6s8 2 8 6"/>')
    +'</nav></div>';
  app.querySelectorAll('[data-tab2]').forEach(b=>b.onclick=()=>{const k=b.dataset.tab2;history.replaceState(null,'',k==='home'?'/me':'/me?t='+k);me()});
  app.querySelectorAll('[data-goto]').forEach(el=>el.onclick=e=>{if(e.target.closest('button,a'))return;const k=el.dataset.goto;
    if(k==='family')return go('/family');if(k==='report')return go('/report');history.replaceState(null,'',k==='home'?'/me':'/me?t='+k);me()});
  app.querySelectorAll('[data-seg]').forEach(b=>b.onclick=()=>{const up=b.dataset.seg==='up';
    app.querySelectorAll('[data-seg]').forEach(x=>x.classList.toggle('on',x===b));
    const a=document.getElementById('segUp'),p=document.getElementById('segPa');if(a)a.hidden=!up;if(p)p.hidden=up});
  app.querySelectorAll('[data-mv]').forEach(btn=>btn.onclick=()=>{
    const ref=btn.dataset.mv,box=btn.closest('.bact');if(!box)return;
    box.innerHTML='<div style="display:grid;gap:8px;width:100%;text-align:start">'
      +'<div class="t" style="margin:0"><b>اختار'+SFX+' الميعاد الجديد</b></div>'
      +'<input type="date" id="mv_d" min="'+now.date+'" style="padding:10px;border:1px solid var(--line);border-radius:12px;font-family:inherit">'
      +'<input type="time" id="mv_t" step="900" style="padding:10px;border:1px solid var(--line);border-radius:12px;font-family:inherit">'
      +'<button class="btn" id="mv_go">احفظ الميعاد الجديد</button><div class="t" id="mv_m" style="margin:0"></div></div>';
    const g=document.getElementById('mv_go');
    g.onclick=async()=>{const d=(document.getElementById('mv_d')||{}).value,t=(document.getElementById('mv_t')||{}).value,m=document.getElementById('mv_m');
      if(!d||!t){m.textContent='اختار'+SFX+' اليوم والساعة';return}
      g.disabled=true;m.textContent='بنحفظ...';
      const r=await famRpc('mrdk_move_booking',{p_ref:ref,p_bdate:d,p_btime:t});
      if(r&&r.__err){m.textContent=r.__err;g.disabled=false;return}
      alert('الميعاد اتغير، والعيادة شافته على طول.');me()}});
  app.querySelectorAll('[data-cxl]').forEach(b=>b.onclick=async()=>{
    if(!confirm('هتلغي الميعاد؟ الميعاد هيفضى للعيادة ومش هيرجع تاني.'))return;
    b.disabled=true;b.textContent='بنلغي...';
    const r=await famRpc('mrdk_cancel_booking',{p_ref:b.dataset.cxl});
    if(r&&r.__err){alert(r.__err);b.disabled=false;b.textContent='إلغاء الميعاد';return}
    alert(r&&r.late?'اتلغى — ده إلغاء متأخر (أقل من ٣ ساعات من الميعاد) والفرع هتشوفه.':'اتلغى الميعاد، والفرع رجع فاضي.');
    me()});
  app.querySelectorAll('[data-dm]').forEach(b=>b.onclick=()=>{const k=b.dataset.dm;const d=(()=>{try{return JSON.parse(localStorage.getItem('mrdk.dismiss')||'{}')}catch(e){return {}}})();d[k]=1;try{localStorage.setItem('mrdk.dismiss',JSON.stringify(d))}catch(e){}me()});
  app.querySelectorAll('[data-cf]').forEach(b=>b.onclick=async()=>{const ref=b.dataset.cf;if(!ref)return;b.disabled=true;
    const r=await famRpc('mrdk_booking_confirm',{p_ref:ref});
    if(r&&r.__err){alert(r.__err);b.disabled=false;return}me()});
  wbind();
  {const pb=document.getElementById('pshbox');if(pb)pushBox(pb)}{const db=document.getElementById('dxbox');if(db)dataBox(db)}
  {const hb=document.getElementById('hlt');if(hb)healthBind(hb,hlt,now.date)}
  {const mh=document.getElementById('mhl');if(mh)famBindHealth(()=>{history.replaceState(null,'','/me?t=health');me()})}
  {const mb=document.getElementById('hmd');if(mb&&hlt&&hlt.mode==='pregnancy'){const x=await mget();if(x!==null){mb.innerHTML=medsHtml(x,now);medsBind(mb,now)}}}
  {const lkS=document.getElementById('lk_s');if(lkS)lkS.onclick=async()=>{const c=document.getElementById('lk_c').value,ph=document.getElementById('lk_p').value,m=document.getElementById('lk_m');
    if(!c){m.textContent='اختار'+SFX+' العيادة';return}if(!ph.trim()){m.textContent='اكتب'+SFX+' رقم الموبايل';return}
    lkS.disabled=true;const r=await urpc('patient_request_link',{p_clinic:c,p_phone:ph});
    if(r&&r.ok)return me();lkS.disabled=false;
    m.textContent=({phone:'رقم الموبايل مش صحيح',linked:'حسابك مربوط بالعيادة دي بالفعل',limit:'عندك طلبات كتير مستنية، استني ردها',busy:'جرّب'+SFX+' بعد شوية',clinic:'العيادة مش متاحة'})[r&&r.error]||'مش اتبعت، جرّب'+SFX+' تاني'}}
  app.querySelectorAll('.ul').forEach(b=>b.onclick=async()=>{if(!confirm('هتفصل ربط حسابك بعيادة '+b.dataset.nm+'؟'))return;
    b.disabled=true;const r=await urpc('unlink_clinic',{p_clinic:b.dataset.cl});
    if(r&&r.ok)return me();alert('مش حصل، جرّب'+SFX+' تاني');b.disabled=false});
  if(!s.email){const t=await token();if(t){try{const r=await fetch(SB+'/auth/v1/user',{headers:{apikey:KEY,authorization:'Bearer '+t}});const j=await r.json();
    if(j&&j.email){const c=sess()||{};c.email=j.email;setSess(c);const w=document.querySelector('.acc .who');if(w)w.textContent=j.email}}catch(e){}}}}
