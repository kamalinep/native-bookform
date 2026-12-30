# Once nothing is left to fill in, the arrow button opens to "Check your details" and the line runs round it once.
# Takes the place of the nudge, in the app and in the link.
import shutil
B = '/private/tmp/claude-502/s/707797389074/scratchpad/'
D = '/Users/amberuser/bookform/.claude/worktrees/pills-and-one-page/BookformPrototype/Bookform/Sources/'


def swap(t, a, b):
    assert t.count(a) == 1, (t.count(a), a[:80])
    return t.replace(a, b)


# ---- the app: the footer, from the copy kept before the nudge
t = open(B + 'before-frame/V19Bookform.swift').read()
t = swap(t, "floats: floats, down: rest ? !bar.above : (left ?? 0) > on) {",
         "floats: floats, down: rest ? !bar.above : (left ?? 0) > on,\n                         named: floats && !you && !rest && left == nil && LiveRules.misses(on, booking).isEmpty) {")
t = swap(t, "    var floats = false\n    var down = true\n    let action: () -> Void\n",
         "    var floats = false\n    var down = true\n    /// Nothing is left to fill in: the floating button opens and says where it goes.\n    var named = false\n    let action: () -> Void\n")
t = swap(t, "                    V19Arrow()\n", """                    if final {
                        Text(Self.check).font(.sauce(size: 14, weight: .semibold)).foregroundStyle(V19.ink).fixedSize()
                            .offset(x: -12)
                            .opacity(floats && named ? 1 : 0)
                            .animation(fade(in: floats && named), value: floats && named)
                    }
                    V19Arrow()
""")
t = swap(t, "                        .animation(fade(in: floats)) { $0.opacity(floats ? 1 : 0) }\n",
         "                        .animation(fade(in: floats)) { $0.opacity(floats ? 1 : 0) }\n                        .offset(x: floats && named ? Self.open / 2 - 26 : 0)\n")
t = swap(t, "    var wide: CGFloat { floats ? 48 : final ? 152 : 160 }",
         """    var wide: CGFloat { floats ? (named ? Self.open : 48) : final ? 152 : 160 }
    static let checkWords = "Check your details"
    /// As long as its words need: 20, the words, 8, the arrow, 16.
    static let open: CGFloat = ((checkWords as NSString).size(withAttributes: [.font: Sauce.ui(14, .semibold)]).width + 64).rounded(.up)""")
t = t.replace("Text(Self.check).font", "Text(Self.checkWords).font")
t = swap(t, "        .animation(reduceMotion ? nil : FoldPart.move, value: floats)\n        .onAppear(perform: showCashback)\n",
         "        .animation(reduceMotion ? nil : FoldPart.move, value: wide)\n        .onAppear(perform: showCashback)\n")
a = "                button(fullWidth: false)\n                    // LeadGrowButton lands exactly here, then hands over.\n                    .modifier(GrowSwap(shows: { $0 == .off }))\n                    .offset("
t = swap(t, a, a.replace("button(fullWidth: false)\n", "button(fullWidth: false)\n                    .overlay { V19EdgeOnce(plays: floats && named) }\n"))
open(D + 'V19Bookform.swift', 'w').write(t)

# ---- the app: the running line, now also for a button with small corners
shutil.copyfile(D + 'RoomPage.swift', B + 'before-frame/RoomPage.swift')
t = open(D + 'RoomPage.swift').read()
t = swap(t, "struct V19EdgeRun: ViewModifier, Animatable {\n    var progress: CGFloat\n", """/// The same line, round the "Check your details" button, once: when the button has opened.
struct V19EdgeOnce: View {
    let plays: Bool
    @Environment(\\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0
    var body: some View {
        Color.clear
            .modifier(V19EdgeRun(progress: progress, radius: 10))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task(id: plays) {
                progress = 0
                guard plays, !reduceMotion else { return }
                try? await Task.sleep(for: .seconds(0.9))
                guard !Task.isCancelled else { return }
                withAnimation(.linear(duration: 1.6)) { progress = 1 }
            }
    }
}

struct V19EdgeRun: ViewModifier, Animatable {
    var progress: CGFloat
    /// The button's corners. Fully round when left out.
    var radius: CGFloat?
""")
t = swap(t, "                V19Edge().trim(from: a, to: b)", "                V19Edge(radius: radius).trim(from: a, to: b)")
i = t.index("struct V19Edge: Shape {")
j = t.index("\n}\n", i) + 3
t = t[:i] + """struct V19Edge: Shape {
    var radius: CGFloat?
    nonisolated func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: 0.75, dy: 0.75), k = min(radius.map { $0 - 0.75 } ?? .infinity, r.height / 2)
        return Path { p in
            p.move(to: CGPoint(x: r.maxX, y: r.midY))
            p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - k))
            p.addArc(center: CGPoint(x: r.maxX - k, y: r.maxY - k), radius: k, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
            p.addLine(to: CGPoint(x: r.minX + k, y: r.maxY))
            p.addArc(center: CGPoint(x: r.minX + k, y: r.maxY - k), radius: k, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
            p.addLine(to: CGPoint(x: r.minX, y: r.minY + k))
            p.addArc(center: CGPoint(x: r.minX + k, y: r.minY + k), radius: k, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
            p.addLine(to: CGPoint(x: r.maxX - k, y: r.minY))
            p.addArc(center: CGPoint(x: r.maxX - k, y: r.minY + k), radius: k, startAngle: .degrees(270), endAngle: .degrees(360), clockwise: false)
            p.addLine(to: CGPoint(x: r.maxX, y: r.midY))
        }
    }
}
""" + t[j:]
open(D + 'RoomPage.swift', 'w').write(t)

# ---- the link
P = B + 'share/src/'
t = open(P + 'build.py').read()
i = t.index("# ---- the arrow lifts a little")
j = t.index("open(S+'js/form.js','w').write(js)")
t = t[:i] + """# ---- nothing left to fill in: the arrow button opens and says where it goes, and the line runs round it once
nd('<span data-i="ar">${AR}</span>','<svg class="ln1"><rect x=".75" y=".75" rx="9.25" pathLength="1"/></svg><span data-i="chk">Check your details</span><span data-i="ar">${AR}</span>')
nd("$$('span',fl).forEach(s=>s.classList.toggle('y',s.dataset.i===say));","const nm=!wide&&!rest&&scr==='form'&&n===undefined&&!need(cur).length;$$('span',fl).forEach(s=>s.classList.toggle('y',s.dataset.i===say||(nm&&s.dataset.i==='chk')));fl.classList.toggle('nm',nm);")
nd("say==='ar'?'Go to the next part'","nm?'Check your details':say==='ar'?'Go to the next part'")
nd(":[(W-48)/2,48,66];",":nm?[(W-196)/2,196,66]:[(W-48)/2,48,66];")
""" + t[j:]
open(P + 'build.py', 'w').write(t)
c = open(P + 'extra.css').read()
c = c[:c.index("\n/* the arrow asks for a tap")] + '''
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
open(P + 'extra.css', 'w').write(c)
print('done')
