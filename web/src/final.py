# The final look of 2026-12-30, on top of everything before it: Pikaicons, final pills on a plain top, progress in five steps, short helper texts,
# the passport button in its two states, the number in a box of its own, "Update" only after a change, a cross over every sheet, the price sheet, and the question before leaving.
import json as _json
def ndall(a,b):
    global js
    assert a in js,a[:90]
    js=js.replace(a,b)
_P=_json.load(open(W+'pika.json'))
# ---- icons
nd("const DN=(c='#1F2A37')=>sv('<path d=\"M4 6l4 4 4-4\"/>',16,16,c,1.6),CAL=","const PKD="+_json.dumps(_P)+",PI=(n,s=20,c='#1F2A37',k=1.5,x='')=>{const v=/^chev/.test(n)?16:24,o=(24-v)/2;return `<svg ${x} width=\"${s}\" height=\"${s}\" viewBox=\"${o} ${o} ${v} ${v}\" fill=\"none\" stroke=\"${c}\" stroke-width=\"${+(k*v/s).toFixed(2)}\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\"><path d=\"${PKD[n]}\"/></svg>`;};\nconst DN=(c='#1F2A37')=>PI('chevron-down',16,c),CAL=PI('calendar',20,'#6B7280'),CAL0=")
nd("BK=sv('<path d=\"M8 1.5L1.5 8.5 8 15.5\"/>',10,17,'currentColor',2.2)","BK=PI('back',24,'currentColor',1.8)")
def line(name,new):
    global js
    L=js.split('\n');h=[i for i,l in enumerate(L) if l.startswith('const '+name+'=')];assert len(h)==1,(name,h);L[h[0]]=new;js='\n'.join(L)
line('SR',"const SR=PI('search',20,'#6B7280');")
line('CONT',"const CONT=PI('contacts',20,'#6B7280');")
line('PN',"const PN=PI('edit',18,'#6B7280',1.5,'class=\"pn\"');")
line('TAG',"const TAG=PI('tag',18,'#0E9F6E');")
line('AR',"const AR=PI('arrow-down',22,'#1F2A37',1.8);")
nd("GO=sv('<path d=\"M1 1l4 4-4 4\"/>',6,10,'#1F2A37',1.6)","GO=PI('chevron-right',14,'#1F2A37',1.5)")
nd("${sv('<path d=\"M1 1l4 4-4 4\"/>',6,10,'#166534',1.6)}","${PI('chevron-right',16,'#0E9F6E')}")
nd("${sv('<path d=\"M4 10l4-4 4 4\"/>',16,16,'#1F2A37',1.6)}","${PI('chevron-up',16)}")
nd("${sv('<path d=\"M2 2l12 12M14 2L2 14\"/>',16,16,'#1F2A37',1.8)}","${PI('close',22)}")
nd("const XI=sv('<path d=\"M1.500 1.500l9 9M10.500 1.500l-9 9\"/>',12,12,'#1F2A37',1.7),CX=`<button type=\"button\" class=\"cx\" data-no aria-label=\"Close\">${XI}</button>`;","const XI=PI('close',20,'#111928');")
nd("${sv('<path d=\"M10 3L5 8l5 5\"/>',16,16,'#1F2A37',1.8)}","${PI('chevron-left',18)}")
nd("${sv('<path d=\"M6 3l5 5-5 5\"/>',16,16,'#1F2A37',1.8)}","${PI('chevron-right',18)}")
import re as _re
_n=len(js);js=_re.sub(r"upi=sv\('.*?',18,18,'#1F2A37',1\.5\)","upi=PI('upload',20)",js,count=1);assert len(js)!=_n
for k,i in (('fest','gift'),('loyal','refresh'),('early','clock')):
    _n=js;js=_re.sub(r"(\n "+k+r":\{p:)ln2\('.*?'\)(,v:)",lambda m:m.group(1)+"PI('%s',22,'#4B5563')"%i+m.group(2),js,count=1);assert js!=_n,k
