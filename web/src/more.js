// ---- before the form: the property page, the enquiry form that opens over it, and the room page
const prop=$('.prop'),lead=$('.enq'),qs=$('.q-s'),qw=$('.q-w'),room=$('.room'),rs=$('.r-s'),RM=$$('.rm'),LEN=[51,44,39];
const D=(y,m,d)=>Date.UTC(y,m-1,d),out=(t,w)=>t+(w*7-1)*864e5,money=n=>'£'+n.toLocaleString('en-GB');
let scr='prop',pickd=0,later=ROOMS.map(()=>0),len=ROOMS.map(()=>0),listed=false,when=ROOMS.map(()=>null);
const moved=n=>when[n]??ROOMS[n].starts[later[n]];
const price=(n,l=len[n],a=later[n])=>ROOMS[n].from+l*10+a*15;
const book=()=>{const r=ROOMS[pickd],w=LEN[len[pickd]],t=moved(pickd);return {room:r.name,property:PROPERTY,weeks:w,moveIn:day(t),moveOut:day(out(t,w)),rent:price(pickd),total:price(pickd)*w,size:r.size,img:r.shots[0][0],saved:offer==='cash'?500:400};};
// the chosen room and its dates, wherever they are written
const written=()=>{const b=book(),put=(k,t)=>$$(`[data-b="${k}"]`).forEach(e=>e.textContent=t);put('room',b.room);put('in',b.moveIn);put('out',b.moveOut);put('weeks',b.weeks+' weeks');put('stay',`${b.moveIn} – ${b.moveOut} · ${b.weeks} weeks`);put('facts',`${money(b.rent)}/week · ${b.size} sqm · Private bath`);put('rent',money(b.rent)+'/week');put('total',money(b.total));put('for',`for ${b.weeks} weeks`);$('.tc>img').src=`img/room-${b.img}.jpg`;
 RM.forEach((e,n)=>{const t=moved(n),w=LEN[len[n]];$('.r-in',e).textContent=day(t);$('.r-st',e).textContent=w+' weeks';$('.r-out',e).textContent=day(out(t,w));$('.hd span b',e).textContent=money(price(n));});};
const at=s=>{scr=s;unlist();if(s!=='room'&&!(s==='form'&&steps))coinOff();ph.dataset.at=s;prop.inert=s!=='prop';lead.inert=s!=='lead';room.inert=s!=='room';face();};
// one page leaves, then the next one is there. Words never lie over each other
const swap=async(from,to,then)=>{const g=gen;busy=true;from.classList.add('lv');await wait(calm?0:110);if(g!==gen)return;at(to);if(then)then();from.classList.remove('y');await wait(calm?0:300);if(g!==gen)return;from.classList.remove('lv');busy=false;};
// enquiry form
const lift=()=>{const top=ph.clientHeight-qs.offsetHeight;qs.style.setProperty('--up',-Math.min(KBH-$('.q-f').offsetHeight,Math.max(0,top-52))+'px');};
new ResizeObserver(()=>{if(scr==='lead'&&over==='kb')lift();}).observe(qs);
const reachLead=(id,h)=>{lift();const up=-parseFloat(qs.style.getPropertyValue('--up'))||0,y=spot(id)[1]+$('.fs',qw).offsetTop+28,free=ph.clientHeight-(h||0)-(ph.clientHeight-qs.offsetHeight-up);qw.style.paddingBottom=(h?Math.max(24,KBH-up-$('.q-f').offsetHeight+24):24)+'px';roll(qw,'y',y-free*.55);};
const calmLead=()=>{qw.style.paddingBottom='';roll(qw,'y',0);};
const enquire=()=>{if(busy)return;lead.classList.add('y');at('lead');};
const noLead=()=>{shut();ring();calmLead();lead.classList.remove('y');at('prop');};
const submit=async()=>{if(busy)return;const a=act;shut();ring();const m=need(5);if(m.length){m.forEach(id=>err(id,why(id)));const g=gen;ring(m[0]);await wait(300);if(g===gen&&scr==='lead'&&!act)open(m[0],true);return;}
 ['fn','ln','ce','cm'].forEach(id=>{V[id]=V['l'+id];show(id);});setCode('cm',CC.lcm||'India');lines();
 // the form grows into the room page: its words go, the sheet reaches the top, then the rooms are there
 const g=gen;busy=true;ph.dataset.coin='wait';if(!await sent(g))return;const h=qs.offsetHeight;qs.style.height=h+'px';qs.offsetWidth;lead.classList.add('gr');coin(calm?0:900);await wait(calm?0:120);if(g!==gen)return;qs.style.height=ph.clientHeight+'px';await wait(calm?0:250);if(g!==gen)return;room.classList.add('y');at('room');prop.classList.remove('y');lead.classList.add('fin');await wait(calm?0:300);if(g!==gen)return;lead.style.display='none';lead.classList.remove('y','gr','fin');qs.style.height='';lead.offsetWidth;lead.style.display='';qs.style.height='';calmLead();await wait(calm?0:120);if(g!==gen)return;sentOff();busy=false;};
