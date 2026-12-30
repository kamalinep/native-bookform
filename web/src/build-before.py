import re,json
P='/private/tmp/claude-502/s/707797389074/scratchpad/';S=P+'share/site/';W=P+'share/src/'
t=open(P+'esheet/t.js').read()
def ed(a,b,n=1):
    global t
    assert t.count(a)==n,(t.count(a),a[:90])
    t=t.replace(a,b)
# ---- fields: the enquiry form has its own, section 5
ed("fn:{s:0,","lfn:{s:5,t:'text',l:'First name',x:'Priya'},lln:{s:5,t:'text',l:'Last name',x:'Sharma'},lce:{s:5,t:'mail',l:'Email',x:'priya.sharma@gmail.com'},lcm:{s:5,t:'num',l:'Mobile number',x:'9876543210',n:10,m:1},lq:{s:5,t:'text',l:'Got questions?',x:'Can I see the room first?',opt:1},\nfn:{s:0,")
ed("Only Vega sees this, to help if you need it","Only ${PROPERTY} sees this, to help if you need it")
ed("""<img src="${IM.deluxe1}" alt=""><h3>Deluxe Ensuite</h3><p>Vega, London · £395/week<br>18 sqm · Private bath</p>""","""<img src="img/room-deluxe1.jpg" alt=""><h3 data-b="room"></h3><p>${PROPERTY}<br><span data-b="facts"></span></p>""")
ed("<span>15 Oct 2025</span><s></s><i>51 weeks</i><s></s><span>6 Oct 2026</span>",'<span data-b="in"></span><s></s><i data-b="weeks"></i><s></s><span data-b="out"></span>')
ed('<span class="cg">Change${GO}</span>','<button type="button" class="cg" data-room>Change${GO}</button>')
ed('<img src="${SHIELD}" alt="">','<img src="img/shield.png" alt="">')
ed("[['Rent','£395/week'],['Stay','51 weeks'],['Total rent','£20,145']].map(([a,b])=>`<p>${a}<b>${b}</b></p>`)","[['Rent','rent'],['Stay','weeks'],['Total rent','total']].map(([a,b])=>`<p>${a}<b data-b=\"${b}\"></b></p>`)")
# ---- the screen
i=t.index("document.body.innerHTML=`");j=t.index("const cl=(x,a,b)")
page=r"""const steps=mode==='steps';
const card=(r,n)=>`<div class="rm" data-n="${n}"><div class="rin"><button type="button" class="cl" aria-label="Choose ${r.name}"><img src="img/room-${r.shots[0][0]}.jpg" alt=""><div><b>${r.name}</b><i>${r.size} sqm · 39–51 weeks</i></div><div><i>From</i><b>£${r.from}<span>/week</span></b></div></button>
<div class="rop"><div class="pt">${r.shots.map(([f,z,o])=>`<img src="img/room-${f}.jpg" alt="${r.name}" draggable="false"${z?` class="zo" data-z="${z},${o}"`:''}>`).join('')}<p>${r.shots.map(()=>'<s></s>').join('')}</p></div><div class="ab"><div class="hd"><b>${r.name}</b><span><b></b>/week</span></div><div class="rq">${r.size} sqm · ${r.kind} · Private bath</div><div class="rli"><svg width="10" height="148" viewBox="0 0 10 148" fill="none"><circle cx="5" cy="26" r="3.250"/><path d="M5 30v92"/><circle cx="5" cy="126" r="3.250"/></svg><div>Move in<button type="button" class="pil" data-ask="in"><span class="r-in"></span>${DN('#4B5563')}</button></div><div>Stay<button type="button" class="pil" data-ask="st"><span class="r-st"></span>${DN('#4B5563')}</button></div><div>Move out<em class="r-out"></em></div></div></div></div></div></div>`;
root.innerHTML=`<div class="eng"><div class="ph ${mode}" data-at="prop"><div class="pg">
<div class="tp"><i class="cty"></i><button type="button" class="re" data-prop aria-label="Back to the property">${BK}</button><div class="y"><b>${PROPERTY}</b><span data-b="stay"></span></div><div class="z"><b>Check your details</b></div><button type="button" class="edi" data-room>Edit</button></div>
<div class="gl"><i class="bl"></i><i class="vl2"></i><i class="rim"></i></div><nav class="pk" aria-label="Parts of the form">${pill('Personal').replace('class="p w"','class="p g" data-me')}${SX.slice(1).map(s=>pill(s.n)).join('')}</nav>
<div class="vp"><div class="ct">${SX.map((s,k)=>`<section class="se" data-k="${k}"><i class="bn"></i><h3 class="t"><b>${s.h}</b><span class="lf"><i></i> left</span></h3><div class="in"><div class="fs">${s.b}<i class="rg"></i></div></div></section>`).join('')}${CHK}</div></div><div class="fade"></div>
<div class="room"><div class="nv"><button type="button" data-prop aria-label="Back to the property">${BK}</button><b>Choose your room</b><i>${PROPERTY}, London</i></div><div class="r-s">${ROOMS.map(card).join('')}</div><button type="button" class="r-t" data-ask="ty"><svg><rect x="1" y="1" rx="19" pathLength="1"/></svg><span>${ROOMS.length} room types</span>${sv('<path d="M4 10l4-4 4 4"/>',16,16,'#1F2A37',1.6)}</button></div>
<div class="ft"><div class="os">${TAG}Applicable offers · £500${sv('<path d="M1 1l4 4-4 4"/>',6,10,'#166534',1.6)}</div><div class="br"><div class="ln"><i></i></div><div class="pr"><span class="m"><b data-b="total"></b> <span data-b="for"></span></span><em>Save up to £400</em><span class="k"><b>£1,036.27</b><s data-pb>Price breakdown</s></span></div></div></div>
<button type="button" class="go fl"><i class="wh2"></i><span data-i="ar">${AR}</span><span data-i="next">Next</span><span data-i="save">Save</span><span data-i="end">Confirm and pay</span></button>${STATUS}
<div class="prop y"><div class="im0"><img class="im1" src="img/property.jpg" alt="${PROPERTY}, London. From £395 per week"></div><div class="im2"><img src="img/property-bar.jpg" alt=""><button type="button" data-view aria-label="View Rooms"></button><button type="button" data-enq aria-label="Enquire Now"></button></div></div>
<div class="enq"><div class="q-d"></div><div class="q-s" role="dialog" aria-label="Enquiry form"><div class="q-w"><h2>${PROPERTY}’s a great pick</h2><p>Fill in the details and an Amber expert will contact you.</p><div class="fs"><div class="tw">${box('lfn')}${box('lln')}</div>${box('lce')}${box('lcm')}${box('lq')}<i class="rg"></i></div><h5>Best way to reach you</h5><div class="q-b">${['WhatsApp','Email','Call'].map(n=>`<button type="button" aria-pressed="false"><svg width="18" height="18" viewBox="0 0 18 18" fill="none" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="9" r="8.2"/><path pathLength="1" d="M5.400 9.300l2.500 2.400L12.700 6.700"/></svg>${n}</button>`).join('')}</div></div><div class="q-f"><div class="q-t"><img src="img/trustpilot-logo.svg" alt="Trustpilot">4.7 · 11,478 reviews</div><button type="button" class="q-go" data-sub>Submit</button></div></div></div>
<div class="edm"></div><div class="es" role="dialog" aria-label="Change"><div class="eh"><i class="gb"></i><b></b></div><div class="ev"><div class="ei"></div></div><div class="eb"><button type="button" class="go" data-save><span class="y">Save</span></button></div></div>
${KB}<div class="sd"></div><div class="sx"><i class="gb"></i><div class="sb2"></div></div></div>
<div class="pay">${STATUS}<button type="button" class="pbk2" aria-label="Back">${BK}</button><button type="button" class="gwy"><b>Payment gateway</b></button></div></div></div><div class="after"></div>`;
$$('.zo').forEach(e=>{const [z,o]=e.dataset.z.split(',');e.style.scale=z;e.style.transformOrigin=o;});

"""
t=t[:i]+page+t[j:]
ed("sb=$('.sb')","sb=$('.sb2')")
ed("H=hand(ph,$('.fi'))","gls=$('.gl')")
ed("RG=SE.map(e=>$('.rg',e))","RG=[...SE,$('.enq')].map(e=>$('.rg',e))")
# ---- Step by step: only the part they are on is on the page
ed("const geo=(c,h)=>{","const geo=(c,h)=>{if(steps)return {row:[-44,16,76,136,196],A:[16,0,0],B:[16,0,0],Y:[0,0,0,0,0],bot:h[cur]||0,L:0};")
ed("o=(k?sm(c[k],.28,.62):sm(e,.35,.85))*lf","o=(k&&!steps?sm(c[k],.28,.62):sm(e,.35,.85))*lf")
ed(" Y3(pk,-(PILL+2)*sm(e,0,.5));","")
ed("const track=k=>{","const track=k=>{if(k>4)return;")
ed("const reach=(id,h)=>{","const reach=(id,h)=>{if(FD[id].s===5)return reachLead(id,h);")
ed("const onward=async id=>{const k=FD[id].s;if(V[id]&&!good(id))err(id,why(id));","const onward=async id=>{const k=FD[id].s;if(V[id]&&!good(id))err(id,why(id));if(k===5){const l=list(5),n=l.slice(l.indexOf(id)+1).find(x=>!good(x)&&!seen.has(x));if(n)return open(n,true);shut();ring();calmLead();return;}")
ed("const n=nextIn(k,id),l=list(k);tally();","const n=nextIn(k,id),l=list(k);if(steps){if(n&&n!==id)return open(n,true);const g=gen;if(id==='zip')await wait(420);if(g!==gen)return;shut();ring();lines();face();relax();return;}tally();")
ed("const relax=()=>{if(eq>=0)","const relax=()=>{if(scr==='lead')return calmLead();if(eq>=0)")
ed("const go=async n=>{if(busy)return;vt++;","const go=async n=>{if(busy)return;vt++;if(steps){if(n===cur){shut();ring();slide(0);return;}return turn(n);}")
ed("const press=()=>{if(end()){ph.classList.add('paid');return;}","const press=()=>{if(scr==='room')return toForm();if(end()){ph.classList.add('paid');return;}if(steps)return saveStep();")
ed("await wait(950);if(g!==gen)return;finish(1);","await wait(steps?200:950);if(g!==gen)return;if(steps){busy=false;return;}finish(1);")
ed("if(g===gen&&who===0&&!busy&&!re&&eq<0)finish(4);","if(g===gen&&who===0&&!busy&&!re&&eq<0){if(steps)face();else finish(4);}")
ed("if(!m.hidden)grow(4,false);if(!good('nm')){const g=gen;return;}","if(!m.hidden)grow(4,false);if(!good('nm'))return;")
ed("[1,0,0,0,0].forEach((x,k)=>C[k].set(x));","(steps?[1,0,1,1,1]:[1,0,0,0,0]).forEach((x,k)=>C[k].set(x));")
ed("if(n==='end'){EL=lay();E.t=1;run();Sc.t=0;}else{run();if(back)","if(n==='end'){SE.forEach((_,i)=>{if(C[i].t===0){hold[i]=keep(i,1);C[i].t=1;}});EL=lay();E.t=1;run();Sc.t=0;}else{run();if(back)")
# the edit sheet grows above the keyboard
ed("const y=spot(id)[1]+4+28,r=es.getBoundingClientRect(),a=ph.getBoundingClientRect().bottom-r.top-ev.offsetTop,free=a-Math.max(h||0,EB);ei.style.paddingBottom=(h?Math.max(24,h-EB+24):24)+'px';","ei.style.paddingBottom=(h?Math.max(24,h-EB+24):24)+'px';fit();const y=spot(id)[1]+4+28,a=parseFloat(es.style.height)-ev.offsetTop,free=a-Math.max(h||0,EB);")
ed("if(eq>=0){ei.style.paddingBottom='24px';roll(","if(eq>=0){ei.style.paddingBottom='24px';fit();roll(")
# ---- the bar and its one button, on every page
ed("const face=()=>{ph.classList.toggle('end',end());","const face=()=>{ph.classList.toggle('end',end()&&scr!=='room');")
ed("const n=end()?'end':left(cur),rest=!end()&&mk[cur]","const inRoom=scr==='room',wide=steps||end()||inRoom,say=inRoom?'next':end()?'end':steps?'save':'ar';ph.classList.toggle('wide',wide);const n=end()?'end':left(cur),rest=!end()&&mk[cur]")
ed("$$('span',fl).forEach(s=>s.classList.toggle('y',(s.dataset.i==='end')===end()));fl.classList.toggle('uw',!end()&&!!up);const W=ph.clientWidth,g=end()?","$$('span',fl).forEach(s=>s.classList.toggle('y',s.dataset.i===say));fl.setAttribute('aria-label',say==='ar'?'Go to the next part':$(`[data-i=${say}]`,fl).textContent);fl.classList.toggle('uw',!wide&&!!up);const W=ph.clientWidth,g=wide?")
ed("scaleX(${end()?1:cl(","scaleX(${inRoom?.2:end()?1:cl(")
# ---- starting over, taps, keys
ed("home=0;H.stop();","home=0;ct.style.transition=ct.style.transform=ct.style.opacity='';")
ed("const reset=()=>{gen++;","const reset=()=>{gen++;scr='prop';")
ed("if(t.closest('.pbk2'))return ph.classList.remove('paid');if(t.closest('.re'))return reset();","if(t.closest('.pbk2'))return ph.classList.remove('paid');if(!t.closest('.kb')&&!t.closest('.sd')&&!t.closest('[data-no]')&&mine(t))return;if(busy&&eq<0&&scr==='form'&&t.closest('[data-g],.fd,[data-med],.gn s,.fl')){const g=gen,t0=performance.now(),later=()=>{if(g!==gen||performance.now()-t0>1600)return;if(busy)return requestAnimationFrame(later);if(!act)t.click();};if(!waiting){waiting=true;setTimeout(()=>waiting=false,300);later();}return;}")
ed("const go=async n=>{if(busy)return;vt++;if(steps)","let waiting=false;\nconst go=async n=>{if(busy)return;vt++;if(steps)")
ed("const f=t.closest('.fd');if(f)return open(f.dataset.f);","const f=t.closest('.fd');if(f)return open(f.dataset.f);if(scr!=='form'){if(over){shut();ring();relax();}return;}")
ed("document.addEventListener('keydown',e=>{if(!act||","document.addEventListener('keydown',e=>{if(LIVE!==root||!act||")
ed("if(raf||end())return;const y=vp.scrollTop,q=goal();","if(raf||end()||scr!=='form')return;const y=vp.scrollTop,q=goal();")
# the rest of the old page (its three demos) goes
i=t.index("// start somewhere in the form");t=t[:i]
more=open(W+'more.js').read()
tail="""
// for checking the page
root._t={at:()=>scr,put,open,press,enquire,submit,toRooms,toForm,choose,restart,save,undo,turn,PH,DN2,get s(){return {scr,cur,busy,act,over,eq,y:Math.round(raf?Sc.x:vp.scrollTop),raf:!!raf};},get V(){return V;},set:(id,v)=>{V[id]=v;seen.add(id);show(id);},el,full,need,C,book};
again();
let rz,w0=root.clientWidth;const sized=()=>{if(root.clientWidth===w0)return;w0=root.clientWidth;clearTimeout(rz);rz=setTimeout(()=>{thumb();SE.forEach((e,k)=>{if(C[k].t===0)Hh[k].set(e.offsetHeight);});EL=lay();if(!raf&&!busy){Sc.set(vp.scrollTop);rest();}PH.forEach(p=>p.reset());face();const a=$('.ask');if(a&&!act){rk=-1;ring(a.dataset.f);}if(eq>=0)fit(true);},140);};
new ResizeObserver(sized).observe(root);
return {restart};
}
"""
kit=open(P+'kit/kit.js').read();kit=kit[:kit.index('// one finger per phone')]
kit=kit.replace("const $=(s,r=document)=>r.querySelector(s),$$=(s,r=document)=>","const $=(s,r=root)=>r.querySelector(s),$$=(s,r=root)=>")
assert 'r=root' in kit
# the shared icons
e=open(P+'esheet/chk.js').read();pre=e[:e.index('const AR=')];d=json.JSONDecoder()
def got(k):return d.raw_decode(pre[pre.index(k)+len(k):])[0]
ic='const IC='+json.dumps(got('const IC='),ensure_ascii=False)+';\nconst LOGO='+json.dumps(got('LOGO='),ensure_ascii=False)+';\n'
rest_=pre[pre.index('const IC='):]
names=re.findall(r"(?:const |,)([A-Z]\w*)=",re.sub(r'data:[a-z0-9/+-]+;base64,[A-Za-z0-9+/=]+','D',re.sub(r'"(?:[^"\\]|\\.)*"','""',rest_)));print('shared names',names)
def one(n):
    m=re.search(r"(?:const |,)"+n+r"=(sv\(.*?\)|`.*?`)(?=[,;])",rest_,re.S);return 'const '+n+'='+m.group(1)+';\n' if m else ''
