// ---- small helpers for the pages below
const XI=sv('<path d="M1.500 1.500l9 9M10.500 1.500l-9 9"/>',12,12,'#1F2A37',1.7),CX=`<button type="button" class="cx" data-no aria-label="Close">${XI}</button>`;
const plain=()=>sx.classList.remove('tall');
const later1=(ms,f)=>{const g=gen;return setTimeout(()=>{if(g===gen)f();},ms);};
// one text goes before the next one comes, so two never overlap
const retext=async(e,t)=>{if(e.dataset.t===t)return;e.dataset.t=t;if(calm||ph.classList.contains('nt')){e.textContent=t;return;}e.classList.add('hush');await wait(120);if(e.dataset.t!==t)return;e.textContent=t;e.offsetWidth;e.classList.remove('hush');};

// ---- the cashback strip. It comes up off the bar once, a coin rolls in, then the saving goes down under the price
const strip=$('.cs'),cw=$('.cw');let coins=[];
const coinOff=()=>{coins.forEach(clearTimeout);coins=[];delete ph.dataset.coin;};
const coin=start=>{coinOff();if(calm)return;ph.dataset.coin='wait';
 coins.push(later1(start,()=>{ph.dataset.coin='roll';cw.style.transform='';const c=$('img',cw),d=c.getBoundingClientRect().left-ph.getBoundingClientRect().left+34;
  c.animate([{transform:`translateX(${-d}px) rotate(${-d/14}rad)`},{transform:'none'}],{duration:1250,delay:220,easing:'cubic-bezier(.3,.6,.2,1)',fill:'both'});
  $$('s',cw).forEach((w,i)=>w.animate([{opacity:0,transform:'translateX(-5px)'},{opacity:1,transform:'none'}],{duration:540,delay:850+i*70,easing:'cubic-bezier(.2,.7,.2,1)',fill:'both'}));}));
 coins.push(later1(start+1650,()=>{const k={duration:800,easing:'cubic-bezier(.45,0,.35,1)'},w=$('.cw>u'),dx=24-(w.getBoundingClientRect().left-ph.getBoundingClientRect().left);
  ph.dataset.coin='down';$('img',cw).animate([{opacity:1},{opacity:0}],{duration:240,easing:'ease-in-out',fill:'forwards'});
  w.animate([{transform:'none'},{transform:`translate(${dx}px,72px) scale(.857)`}],{...k,fill:'forwards'});
  $('.pr>.m').animate([{transform:'translateY(12px)'},{transform:'none'}],k);$('.pr em').animate([{opacity:0,transform:'translateY(-4px)'},{opacity:1,transform:'none'}],{duration:360,delay:440,easing:'ease-out',fill:'backwards'});
  coins.push(later1(820,()=>{coinOff();$$('img,u,s',cw).forEach(e=>e.getAnimations().forEach(a=>a.cancel()));}));}));};

// ---- offers for this booking
const ln2=d=>`<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#4B5563" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">${d}</svg>`;
const OF={
 cash:{p:'<img src="img/coin.png" alt="">',v:'Up to £500 back',n:'Property cashback',s:'£400, plus £100 extra while it lasts',ok:1,on:'Up to £500 cashback applied',t:'Get up to £400 back on this booking, plus an extra £100 while it lasts.'},
 fest:{p:ln2('<rect x="3.5" y="9" width="17" height="4" rx="1"/><path d="M5 13v6.500a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V13M12 9v11.500M12 9S10.800 4 8.200 4C5.500 4 5.700 8 8 8.700 9.300 9 12 9 12 9zM12 9s1.200-5 3.800-5C18.500 4 18.300 8 16 8.700 14.700 9 12 9 12 9z"/>'),v:'Up to £200 of perks',n:'Amberfest',s:'For stays of 40 weeks or more',ok:1,on:'Up to £200 of perks applied',t:'Up to £200 worth of perks when you book a stay of 40 weeks or more.'},
 loyal:{p:ln2('<path d="M20 11.500a8 8 0 0 0-14.300-4.400L3.500 9.500"/><path d="M3.500 4.500v5h5"/><path d="M4 12.500a8 8 0 0 0 14.300 4.400l2.200-2.400"/><path d="M20.500 19.500v-5h-5"/>'),v:'£250 bonus',n:'Loyalty bonus',s:'Only if you’ve booked with amber before',t:'A £250 bonus when you book your next stay with amber again.'},
 early:{p:ln2('<circle cx="12" cy="12" r="8.500"/><path d="M12 7.500V12l3 2"/>'),v:'Save £20 a week',n:'Early bird',s:'Only on some rooms, not this one',t:'£20 off every week when you book one of the early bird rooms.'}};
