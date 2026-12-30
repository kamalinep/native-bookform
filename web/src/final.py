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
nd("put('facts',`${money(b.rent)}/week · ${b.size} sqm · Private bath`)","put('facts',b.room+' · '+money(b.rent)+'/week')")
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
# code and number are one box again: the line goes round the whole box
nd("b=[...spot(id),n.offsetWidth,id==='lq'?96:n.offsetHeight]","b=(o=>[...spot(o?o.firstElementChild.dataset.f:id),(o||n).offsetWidth,id==='lq'?96:n.offsetHeight])(n.closest('.nr'))")
nd("const shut=()=>{const was=over;over='';","const shut=()=>{const was=over;over='';ccf=null;")
nd("*10+'px');};","*10+'px');upd();};")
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
for _k,_f in (('User','Check-User'),('Home','Check-Home'),('School','Check-School'),('Phone','Check-Emergency'),('Guarantor','Check-Guarantor'),('KCancellation','Know-Cancellation'),('KTerms','Check-Terms'),('KGlobe','Know-Globe'),('KReceipt','Know-Receipt')):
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
# ---- the stay card (2026-12-30): photo 60, name, price and a plain star on top; the ticket with its notches, dashed line and plain dates below. 4 taller than before
nd('<h3 data-b="room"></h3><p>${PROPERTY}<br><span','<h3>${PROPERTY}</h3><p><br><span')
nd('<br><span data-b="facts"></span></p><span class="rt">5.0<i>/5</i></span>',
 '<br><em><span data-b="facts"></span><svg width="11" height="11" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 2.2l3 6.3 6.9.9-5.1 4.8 1.3 6.9L12 17.7l-6.1 3.4 1.3-6.9L2.1 9.4l6.900-.9z"/></svg><b aria-label="Rated 5.0 out of 5">5.0</b></em></p>')
nd("ER=[200,260,320,396,456]","ER=[204,264,324,400,460]")
nd("a=532,b=a+g[0]","a=536,b=a+g[0]")
nd("[[g.A,200,180],[g.B,396,120]]","[[g.A,204,180],[g.B,400,120]]")
nd("PILL+g.row[0]-184,16,e","PILL+g.row[0]-188,16,e")
# ---- Amber Guarantee, "Smooth paper, satin wax" (2026-12-30): the envelope with the logo in the middle, the promises on a white strip
nd("${LOGO}<p>Lowest price · Verified · 24/7 help</p>","<div class=\"env\"><i></i><img src=\"img/guarantee-logo.svg\" alt=\"Amber Guarantee\"></div><ul class=\"ro\"><li><svg width=\"16\" height=\"16\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.25\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\"><path d=\"M8.5105 8.51245H8.5305M15.7725 5.87298L18.194 8.29448C19.5101 9.6106 20.1682 10.2687 20.5277 10.9743C21.2543 12.4003 21.2543 14.0881 20.5277 15.5142C20.1682 16.2198 19.5101 16.8779 18.194 18.194C16.8779 19.5101 16.2198 20.1682 15.5142 20.5277C14.0881 21.2543 12.4003 21.2543 10.9743 20.5277C10.2687 20.1682 9.6106 19.5101 8.29448 18.194L5.87297 15.7725C4.75976 14.6593 4.20315 14.1026 3.81725 13.45C3.47524 12.8716 3.23281 12.2399 3.1001 11.5811C2.95035 10.8379 2.99172 10.0518 3.07447 8.47968L3.11768 7.65876C3.19793 6.13396 3.23805 5.37156 3.55489 4.78079C3.83397 4.26041 4.26041 3.83397 4.78079 3.55489C5.37156 3.23805 6.13396 3.19793 7.65876 3.11768L8.47968 3.07447C10.0518 2.99172 10.8379 2.95035 11.5811 3.1001C12.2399 3.23281 12.8716 3.47524 13.45 3.81725C14.1026 4.20315 14.6593 4.75976 15.7725 5.87298ZM9.4895 8.48779C9.4895 9.04008 9.04179 9.48779 8.4895 9.48779C7.93722 9.48779 7.4895 9.04008 7.4895 8.48779C7.4895 7.93551 7.93722 7.48779 8.4895 7.48779C9.04179 7.48779 9.4895 7.93551 9.4895 8.48779Z\"/></svg>Lowest price</li><li><svg width=\"16\" height=\"16\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.25\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\"><path d=\"M9.1334 12.0191L11.1401 14.0237C12.1242 12.303 13.499 10.8499 15.1334 9.73381M10.8837 2.36804L5.4961 4.31356C4.34691 4.72854 3.56421 5.799 3.51725 7.01992L3.39 10.3285C3.23232 14.4282 5.36929 18.2749 8.93337 20.3071L10.454 21.1741C11.3549 21.6878 12.4571 21.6998 13.3689 21.2059L14.8575 20.3995C18.6748 18.3318 20.9189 14.2123 20.586 9.88366L20.359 6.93316C20.2685 5.7566 19.4967 4.74238 18.3868 4.34159L12.9216 2.36804C12.2631 2.13025 11.5422 2.13025 10.8837 2.36804Z\"/></svg>Verified</li><li><svg width=\"16\" height=\"16\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.25\" stroke-linecap=\"round\" stroke-linejoin=\"round\" aria-hidden=\"true\"><path d=\"M20.9934 15.618C21.3545 14.356 20.6246 13.0399 19.3626 12.678C18.1001 12.316 16.7832 13.046 16.4212 14.3084L15.3724 17.9659C15.0104 19.2284 15.7404 20.5453 17.0029 20.9073C18.2654 21.2693 19.5823 20.5393 19.9443 19.2768L20.9934 15.618ZM20.9934 15.618C21.3295 14.6447 21.512 13.5997 21.512 12.5121C21.512 7.25872 17.2533 3 11.9999 3C6.74651 3 2.48779 7.25872 2.48779 12.5121C2.48779 13.5995 2.67024 14.6442 3.0062 15.6174M20.9934 15.618C20.9909 15.6254 20.9883 15.6327 20.9858 15.6401M3.0062 15.6174C2.64547 14.3555 3.37534 13.0398 4.63718 12.6779C5.89965 12.3159 7.21656 13.0459 7.57856 14.3084L8.62732 17.9658C8.98933 19.2283 8.25936 20.5452 6.99689 20.9072C5.73441 21.2692 4.41751 20.5392 4.0555 19.2768L3.0062 15.6174ZM3.0062 15.6174C3.01213 15.6346 3.01811 15.6518 3.02414 15.6689\"/></svg>24/7 help</li></ul>")
