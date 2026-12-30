p='/private/tmp/claude-502/s/707797389074/scratchpad/share/site/css/page.css';t=open(p).read()
def ed(a,b):
    global t
    assert t.count(a)==1,(t.count(a),a);t=t.replace(a,b)
ed(".phone { --sb: 54px; position","/* --sb: the clock's strip on top, --bb: the home bar's strip below */\n.phone { --sb: 54px; --bb: 16px; position")
ed(".phone input {",".phone .eng { height: calc(100% - var(--bb)); }\n.phone input {")
ed(".phone .eng [data-at=prop] .pg > .sb { opacity: 1; }\n","")
ed(".phone { --sb: env(safe-area-inset-top, 0px); }",".phone { --sb: env(safe-area-inset-top, 0px); --bb: env(safe-area-inset-bottom, 0px); }")
ed(".phone .im1 { margin-top: -40px; }",".phone .im1 { margin-top: -10.5%; }")
ed("display: block; touch-action: none; -webkit-user-select: none; user-select: none; }","display: block; touch-action: none; -webkit-user-select: none; user-select: none; transition: top .42s cubic-bezier(.32, .72, 0, 1); }\n  .flo.out { top: 22%; }")
open(p,'w').write(t)