const DOTS=[['#8FD9AE',-62,-20,6],['#F2CF7E',-46,-50,5],['#FFB3C1',-14,-64,6],['#8FD9AE',24,-60,5],['#F2CF7E',54,-40,6],['#FFB3C1',66,-8,5],['#F2CF7E',-66,14,4],['#8FD9AE',60,24,4]];
const oa=$('.o-all');oa.innerHTML=`<div class="o-d" data-ox></div><div class="o-l" role="dialog" aria-label="Applicable offers">${STATUS}<div class="o-h">Applicable offers<button type="button" class="cx" data-ox aria-label="Close">${XI}</button></div><div class="o-c">${Object.entries(OF).map(([k,o])=>`<div class="oc ${o.ok?'':'no2'}" data-c="${k}"><div class="ot"><u class="pic">${o.p}</u><span><b>${o.v}</b><i>${o.n}</i></span><button type="button" class="ap" data-oa="${k}" ${o.ok?'':'aria-disabled="true"'}><s>Apply</s><s>Remove</s></button></div><div class="ob"><i>${o.s}</i><button type="button" data-od="${k}">Details</button></div></div>`).join('')}</div></div>
<div class="o-d o2" data-og></div><div class="o-i" role="dialog" aria-label="Offer"></div><div class="o-d o3" data-oy></div><div class="o-p" data-oy><div class="pi"><div class="dots">${DOTS.map(([c,x,y,s])=>`<u style="--x:${x}px;--y:${y}px;width:${s}px;height:${s}px;background:${c}"></u>`).join('')}</div><u class="bigp"></u></div><i></i><b></b><p>Taking you to payment</p><button type="button">Yay!</button></div>`;
let offer='',ojob=0;const OL=$('.o-l'),OI=$('.o-i'),OP=$('.o-p'),ow=$('.os .ow');
const omark=()=>{$$('.oc').forEach(e=>e.classList.toggle('on2',e.dataset.c===offer));$('.os').classList.toggle('has',!!offer);retext(ow,offer?OF[offer].on:'Applicable offers · £500');};
const oshow=(e,on)=>{e.classList.toggle('y',on);if(e.previousElementSibling)e.previousElementSibling.classList.toggle('y',on);oa.classList.toggle('y',!!$('.o-l.y,.o-i.y,.o-p.y'));};
const offers=()=>{if(!busy)oshow(OL,true);};
const olast=k=>{const o=OF[k];OI.innerHTML=`<i class="gb"></i><div class="hh pol"><b>${o.n}</b><button type="button" class="cx" data-og aria-label="Close">${XI}</button></div><div class="oi"><div class="ot"><u class="pic">${o.p}</u><span><b>${o.v}</b><i>${o.s}</i></span></div><p>${o.t}</p><button type="button" class="okb" data-og>Got it</button></div>`;OI.offsetWidth;oshow(OI,true);};
// the gateway is put there under the pop-up, so nothing has to move twice
const opay=async()=>{const j=++ojob,g=gen;ph.classList.add('nowp','paid');oshow(OP,false);await wait(calm?0:140);if(j!==ojob||g!==gen)return;oshow(OL,false);await wait(600);if(g===gen)ph.classList.remove('nowp');};
const oapply=async k=>{const o=OF[k],j=++ojob,g=gen;$('.bigp').innerHTML=o.p;$('.bigp').classList.toggle('coin',k==='cash');$('.o-p>i').textContent=o.n+' applied';$('.o-p>b').textContent=o.v;OP.classList.remove('roll');OP.offsetWidth;OP.classList.add('roll');oshow(OP,true);offer=k;omark();await wait(2000);if(j===ojob&&g===gen)opay();};
const otap=t=>{const h=s=>t.closest(s);let b;if(h('[data-ox]'))oshow(OL,false);else if(h('[data-og]'))oshow(OI,false);else if(h('[data-oy]')){if(OP.classList.contains('y'))opay();}
 else if(b=h('[data-od]'))olast(b.dataset.od);else if(b=h('[data-oa]')){const k=b.dataset.oa;if(!OF[k].ok){const e=$('.ob i',b.closest('.oc'));if(!calm)e.animate([{transform:'none',color:'#4B5563'},{transform:'translateX(3px)',color:'#1F2A37'},{transform:'translateX(-2px)',color:'#1F2A37'},{transform:'translateX(1px)',color:'#1F2A37'},{transform:'none',color:'#4B5563'}],{duration:420,easing:'ease-in-out'});return;}if(offer===k){offer='';omark();}else oapply(k);}};