# ---- greens: the success colour (the tag and the savings after payment keep theirs, they live in done.js)
ndall('#12A150','#0E9F6E')
# ---- words
nd('<button type="button" class="sc" data-all><span class="sa">${SCN}Scan passport to fill these in</span><span class="sf">Filled from your passport<b>Scan again</b></span></button>',
   '<button type="button" class="sc" data-all><span class="bk1"><svg viewBox="0 0 38 38" fill="none" stroke="#EE7E95" stroke-width="1.32" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1.5 9.5V6A4.5 4.5 0 0 1 6 1.5h3.5M28.5 1.5H32A4.5 4.5 0 0 1 36.5 6v3.5M36.5 28.5V32a4.5 4.5 0 0 1-4.5 4.5h-3.5M9.5 36.5H6A4.5 4.5 0 0 1 1.5 32v-3.5"/></svg><img src="img/pass-navy.png" alt=""><i class="sln"><b></b></i></span><span class="sa"><s>Scan passport to autofill</s></span><span class="sf">Filled from your passport<b>Scan again</b></span></button>')
ndall('or type them in','or enter manually')
nd("'Check these look right'","'Review your details'");nd("'Now just your address'","'Add your address'");nd("'Now just the first three'","'Add the remaining details'")
nd('<span><b data-who></b><u>Your emergency contact. Nothing to type.</u></span>','<span><b>Same as emergency contact</b><u data-who></u></span>')
nd("$('[data-who]').textContent=good('nm')?`${V.nm}${V.rl?', your '+V.rl.toLowerCase():''}`:'Your emergency contact';","$('[data-who]').textContent=good('nm')?V.nm+(V.rl&&V.rl!=='Other'?` (${V.rl})`:''):'';")
nd('Fill in their details','Add their details')
nd('Only ${PROPERTY} sees this, to help if you need it','Shared only with the property')
nd('For 48 hours after you book','Within 48 hours of booking');nd("'And No Place, No Pay'","'Also covers No Place, No Pay'")
nd('Make sure they are on for your card','Must be enabled on your card');nd("'Goes to the payment gateway'","'Charged by the payment gateway'")
nd("put('facts',`${money(b.rent)}/week · ${b.size} sqm · Private bath`)","put('facts',money(b.rent)+'/week')")
# ---- the top: 76 on the form, 68 on the room page and on Check your details. The page scrolls from under the 68, the pills hang 8 lower
nd("const PILL=64,HD=64","const PILL=76,HD=64,CLW=120")
nd('stroke="#B9C0CB" stroke-dasharray="5 4"','stroke="#D3D8DF" stroke-dasharray="5 4"')
nd("$('.ln i').style.transform=`scaleX(${inRoom?.2:end()?1:cl(([1,2,3,4].filter(k=>full(k)&&k!==cur).length+2)/5,0,1)})`;","$('.ln i').style.width=(inRoom?20:end()?100:cl(([1,2,3,4].filter(k=>full(k)&&k!==cur).length+2)*20,0,100))+'%';")
# ---- the cross over every sheet
FX=lambda a:'<button type="button" class="fx" '+a+' aria-label="Close">${PI(\'close\',20,\'#111928\')}</button>'
nd('<div class="sx"><i class="gb"></i>','<div class="sx">'+FX('data-no')+'<i class="gb"></i>')
nd('<div class="es" role="dialog" aria-label="Change">','<div class="es" role="dialog" aria-label="Change">'+FX('data-edx'))
nd('<div class="q-s" role="dialog" aria-label="Enquiry form">','<div class="q-s" role="dialog" aria-label="Enquiry form">'+FX('data-qx'))
nd('<button type="button" class="cx" data-xx aria-label="Close">${XI}</button>','<button type="button" class="fx" data-xx aria-label="Close">${XI}</button>')
nd('OI.innerHTML=`<i class="gb"></i><div class="hh pol"><b>${o.n}</b><button type="button" class="cx" data-og aria-label="Close">${XI}</button></div>','OI.innerHTML=`<button type="button" class="fx" data-og aria-label="Close">${XI}</button><i class="gb"></i><div class="hh pol"><b>${o.n}</b></div>')
ndall('${CX}','');ndall('<button type="button" data-no>Close</button>','')
nd("if(t.closest('.edm'))return undo();","if(t.closest('.edm')||t.closest('[data-edx]'))return undo();")
nd("if(has('.q-d')){","if(has('[data-qx]')){if(!busy)noLead();return true;}if(has('.q-d')){")
nd("ph.clientHeight-52);if(now)","ph.clientHeight-ROOM());if(now)")
nd("const fit=(now)=>{","const ROOM=()=>64+Math.max(16,$('.tp').offsetHeight-76);\nconst fit=(now)=>{")
nd("Math.max(0,top-52)","Math.max(0,top-ROOM())")
# ---- the number in a box of its own: the line goes round the box they are in
nd("b=[...spot(id),n.offsetWidth,id==='lq'?96:n.offsetHeight]","b=(([x,y],w,h)=>!FD[id].m?[x,y,w,h]:ccf===id?[x,y,104,h]:[x+CLW,y,w-CLW,h])(spot(id),n.offsetWidth,id==='lq'?96:n.offsetHeight)")
nd("const shut=()=>{const was=over;over='';","const shut=()=>{const was=over;over='';ccf=null;")
nd("el[id].style.setProperty('--cl',116+Math.max(0,DIAL[o].length-3)*10+'px');};","upd();};")
nd("el[id].style.removeProperty('--cl');","")
# ---- a finished part, changed in its sheet: "Update" wakes up only when something is different
nd('data-save><span class="y">Save</span>','data-save><span class="y">Update</span>')
nd("const es=$('.es')","""const SVB=$('[data-save]'),dirty=()=>{const k=eq,w=was0;return k>=0&&!!w&&(Object.keys(FD).some(id=>FD[id].s===k&&((V[id]||'')!==(w.V[id]||'')||(FD[id].m&&(CC[id]||'India')!==(w.CC[id]||'India'))))||(k===1&&$$('.gn s').findIndex(e=>e.classList.contains('y'))!==w.gen)||(k===2&&med!==w.med)||(k===4&&who!==w.who));};
const upd=()=>{if(eq<0)return;const y=dirty();SVB.classList.toggle('dis',!y);SVB.setAttribute('aria-disabled',!y);};
const es=$('.es')""")
nd("was0={V:{...V},who,","was0={V:{...V},CC:{...CC},who,")
nd("fit(true);ph.classList.add('eon');};","fit(true);upd();ph.classList.add('eon');};")
nd("if(!y)e.classList.remove('ok','ten');}};","if(!y)e.classList.remove('ok','ten');}upd();};")
nd("x.classList.toggle('y',x===gn));return thumb();}","x.classList.toggle('y',x===gn));thumb();return upd();}")
nd("$('.ck').classList.toggle('y',med);trade();","$('.ck').classList.toggle('y',med);upd();trade();")
nd("lines();const m=$('[data-mo=\"4\"]');if(who===1)","lines();upd();const m=$('[data-mo=\"4\"]');if(who===1)")
nd("V[id]=w.V[id];err(id);show(id);});if(k===2","V[id]=w.V[id];err(id);show(id);if(FD[id].m)setCode(id,w.CC[id]||'India');});if(k===2")
nd("const save=async()=>{const k=eq;if(k<0||busy)return;","const save=async()=>{const k=eq;if(k<0||busy||!dirty())return;")
# ---- the price, from the application step on: a small arrow, and the whole sum in a sheet
nd('<span data-b="for"></span></span><em>Save up to £400</em>','<span data-b="for"></span>${PI(\'chevron-down\',16)}</span><em>Save up to £400</em>')
nd("const policy=()=>{","""const bill=()=>{if(busy)return;plain();sb.innerHTML=`<div class="hh pol"><b>Price breakdown</b></div><div class="pb bil">${[['Rent','rent'],['Stay','weeks'],['Total rent','total']].map(([a,b])=>`<p>${a}<b data-b="${b}"></b></p>`).join('')}<hr><p>Deposit amount<b>£1,000.00</b></p><p>Processing fee<b>£36.27</b></p><hr><p class="q">Payable now<b>£1,036.27</b></p></div>`;written();over='son';ph.classList.add('son');};
const policy=()=>{""")
# ---- the question before leaving
nd('<div class="sd"></div>','<div class="lv0"><i data-lvk></i><div class="lvc" role="alertdialog" aria-label="Leave your booking?"><b>Leave your booking?</b><p>You’re just <span></span> away<br>from your <u data-b="room"></u>.</p><button type="button" class="go" data-lvk><span class="y">Keep booking</span></button><button type="button" data-lvx>Leave</button></div></div><div class="sd"></div>')
nd("const toProp=()=>{","""const stay=()=>ph.classList.remove('lvo');
const quit=()=>{if(busy)return;const n=[1,2,3,4].filter(k=>!full(k)).length;if(scr==='room'&&n===4)return toProp();shut();const c=Math.max(1,n);$('.lvc p span').textContent=c+(c>1?' steps':' step');ph.classList.add('lvo');};
const toProp=()=>{""")
nd("if(has('[data-prop]')){toProp();return true;}","if(has('[data-prop]')){quit();return true;}")
nd("const mine=t=>{const has=s=>t.closest(s);","const mine=t=>{const has=s=>t.closest(s);\n if(has('.lv0')){if(has('[data-lvk]'))stay();else if(has('[data-lvx]')){stay();toProp();}return true;}if(has('.pr>.m')){if(scr==='form'&&!end())bill();return true;}")
# the phone's own Back closes the topmost thing first, and asks before it leaves the form
nd("""const x=$$('[aria-label=Close]').find(e=>e.offsetWidth&&getComputedStyle(e).visibility==='visible');if(x){x.click();return true;}""","""if(ph.classList.contains('lvo')){stay();return true;}const x=$$('.o-i [aria-label=Close],.o-all [aria-label=Close],.x-all [aria-label=Close]').find(e=>e.offsetWidth&&getComputedStyle(e).visibility==='visible');if(x){x.click();return true;}""")
nd("if(!busy){if(scr==='lead')noLead();else toProp();}return true;};","if(!busy){if(scr==='lead')noLead();else quit();}return true;};")
# ---- the line of light over the small passport: once, when they come to the page
nd("const passOff=()=>{","""let beamed=false;const beam=()=>{const b=$('.sc');if(beamed||calm)return;later1(500,()=>{if(beamed||scr!=='form'||cur!==1||over||b.classList.contains('dn2'))return;beamed=true;b.classList.add('bmg');later1(2000,()=>b.classList.remove('bmg'));});};
const passOff=()=>{beamed=false;$('.sc').classList.remove('bmg');$('.sc').style.setProperty('--sw',48+$('.sa s').offsetWidth+'px');stay();""")
nd("swap(room,'form').then(()=>{if(g!==gen||end()||act)return;","swap(room,'form').then(()=>{if(g===gen)beam();if(g!==gen||end()||act)return;")
# ---- the row icons of "Check your details", the same Pikaicons as in the app
_A='/Users/amberuser/bookform/.claude/worktrees/pills-and-one-page/BookformPrototype/Bookform/Assets.xcassets/'
_ic=_json.loads(open(S+'js/icons.js').read().split('const IC=')[1].split(';\nconst LOGO=')[0])
for _k,_f in (('User','Check-User'),('Home','Check-Home'),('School','Check-School'),('Phone','Check-Phone'),('Guarantor','Check-Guarantor'),('KCancellation','Know-Cancellation'),('KTerms','Check-Terms'),('KGlobe','Know-Globe'),('KReceipt','Know-Receipt')):
    _s=open(_A+_f+'.imageset/'+_f.lower()+'.svg').read().strip();_o=_ic[_k]
    _w=_re.search(r'width="(\d+)" height="(\d+)"',_o);_cl='class="ic" ' if 'class="ic"' in _o else ''
    _s=_re.sub(r'<svg width="[\d.]+" height="[\d.]+"','<svg '+_cl+'width="%s" height="%s"'%_w.groups(),_s,count=1);_ic[_k]=_s
_all=open(S+'js/icons.js').read();_i=_all.index('const IC=');_j=_all.index(';\nconst LOGO=')
open(S+'js/icons.js','w').write(_all[:_i]+'const IC='+_json.dumps(_ic,ensure_ascii=False)+_all[_j:])
nd('<s></s><img src="img/shield.png" alt=""></div>','</div>')
_all=open(S+'js/icons.js').read()
for _a,_b in zip(('#B57B2A','#D9A75E','#B07A2C'),('#9A6418','#C08A3A','#95611A')):
    assert _all.count(_a)==1;_all=_all.replace(_a,_b)
open(S+'js/icons.js','w').write(_all)
