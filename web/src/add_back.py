# adds the "smaller phone" measuring and the phone's own Back to the link's build
p = '/private/tmp/claude-502/s/707797389074/scratchpad/share/src/build.py'
t = open(p).read()
a = "open(S+'js/form.js','w').write(js)"
assert t.count(a) == 1 and 'const SCL=' not in t
new = '''# ---- the phone may be drawn a touch smaller: what a finger moves and what is measured on the screen follow it
nd("const book=()=>{","const SCL=()=>ph.getBoundingClientRect().width/ph.offsetWidth||1;\\nconst book=()=>{")
nd("d=c.getBoundingClientRect().left-ph.getBoundingClientRect().left+34;","d=(c.getBoundingClientRect().left-ph.getBoundingClientRect().left)/SCL()+34;")
nd("dx=24-(w.getBoundingClientRect().left-ph.getBoundingClientRect().left);","dx=24-(w.getBoundingClientRect().left-ph.getBoundingClientRect().left)/SCL();")
nd("dy=Math.max(0,e.clientY-y0);","dy=Math.max(0,(e.clientY-y0)/SCL());")
nd("dx=ev.clientX-x0;if(","dx=(ev.clientX-x0)/SCL();if(")
# ---- the phone's own Back (Android): closes what is open, then goes back a page. False on the property page
nd("root._t={at:()=>scr,","""const back=()=>{if($('.after').classList.contains('y')){DN2.stop();again();return true;}if(ph.classList.contains('paid')){ph.classList.remove('paid');return true;}
 const x=$$('[aria-label=Close]').find(e=>e.offsetWidth&&getComputedStyle(e).visibility==='visible');if(x){x.click();return true;}
 if(over){shut();ring();relax();return true;}if(eq>=0){undo();return true;}if(ph.classList.contains('lst')){unlist();return true;}
 if(scr==='prop')return false;if(!busy){if(scr==='lead')noLead();else toProp();}return true;};
root._t={back,at:()=>scr,""")
'''
open(p, 'w').write(t.replace(a, new + a))
print('added')