const offersOff=()=>{ojob++;offer='';[OL,OI,OP].forEach(e=>oshow(e,false));OP.classList.remove('roll');ph.classList.remove('nowp');omark();};

// ---- the passport: two pages fill in the whole part
const xa=$('.x-all');let xs=null;
const HLP={photo:[[-62,-23,84,25],[54,-23,46,25],[-62,1,84,25]],addr:[[-170,-23.5,202,16],[-170,-7,66,16],[-141,9,48,16],[-93,9,99,16]]};
const passport=()=>{if(xs)return xs;
 const im=n=>`img/pass-${n}.jpg`,ghost=a=>`<svg class="${a?'g2':'g1'}" viewBox="0 0 340 240" preserveAspectRatio="none" fill="none" stroke="#fff" stroke-width="1.6" stroke-linecap="round">${a?'<path d="M18 104H196M18 120H84M18 136H190" stroke-dasharray="7 6"/><path d="M18 208H322" stroke-dasharray="3 5"/>':'<rect x="18" y="34" width="88" height="112" rx="8" stroke-dasharray="5 6"/><circle cx="62" cy="78" r="17" stroke-dasharray="5 6"/><path d="M34 134c3-17 14-24 28-24s25 7 28 24" stroke-dasharray="5 6"/><path d="M18 200H322M18 220H322" stroke-dasharray="7 6"/>'}</svg>`;
 const tk=sv('<path d="M4 8.400l2.800 2.800L12 5.600"/>',16,16,'#4B5563',1.8),upi=sv('<path d="M9 11.700V3.200M5.400 6.300L9 3l3.600 3.300M3.200 11.700v1.800A1.800 1.800 0 0 0 5 15.300h8a1.800 1.800 0 0 0 1.800-1.800v-1.800"/>',18,18,'#1F2A37',1.5);
 const pics=[['r1','room'],['photo','Photo page'],['r2','room'],['addr','Address page'],['r3','room'],['r4','room']],doc=(n,s,k)=>`<button type="button" data-xf="${k}"><svg width="32" height="40" viewBox="0 0 32 40" fill="none"><path d="M4 1h16l11 11v24a3 3 0 0 1-3 3H4a3 3 0 0 1-3-3V4a3 3 0 0 1 3-3z" fill="#fff" stroke="#CDD2DA" stroke-width="1.5"/><path d="M20 1v8a3 3 0 0 0 3 3h8" stroke="#CDD2DA" stroke-width="1.5"/><text x="16" y="30" text-anchor="middle" font-size="9" font-weight="600" fill="#E63B63">PDF</text></svg><span><b>${n}</b><i>${s}</i></span></button>`;
 xa.innerHTML=`<div class="x-d" data-xx></div><div class="x-s" role="dialog" aria-label="Scan passport"><i class="gb"></i><h2 class="tx2">Two pages fill it all in</h2><p class="tx2">First, your photo page</p><button type="button" class="cx" data-xx aria-label="Close">${XI}</button>
<div class="x-st x-v"><div class="x-bk"><img src="${im('addr')}" alt=""><div class="mk m2"></div><div class="cv lfp"><img src="${im('page')}" alt=""><img src="${im('up')}" alt=""><div class="mk m1"></div></div><div class="cv cc"><img src="${im('cover')}" alt=""><img src="${im('up')}" alt=""></div></div>
<div class="x-w"><div class="x-c"><div class="x-sw"><img class="s2" src="${im('scene2')}" alt=""><img class="s1" src="${im('scene')}" alt=""><div class="tn"><div class="fr"><img src="${im('page')}" alt=""></div><div class="bc"><img src="${im('up')}" alt=""></div></div><div class="hls"></div></div></div><div class="x-g">${ghost()}${ghost(1)}</div><div class="x-f"></div></div></div>
<div class="x-pk x-v no2"><div class="seg"><button type="button" data-xs="0">Photos</button><button type="button" data-xs="1">Files</button></div><div class="grd x-v">${pics.map(([k,l])=>`<button type="button" data-xp="${k}" aria-label="${l}" class="g-${k}"><u>${tk}</u></button>`).join('')}</div><div class="fls x-v no2">${doc('Passport.pdf','2 pages · 1.2 MB','both')}${doc('Offer letter.pdf','1 page · 240 KB','no')}${doc('Flight ticket.pdf','2 pages · 310 KB','no')}</div></div>
<div class="x-b x-v" data-l="start"><button type="button" class="xb pk1" data-xc>Open camera</button><button type="button" class="xb" data-xu>${upi}Upload a photo or PDF</button></div>
<div class="x-b x-v no2" data-l="cam"><div class="xb pl1"><span class="tx2">Find the page with your photo</span></div><button type="button" class="xb bare" data-xk><span class="tx2">Type them in instead</span></button></div>
<div class="x-b x-v no2" data-l="pick"><button type="button" class="xb pk1" data-xg disabled><span class="tx2">Pick your photos</span></button><button type="button" class="xb bare" data-xc>Use the camera instead</button></div></div>`;
 const q=s=>$(s,xa),C=xa.classList,sc=q('.x-c'),hls=q('.hls'),fl2=q('.x-f'),ps=q('.pl1 span'),h2=q('h2'),sub=q('.x-s>p'),skip=q('[data-xk]'),k0=()=>.93*Math.min(1,(ph.clientWidth-32)/358);
 let run2=0,got=new Set(),sel=[],mode2='start';
 const quiet=f=>{C.add('qt');f();xa.offsetWidth;C.remove('qt');},ck=async(r,ms)=>{await wait(ms);if(r!==run2)throw 0;},safe=f=>{const r=++run2;return f(r).catch(e=>{if(e!==0)throw e;});};
 const pose=(x,y,r,s,ms=0)=>{sc.style.transition=ms?`transform ${ms}ms cubic-bezier(.45,.05,.2,1)`:'none';sc.style.transform=`translate(${x}px,${y}px) rotate(${r}deg) scale(${s})`;};
 const swap2=(e,t)=>{if(C.contains('qt')){e.dataset.t=t;e.textContent=t;e.classList.remove('hush');}else retext(e,t);},say2=t=>swap2(ps,t),words=(a,b)=>{swap2(h2,a);swap2(sub,b);},sk=$('span',skip);
 const layer=l=>{mode2=l;$$('[data-l]',xa).forEach(e=>e.classList.toggle('no2',e.dataset.l!==(l==='read'?'cam':l)));q('.x-st').classList.toggle('no2',l==='pick');q('.x-pk').classList.toggle('no2',l!=='pick');C.toggle('live',l==='cam'||l==='read');skip.style.visibility=l==='read'?'hidden':'';};
 const marks=p=>{hls.innerHTML=p?HLP[p].map(([x,y,w,h],n)=>`<u class="hlp" style="left:${x}px;top:${y}px;width:${w}px;height:${h}px;transition-delay:${n*90}ms"></u>`).join(''):'';if(p){hls.offsetWidth;$$('.hlp',hls).forEach(e=>e.classList.add('in'));}};
 const flash=()=>{fl2.classList.remove('in');fl2.offsetWidth;fl2.classList.add('in');C.add('still');};
 const seg=n=>{q('.seg').classList.toggle('fi2',!!n);q('.grd').classList.toggle('no2',!!n);q('.fls').classList.toggle('no2',!n);q('[data-xg]').style.visibility=n?'hidden':'';if(mode2==='pick')swap2(sub,n?'One PDF with both pages works too':'Your photo page and your address page');};
 const picks=()=>{$$('[data-xp]',xa).forEach(e=>e.classList.toggle('on2',sel.includes(e.dataset.xp)));const b=q('[data-xg]');b.disabled=!sel.length;swap2(b.firstChild,sel.length?`Use ${sel.length} photo${sel.length>1?'s':''}`:'Pick your photos');};
 const show2=on=>C.toggle('y',on);
 const clear=()=>{got=new Set();sel=[];C.remove('still','lock','opn','near','p2','turn','l2','blank');marks();layer('start');seg(0);picks();words('Two pages fill it all in','First, your photo page');swap2(ps,'Find the page with your photo');swap2(sk,'Type them in instead');pose(26,-34,-8,k0()*.72);};
 // everything that was read goes into the form, top to bottom, with a soft green passing over it
 const wash=e=>{if(calm)return;const w=document.createElement('i');w.className='wsh';e.append(w);w.animate([{opacity:0},{opacity:.8,offset:.18},{opacity:0}],{duration:1500,easing:'ease-out'}).finished.then(()=>w.remove());};
 const land=async r=>{show2(false);const a=got.has('photo'),b=got.has('addr'),g=gen;busy=true;await ck(r,430).catch(e=>{busy=false;throw e;});
  for(const k of [...(a?['dob','gen']:[]),...(b?['res']:[]),...(a?['nat']:[]),...(b?['adr','zip','cit','sta']:[])]){if(k==='gen'){$$('.gn s').forEach((x,i)=>x.classList.toggle('y',!i));thumb();wash($('.gn'));}else{V[k]=FD[k].x||'India';seen.add(k);err(k);show(k);wash(el[k]);}await wait(115);if(g!==gen)return;}
  busy=false;lines();if(a||b){$('.sc').classList.add('dn2');}const all=full(1),n=nextIn(1);retext($('.or span'),all?'Check these look right':V.dob&&V.nat?'Now just your address':'Now just the first three');tally();face();
  if(!all){ring(n);reach(n,0);return;}ring();if(steps)return;busy=true;await wait(950);if(g!==gen)return;busy=false;finish(1);};
 const shot=async(r,p,ms)=>{C.add('lock');flash();say2('Got it');await ck(r,240);marks(p);got.add(p);await ck(r,ms);};
 const cam=()=>safe(async r=>{const s=k0();got=new Set();layer('cam');marks();C.remove('p2','turn','still','lock','near');pose(26,-34,-8,s*.72);words('Your photo page','1 of 2 · Fit the whole page in');say2('Find the page with your photo');swap2(sk,'Type them in instead');
  await ck(r,1300);C.add('near');say2('Move a little closer');await ck(r,300);pose(0,0,0,s,1250);await ck(r,1250);say2('Hold still');await ck(r,650);await shot(r,'photo',1000);
  marks();C.remove('lock','near','still');words('Now your address page','2 of 2 · Often the last page');say2('Turn to your address page');swap2(sk,'My passport has no address');C.add('p2');pose(6,14,-1.5,s*.88,700);await ck(r,420);C.add('turn');await ck(r,1500);
  C.add('near');pose(0,0,0,s,1000);await ck(r,900);say2('Hold still');await ck(r,650);await shot(r,'addr',1050);await land(r);});
 const read=pages=>safe(async r=>{layer('read');marks();C.add('still','lock');C.remove('p2','turn');pose(0,0,0,k0());got=new Set();
  if(!pages.length){words('Reading your passport','This takes a moment');say2('Reading it');C.add('blank');await ck(r,900);C.remove('blank');seg(0);layer('pick');sel=[];picks();words('That’s not a passport page','Try your photo page and your address page');return;}
  words('Reading your passport',pages.length>1?'Page 1 of 2':'This takes a moment');say2('Reading it');if(pages[0]==='addr')quiet(()=>C.add('p2','turn'));await ck(r,520);
  for(let n=0;n<pages.length;n++){if(n){marks();C.add('p2');C.add('turn');swap2(sub,'Page 2 of 2');await ck(r,1150);}marks(pages[n]);got.add(pages[n]);await ck(r,950);}
  say2('Got it');await ck(r,420);await land(r);});
 // the small passport opens to the photo page, turns to the address page, and starts again
 const start=()=>safe(async r=>{quiet(clear);show2(true);await ck(r,480);C.add('opn');for(;;){await ck(r,2600);if(mode2!=='start'||calm)return;C.add('l2');swap2(sub,'Then, your address page');await ck(r,2900);if(mode2!=='start')return;C.remove('l2');swap2(sub,'First, your photo page');}});
 const pick=()=>safe(async()=>{layer('pick');words('Pick both pages','Your photo page and your address page');seg(0);picks();}),off=()=>safe(async()=>show2(false));
 xs={start,off,quiet:()=>{run2++;quiet(()=>show2(false));},tap(t){const h=s=>t.closest(s);let b;if(h('[data-xx]'))off();else if(h('[data-xc]'))cam();else if(h('[data-xu]'))pick();else if(h('[data-xk]'))got.has('photo')?safe(land):off();
  else if(b=h('[data-xs]'))seg(+b.dataset.xs);else if(b=h('[data-xp]')){const k=b.dataset.xp;sel=sel.includes(k)?sel.filter(x=>x!==k):[...sel,k];picks();}
  else if(b=h('[data-xf]'))read(b.dataset.xf==='both'?['photo','addr']:[]);else if((b=h('[data-xg]'))&&!b.disabled)read(['photo','addr'].filter(k=>sel.includes(k)));}};
 quiet(clear);return xs;};