// rooms
const toRooms=()=>{if(busy)return;room.classList.add('y');swap(prop,'room');coin(800);};
const choose=(n,far)=>{pickd=n;RM.forEach((r,i)=>{r.classList.toggle('on',i===n);$('.cl',r).setAttribute('aria-expanded',i===n);});written();face();if(far!==0){const y=n?n*88-88:0;roll(rs,'y',y);}};
const toForm=()=>{if(busy)return;written();EL=lay();if(!raf)rest();const g=gen;swap(room,'form').then(()=>{if(g!==gen||end()||act)return;const f=nextIn(cur);if(f)ring(f);});};
const toEdit=()=>{if(busy)return;shut();ring();busy=true;const g=gen;room.classList.add('en','y');at('room');wait(calm?0:300).then(()=>{if(g!==gen)return;room.classList.remove('en');busy=false;});};
const toProp=()=>{if(busy)return;shut();ring();prop.classList.add('y');at('prop');};
// the photos go round without an end, by finger or softly by themselves
const PH=RM.map((e,n)=>{const box=$('.pt',e),L=ROOMS[n].shots.length,I=$$('.pt>img',e),dots=$$('.pt p s',e);let i=0,x0=null,dx=0,w=1,moving=false;
 const set=(k,x,t)=>{I[k].style.transition=t?'transform .42s cubic-bezier(.32,.72,0,1)':'none';I[k].style.transform=`translate3d(${x}px,0,0)`;};
 const place=(x,t)=>{const a=(i+1)%L,b=(i+L-1)%L;I.forEach((_,k)=>{if(k!==i&&k!==a&&k!==b)I[k].style.visibility='hidden';});I[i].style.visibility='visible';set(i,x,t);if(L===2){I[a].style.visibility='visible';set(a,x>0?x-w:x+w,t);}else{I[a].style.visibility=I[b].style.visibility='visible';set(a,x+w,t);set(b,x-w,t);}};
 const mark=()=>dots.forEach((d,k)=>d.classList.toggle('y',k===i));
 const step=d=>{w=box.clientWidth;const from=i,to=(i+d+L)%L;moving=true;I[to].style.visibility='visible';if(!dx)set(to,d*w,false);I[to].offsetWidth;set(from,-d*w,true);set(to,0,true);i=to;mark();setTimeout(()=>{moving=false;dx=0;place(0,false);},440);};
 box.addEventListener('pointerdown',ev=>{if(moving||pickd!==n)return;w=box.clientWidth;x0=ev.clientX;dx=0;e._t=Date.now();});
 box.addEventListener('pointermove',ev=>{if(x0===null)return;dx=ev.clientX-x0;if(Math.abs(dx)>6)try{box.setPointerCapture(ev.pointerId);}catch{}place(dx,false);});
 const up=()=>{if(x0===null)return;x0=null;if(Math.abs(dx)>w*.18)step(dx<0?1:-1);else{place(0,true);dx=0;}};box.addEventListener('pointerup',up);box.addEventListener('pointercancel',up);
 // by itself it changes in place, slowly, so it never pulls the eye
 const soft=()=>{if(moving||x0!==null||Date.now()-(e._t||0)<8000)return;w=box.clientWidth;const from=i,to=(i+1)%L;moving=true;I[to].style.zIndex=2;I[to].style.visibility='visible';set(to,0,false);I[to].animate([{opacity:0},{opacity:1}],{duration:1400,easing:'ease-in-out'}).finished.then(()=>{I[to].style.zIndex='';i=to;mark();moving=false;place(0,false);});};
 w=box.clientWidth||358;place(0,false);mark();return {soft,step,reset(){i=0;mark();w=box.clientWidth||358;place(0,false);},get i(){return i;}};});