ex=''.join(one(n) for n in ('SCN','SR','TICK','CONT','PN','TAG'));print(ex)
open(S+'js/icons.js','w').write('// Icons and the Amber Guarantee logo\n'+ic)
js="// One phone. root: an empty element. mode: 'steps' (Step by step) or 'long' (One long page).\n// Both versions share every field, rule, sheet and page; only how the parts of the form follow each other differs.\nlet LIVE=null;\nfunction bookform(root,mode){\n"+kit+ex+t+more+tail
open(S+'js/form.js','w').write(js)
open(S+'js/rooms.js','w').write(open(W+'rooms.js').read());open(S+'js/done.js','w').write(open(W+'done.js').read())
# ---- styles: each part of the page keeps to itself
def scope(css,pre):
    css=re.sub(r'/\*.*?\*/','',css,flags=re.S);out=[];i=0
    def sels(s):
        parts=[];dep=0;cur=''
        for ch in s:
            if ch=='(':dep+=1
            if ch==')':dep-=1
            if ch==',' and not dep:parts.append(cur);cur=''
            else:cur+=ch
        parts.append(cur);r=[]
        for p in parts:
            p=p.strip()
            if not p:continue
            if p==':root' or p=='body':r.append(pre)
            else:r.append(pre+' '+p)
        return ','.join(r)
    while i<len(css):
        j=css.find('{',i)
        if j<0:break
        s=css[i:j].strip();dep=1;k=j+1
        while dep:
            dep+={'{':1,'}':-1}.get(css[k],0);k+=1
        body=css[j+1:k-1]
        if s.startswith('@media'):out.append(s+'{'+scope(body,pre)+'}')
        elif s.startswith('@'):
            if not s.startswith('@font-face'):out.append(s+'{'+body+'}')
        else:out.append(sels(s)+'{'+body.strip()+'}')
        i=k
    return '\n'.join(out)