const scan=()=>{if(busy)return;shut();ring();passport().start();};
const passOff=()=>{if(xs)xs.quiet();$('.sc').classList.remove('dn2');const o=$('.or span');o.dataset.t='or type them in';o.textContent='or type them in';};

// ---- the sheets of the room page: move-in dates with a calendar, how long, and the list of rooms
let cm=null;
const row3=(on,at,a,b,c)=>`<button type="button" class="r3 ${on?'y':''}" ${at}><span>${a}${b?`<u>${b}</u>`:''}</span>${c}</button>`,rent=n=>`<em><b>${money(n)}</b>/week</em>`;
const sheetIn=()=>{const r=ROOMS[pickd],t0=moved(pickd);return `<div class="hh big"><b>When do you move in?</b>${CX}</div><div class="rws">${r.starts.map((t,i)=>row3(t===t0,`data-pick="in" data-n="${i}"`,day(t),'Move out '+day(out(t,LEN[len[pickd]])),rent(price(pickd,len[pickd],i)))).join('')}${row3(0,'data-cal','Another date','',CAL.replace('#6B7280','#1F2A37'))}</div>`;};
const sheetSt=()=>`<div class="hh big"><b>How long will you stay?</b>${CX}</div><div class="rws">${LEN.map((w,i)=>row3(i===len[pickd],`data-pick="st" data-n="${i}"`,w+' weeks','Move out '+day(out(moved(pickd),w)),rent(price(pickd,i)))).join('')}</div>`;
const grid=()=>{const [y,m]=cm,first=(new Date(Date.UTC(y,m,1)).getUTCDay()+6)%7,n=new Date(Date.UTC(y,m+1,0)).getUTCDate(),r=ROOMS[pickd],on=moved(pickd);return `<div class="cg2">${'<i></i>'.repeat(first)}${Array.from({length:n},(_,i)=>{const t=Date.UTC(y,m,i+1);return `<button type="button" data-day="${t}" class="${t===on?'y':''}" aria-label="${day(t)}" ${t<r.starts[0]?'disabled':''}><s>${i+1}</s></button>`;}).join('')}</div>`;};
// the sheet grows or shrinks to what is in it, in one move
const resize=f=>{const a=sx.offsetHeight;sx.style.height='';f();const b=sx.offsetHeight;if(calm||a===b)return;sx.animate([{height:a+'px'},{height:b+'px'}],{duration:420,easing:'cubic-bezier(.32,.72,0,1)'});};
const calendar=()=>{const d=new Date(moved(pickd));cm=[d.getUTCFullYear(),d.getUTCMonth()];resize(()=>{sb.innerHTML=`<div class="hh big"><b>Pick your move-in date</b>${CX}</div><div class="cal"><div class="cmh"><b>${M2[cm[1]]} ${cm[0]}</b><button type="button" data-mo2="-1" aria-label="Earlier month">${sv('<path d="M10 3L5 8l5 5"/>',16,16,'#1F2A37',1.8)}</button><button type="button" data-mo2="1" aria-label="Later month">${sv('<path d="M6 3l5 5-5 5"/>',16,16,'#1F2A37',1.8)}</button></div><div class="cwd">${[...'MTWTFSS'].map(x=>`<i>${x}</i>`).join('')}</div><div class="cgw">${grid()}</div></div>`;});if(!calm)$('.cal',sb).animate([{opacity:0,transform:'translateY(12px)'},{opacity:1,transform:'none'}],{duration:300,easing:'cubic-bezier(.2,.7,.2,1)'});};
const month=d=>{cm=[cm[0]+Math.floor((cm[1]+d)/12),(cm[1]+d+12)%12];const w=$('.cgw',sb),o=w.firstElementChild;resize(()=>{$('.cmh b',sb).textContent=`${M2[cm[1]]} ${cm[0]}`;o.style.position='absolute';w.insertAdjacentHTML('beforeend',grid());});const n=w.lastElementChild;if(calm){o.remove();return;}o.animate([{opacity:1,transform:'none'},{opacity:0,transform:`translateX(${-d*48}px)`}],{duration:240,easing:'ease-out',fill:'forwards'}).finished.then(()=>o.remove());n.animate([{opacity:0,transform:`translateX(${d*48}px)`},{opacity:1,transform:'none'}],{duration:380,easing:'cubic-bezier(.32,.72,0,1)'});};
const ask=k=>{if(k==='ty'){const on=!ph.classList.contains('lst');if(on){listed=true;$$('.r-l .r3').forEach((b,i)=>b.classList.toggle('y',i===pickd));$('.r-t').classList.add('seen');}ph.classList.toggle('lst',on);return;}
 plain();sb.innerHTML=k==='in'?sheetIn():sheetSt();over='son';ph.classList.add('son');};
