# everything in one file: pictures and fonts go inside, nothing is loaded from anywhere
import re,base64,json,os
S='/private/tmp/claude-502/s/707797389074/scratchpad/share/site/'
MT={'jpg':'image/jpeg','png':'image/png','webp':'image/webp','svg':'image/svg+xml','woff2':'font/woff2'}
rd=lambda f:open(S+f).read()
b64=lambda f:base64.b64encode(open(S+f,'rb').read()).decode()
uri=lambda f:'data:%s;base64,%s'%(MT[f.rsplit('.',1)[1]],b64(f))
css='\n'.join(rd(f) for f in ('fonts.css','css/form.css','css/done.css','css/page.css'))
css=re.sub(r'url\((?:\.\./)?((?:img|fonts)/[\w.-]+)\)',lambda m:'url('+uri(m.group(1))+')',css)
pics={'img/'+f:[MT[f.rsplit('.',1)[1]],b64('img/'+f)] for f in sorted(os.listdir(S+'img')) if f!='stone.jpg'}
boot='''// the pictures, kept inside this file
const PICS=%s;
for(const k in PICS){const [t,b]=PICS[k],s=atob(b),u=new Uint8Array(s.length);for(let i=0;i<s.length;i++)u[i]=s.charCodeAt(i);PICS[k]=URL.createObjectURL(new Blob([u],{type:t}));}
{const own=h=>typeof h==='string'?h.replace(/img\\/[\\w-]+\\.\\w+/g,p=>PICS[p]||p):h;
for(const [o,n] of [[Element.prototype,'innerHTML'],[HTMLImageElement.prototype,'src']]){const d=Object.getOwnPropertyDescriptor(o,n);Object.defineProperty(o,n,{...d,set(v){d.set.call(this,own(v));}});}
const a=Element.prototype.insertAdjacentHTML;Element.prototype.insertAdjacentHTML=function(p,h){a.call(this,p,own(h));};}
'''%json.dumps(pics)
js='\n'.join([boot]+[rd('js/%s.js'%n) for n in ('icons','rooms','done','form','page')])
assert '</script' not in js
h=rd('index.html')
h=re.sub(r'(?:<link rel="stylesheet"[^>]*>\s*)+',lambda m:'<style>\n'+css+'\n</style>\n',h)
h=re.sub(r'(?:<script src="[^"]*"></script>\s*)+',lambda m:'<script>\n'+js+'\n</script>\n',h)
assert 'src="js' not in h and 'rel="stylesheet"' not in h
open('/private/tmp/claude-502/s/707797389074/scratchpad/share/one/Amber bookform, two versions.html','w').write(h);print(round(len(h)/1e6,2),'MB')