if(!calm)setInterval(()=>{if(scr==='room'&&!over&&!busy&&!document.hidden)PH[pickd].soft();},8000);
// paying, and what comes after
const DN2=afterPayment($('.after'),book,()=>{again();DN2.stop();});
const pay=()=>{DN2.play();const g=gen;setTimeout(()=>{if(g===gen)ph.classList.remove('paid');},700);};
const again=()=>{fold2();reset();listed=false;$('.r-t').classList.remove('seen');later=ROOMS.map(()=>0);len=ROOMS.map(()=>0);$$('.q-b button').forEach(b=>{b.classList.remove('y');b.setAttribute('aria-pressed','false');});room.classList.remove('y','lv','en');lead.classList.remove('y','gr','fin');qs.style.height='';qw.style.paddingBottom='';qw.scrollTop=0;rs.scrollTop=0;prop.classList.remove('lv');prop.classList.add('y');choose(0,0);PH.forEach(p=>p.reset());at('prop');};
const restart=()=>{DN2.stop();again();};
// what a tap does on these pages. Returns true when it was one of theirs
const mine=t=>{const has=s=>t.closest(s);
 if(has('.x-all')){passport().tap(t);return true;}if(has('.o-all')){otap(t);return true;}if(has('.os')){offers();return true;}if(has('.rp')){policy();return true;}
 const cc=has('.c1');if(cc&&!busy){code(cc.closest('.fd').dataset.f);return true;}const co=has('[data-cc]');if(co){coded(co.dataset.cc);return true;}
 if(has('[data-cal]')){calendar();return true;}const mv=has('[data-mo2]');if(mv){month(+mv.dataset.mo2);return true;}const dy=has('[data-day]');if(dy){if(!dy.disabled)picked('day',+dy.dataset.day,dy);return true;}
 if(has('[data-view]')){toRooms();return true;}if(has('[data-enq]')){enquire();return true;}if(has('.q-d')){if(over){shut();ring();calmLead();}else noLead();return true;}
 if(has('[data-sub]')){submit();return true;}const w=has('.q-b button');if(w){if(over){shut();ring();calmLead();}w.classList.toggle('y');w.setAttribute('aria-pressed',w.classList.contains('y'));return true;}
 const p=has('[data-pick]');if(p){picked(p.dataset.pick,+p.dataset.n,p);return true;}
 const a=has('[data-ask]');if(a){ask(a.dataset.ask);return true;}const c=has('.cl');if(c){if(!busy)choose(+c.parentNode.parentNode.dataset.n);return true;}
 if(has('[data-prop]')){toProp();return true;}if(has('[data-room]')){toEdit();return true;}
 if(has('.pay')&&!has('.pbk2')){pay();return true;}
 return false;};
// ---- Step by step: one part on the page at a time
const turn=async n=>{if(busy)return;busy=true;shut();ring();lines();const g=gen,was=cur,dir=n==='end'||(was!=='end'&&n>was)?1:-1;
 ct.style.transition='opacity .12s ease-out';ct.style.opacity=0;await wait(calm?0:130);if(g!==gen)return;
 C.forEach((s,k)=>s.set(k===n?0:1));cur=n;look=0;re=n!=='end'&&full(n);if(n!=='end'){SE[n].classList.remove('no');Hh[n].set(SE[n].offsetHeight);}else EL=lay();
 E.set(n==='end'?1:0);Sc.set(0);vp.scrollTop=0;rest();face();
 ct.style.transition='none';ct.style.transform=`translate3d(${dir*20}px,0,0)`;ct.offsetWidth;ct.style.transition='opacity .28s ease-out,transform .42s cubic-bezier(.32,.72,0,1)';ct.style.opacity=1;ct.style.transform='none';
 await wait(calm?0:430);if(g!==gen)return;ct.style.transition=ct.style.transform=ct.style.opacity='';busy=false;if(n!=='end'&&!full(n)&&!act){const f=nextIn(n);if(f)ring(f);}};
const saveStep=()=>{if(busy)return;const a=act;shut();if(a&&V[a]&&!good(a))err(a,why(a));ring();if(full(cur))return turn(left(cur)??'end');
 mark(cur);const f=need(cur)[0];if(f)visit(f);else slide(0);};