$('.r-o').insertAdjacentHTML('afterbegin',`<div class="l-d" data-ask="ty"></div><div class="r-l"><b>${ROOMS.length} room types at ${PROPERTY}</b>${ROOMS.map((r,i)=>row3(0,`data-pick="ty" data-n="${i}"`,r.name,`${r.kind} · ${r.size} sqm`,`<em>From <b>${money(r.from)}</b></em>`)).join('')}</div>`);
const unlist=()=>ph.classList.remove('lst');
const picked=(k,n,b)=>{if(k==='ty'){unlist();if(n!==pickd)choose(n);return;}$$('.r3,[data-day]',sb).forEach(x=>x.classList.toggle('y',x===b));later1(140,()=>{shut();if(k==='in'){when[pickd]=null;later[pickd]=n;}if(k==='st')len[pickd]=n;if(k==='day'){when[pickd]=n;later[pickd]=n<ROOMS[pickd].starts[1]?0:1;}written();face();});};
// what the property's policy says
const policy=()=>{plain();sb.innerHTML=`<div class="hh pol"><b>Cancellation policy</b>${CX}</div><div class="ptx"><b>No Visa, No Pay</b><p>If you cannot get a visa to study at a UK University (either on campus or online remote study) and you can provide written evidence that your visa and university application has been refused, they will release you from your tenancy agreement and make a full refund.</p><b>No Place, No Pay</b><p>If your offer of a place at your preferred University is withdrawn because you didn’t achieve the required grades, you may be eligible to be released from your tenancy.</p></div>`;over='son';ph.classList.add('son');};

