# the arrow asks for a tap: 2 seconds after the last section is done it lifts a little, and again every few seconds
A='/Users/amberuser/bookform/.claude/worktrees/pills-and-one-page/BookformPrototype/Bookform/Sources/V19Bookform.swift'
t=open(A).read()
def ed(a,b):
    global t
    assert t.count(a)==1,(t.count(a),a[:70]);t=t.replace(a,b)
ed("floats: floats, down: rest ? !bar.above : (left ?? 0) > on) {",
   "floats: floats, down: rest ? !bar.above : (left ?? 0) > on,\n                         nudges: floats && !you && !rest && left == nil && LiveRules.misses(on, booking).isEmpty) {")
ed("    var floats = false\n    var down = true\n    let action: () -> Void\n",
   "    var floats = false\n    var down = true\n    /// Everything is filled in and the arrow is the only way on: it lifts a little to ask for a tap.\n    var nudges = false\n    let action: () -> Void\n")
ed("    @State var cashback = V19Cashback.Phase.waiting\n","    @State var cashback = V19Cashback.Phase.waiting\n    @State var lifted = false\n")
ed("                    .offset(x: floats ? 16 - (UIScreen.main.bounds.width - wide) / 2 : 0)\n",
   "                    .offset(x: floats ? 16 - (UIScreen.main.bounds.width - wide) / 2 : 0, y: lifted ? -6 : 0)\n")
ed("                        .animation(fade(in: floats)) { $0.opacity(floats ? 1 : 0) }\n",
   "                        .animation(fade(in: floats)) { $0.opacity(floats ? 1 : 0) }\n                        .offset(y: lifted ? -2 : 0)\n")
ed("        .onAppear(perform: showCashback)\n","        .onAppear(perform: showCashback)\n        .task(id: nudges) { await nudge() }\n")
ed("    /// As wide as the button is: fixed in the bar,","""    /// Two seconds after there is nothing left to fill in, the button lifts a little and settles. Again every few seconds until they go on.
    func nudge() async {
        if lifted { withAnimation(.smooth(duration: 0.3)) { lifted = false } }
        guard nudges, !reduceMotion else { return }
        try? await Task.sleep(for: .seconds(2))
        while !Task.isCancelled {
            withAnimation(.timingCurve(0.33, 0, 0.2, 1, duration: 0.44)) { lifted = true }
            try? await Task.sleep(for: .seconds(0.46))
            withAnimation(.timingCurve(0.4, 0, 0.2, 1, duration: 0.7)) { lifted = false }
            try? await Task.sleep(for: .seconds(3.4))
        }
    }

    /// As wide as the button is: fixed in the bar,""")
open(A,'w').write(t)
P='/private/tmp/claude-502/s/707797389074/scratchpad/share/src/'
t=open(P+'build.py').read()
ed("open(S+'js/form.js','w').write(js)","""# ---- the arrow lifts a little when it is the only way on
nd("fl.classList.toggle('uw',!wide&&!!up);","fl.classList.toggle('uw',!wide&&!!up);fl.classList.toggle('nu',!wide&&!!up&&!rest&&scr==='form'&&!need(cur).length&&n===undefined);")
open(S+'js/form.js','w').write(js)""")
open(P+'build.py','w').write(t)
c=open(P+'extra.css').read()
if 'nudge' not in c:
    c+='''
/* the arrow asks for a tap: up a little, and back */
@keyframes nudge{0%{translate:0 0;animation-timing-function:cubic-bezier(.33,0,.2,1)}10%{translate:0 -6px;animation-timing-function:cubic-bezier(.4,0,.2,1)}26%,100%{translate:0 0}}
@keyframes nudgearrow{0%{translate:0 0;animation-timing-function:cubic-bezier(.33,0,.2,1)}10%{translate:0 -2px;animation-timing-function:cubic-bezier(.4,0,.2,1)}26%,100%{translate:0 0}}
.fl.nu{animation:nudge 4.5s 2s infinite both}
.fl.nu span{animation:nudgearrow 4.5s 2s infinite both}
.kon .fl.nu,.son .fl.nu,.eon .fl.nu,.kon .fl.nu span,.son .fl.nu span,.eon .fl.nu span,.fl.nu:active{animation:none}
'''
    open(P+'extra.css','w').write(c)
print('nudge added')