raw=open(P+'kit/kit.css').read()+open(P+'ten/t.css').read()+open(P+'nexttop/x.css').read()+open(P+'esheet/y.css').read()
raw=re.sub(r'body\{[^}]*\}','',raw,count=0)
raw=re.sub(r'@media\(max-width:\d+px\)\{(?:[^{}]*\{[^{}]*\})*[^{}]*\}','',raw)
s7=open(P+'seven/index.html').read();c7=''.join(re.findall(r'<style>(.*?)</style>',s7,re.S));c7=re.sub(r'@font-face\{.*?\}','',c7);c7=re.sub(r'body\{[^}]*\}','',c7);c7=re.sub(r'@media\(max-width:\d+px\)\{(?:[^{}]*\{[^{}]*\})*[^{}]*\}','',c7)
c7=re.sub(r'@property[^{]*\{[^}]*\}','',c7)
assert 'data:' not in raw and 'data:' not in c7
open(S+'css/form.css','w').write(scope(raw,'.eng')+'\n'+scope(open(W+'form.css').read(),'.eng'))
open(S+'css/done.css','w').write(scope(c7,'.after')+'\n'+scope(open(W+'done.css').read(),'.after'))
open(S+'index.html','w').write(open(W+'index.html').read())
import os
for f in ('css/form.css','css/done.css','js/form.js','index.html'):print(f,os.path.getsize(S+f))
