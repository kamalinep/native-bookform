P = '/private/tmp/claude-502/s/707797389074/scratchpad/share/src/extra.css'
c = open(P).read()
c = c.replace('@media(prefers-reduced-motion:reduce){.fl.nu,.fl.nu span{animation:none}}\n', '')
assert 'ln1' not in c
c = c.rstrip('\n') + '''
/* nothing left to fill in: the button opens, says where it goes, and the line runs round it once */
.fl span[data-i=ar]{transition:opacity .18s ease-out .09s,transform .42s var(--k)!important}
.fl.nm span[data-i=ar]{transform:translateX(72px)}
.fl span[data-i=chk]{color:#1F2A37;font-size:14px;font-weight:600;transform:translateX(-12px)}
.fl.nm span[data-i=chk]{transition:opacity .24s ease-out .16s!important}
.fl svg.ln1{position:absolute;inset:0;width:100%;height:100%;overflow:visible;pointer-events:none;transform:none;transition:none;opacity:0}
.fl .ln1 rect{width:calc(100% - 1.5px);height:46.5px;fill:none;stroke:#F0486A;stroke-width:1.5;stroke-linecap:round;stroke-dasharray:0 1;stroke-dashoffset:-.439}
.fl.nm svg.ln1{animation:ln1o 1.6s linear .9s both}
.fl.nm .ln1 rect{animation:ln1 1.6s linear .9s both}
@keyframes ln1o{0%,100%{opacity:0}5%,92%{opacity:1}}
@keyframes ln1{0%{stroke-dasharray:0 1;stroke-dashoffset:-.439;animation-timing-function:cubic-bezier(.4,0,.7,.7)}30%{stroke-dasharray:.2 .8;stroke-dashoffset:-.479}70%{stroke-dasharray:.2 .8;stroke-dashoffset:-1.139;animation-timing-function:cubic-bezier(.3,.3,.4,1)}100%{stroke-dasharray:0 1;stroke-dashoffset:-1.439}}
@media(prefers-reduced-motion:reduce){.fl.nm svg.ln1{animation:none;opacity:0}}
'''
open(P, 'w').write(c)
print('styles in')