// ---- lists with a search field, and the country codes
const found=(q,a)=>{q=q.trim().toLowerCase();return q?a.filter(x=>x.toLowerCase().includes(q)):a;};
const rows=(id,q='')=>{const f=FD[id],c=f.o===CT,l=found(q,f.o),mine2=!c&&q.trim()&&!f.o.some(x=>x.toLowerCase()===q.trim().toLowerCase());return `${mine2?`<button type="button" data-o="${q.trim().replace(/["<>&]/g,'')}" class="own">${sv('<circle cx="9" cy="9" r="7.500"/><path d="M9 5.800v6.400M5.800 9h6.400"/>',18,18,'#ED3A56',1.5)}<span>Can’t find it? Use “${q.trim().replace(/[<>&]/g,'')}”</span></button>`:''}${l.map(o=>`<button type="button" data-o="${o}">${c?`<i>${FLAG[o]}</i>`:''}<span>${o}</span>${V[id]===o?PT:''}</button>`).join('')||(mine2?'':'<p class="nil">No match</p>')}`;};
const codes=(id,q='')=>CT.filter(o=>{const s=q.trim().toLowerCase();return !s||o.toLowerCase().includes(s)||DIAL[o].includes(s);}).map(o=>`<button type="button" data-cc="${o}"><i>${FLAG[o]}</i><span>${o}</span><em>${DIAL[o]}</em>${(CC[id]||'India')===o?PT:''}</button>`).join('')||'<p class="nil">No match</p>';
let CC={},ccf=null;
const FIND=t=>`<label class="fnd">${SR}<input type="text" enterkeyhint="search" autocomplete="off" autocorrect="off" spellcheck="false" placeholder="${t}" aria-label="${t}"></label>`;
const code=id=>{const was=over;if(act){const a=act;act=null;show(a);}ccf=id;ring(id);seen.add(id);const go2=()=>{sb.innerHTML=`<div class="hh"><b>Country code</b><button type="button" data-no>Close</button></div>${FIND('Search country or code')}<div class="ol lg">${codes(id)}</div>`;sx.classList.add('tall');over='son';ph.classList.remove('kon');ph.classList.add('son');reach(id,sheetH());};go2();};
const setCode=(id,o)=>{CC[id]=o;$('.c1',el[id]).innerHTML=`${FLAG[o]} ${DIAL[o]}${DN('#6B7280')}`;el[id].style.setProperty('--cl',116+Math.max(0,DIAL[o].length-3)*10+'px');};
const coded=o=>{const id=ccf;if(!id)return;setCode(id,o);$$('.ol em+svg',sb).forEach(e=>e.remove());$(`[data-cc="${o}"]`,sb).insertAdjacentHTML('beforeend',PT);later1(140,()=>{shut();ccf=null;if(!good(id))later1(260,()=>{if(!act&&!over)open(id);});else{ring();relax();}});};
const dialed=()=>{CC={};Object.keys(FD).filter(id=>FD[id].m).forEach(id=>{$('.c1',el[id]).innerHTML=`🇮🇳 +91${DN('#6B7280')}`;el[id].style.removeProperty('--cl');});};
sx.addEventListener('input',e=>{const q=e.target.value,l=$('.ol',sb);if(act)l.innerHTML=rows(act,q);else if(ccf)l.innerHTML=codes(ccf,q);l.scrollTop=0;});
sx.addEventListener('focusin',e=>{if(e.target.matches('input'))sx.classList.add('tall');});sx.addEventListener('focusout',e=>{if(e.target.matches('input'))scrollTo(0,0);});

// ---- Submit says it was sent, then closes in to where Next belongs while the form grows into the room page
const sent=async g=>{const b=$('.q-go');b.classList.add('ld');await wait(600);if(g!==gen)return false;b.classList.replace('ld','ok2');await wait(550);if(g!==gen)return false;if(calm)return true;
 const m=document.createElement('div'),W=ph.clientWidth;m.className='go mvb';m.innerHTML='<span class="y"></span><span>Next</span>';m.firstChild.innerHTML=$('.q-go .s2').innerHTML;m.style.cssText=`left:16px;width:${W-32}px;bottom:24px`;ph.append(m);ph.classList.add('mvg');m.offsetWidth;m.style.cssText=`left:${W-168}px;width:152px;bottom:15px`;m.firstChild.classList.remove('y');m.lastChild.classList.add('y');return true;};
const sentOff=()=>{$$('.mvb').forEach(e=>e.remove());ph.classList.remove('mvg');$('.q-go').classList.remove('ld','ok2');};
// everything above goes back to its start
const fold2=()=>{passOff();offersOff();coinOff();dialed();unlist();sentOff();plain();when=ROOMS.map(()=>null);ccf=null;};
