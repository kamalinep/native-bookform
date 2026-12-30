# the user's spacing: "Best way to reach you" stands 16 under "Got questions?", like the fields above it. App and link.
# And the link's phone gets a real iPhone's strips: 62 on top, 34 below.
B = '/private/tmp/claude-502/s/707797389074/scratchpad/'
D = '/Users/amberuser/bookform/.claude/worktrees/pills-and-one-page/BookformPrototype/Bookform/Sources/'


def swap(t, a, b):
    assert t.count(a) == 1, (t.count(a), a[:80])
    return t.replace(a, b)


t = open(D + 'LeadVariants.swift').read()
t = swap(t, "    static let typing: CGFloat = 24 + 68 + 32 + 272 + 24 + 17 + 2 + footer", "    static let typing: CGFloat = 24 + 68 + 32 + 272 + 16 + 17 + 2 + footer")
t = swap(t, "                        TrustpilotLine()\n                    }\n                    // The question box opens over this space", "                        TrustpilotLine()\n                    }\n                    // 16 under the last field, like the fields themselves.\n                    .padding(.top, -8)\n                    // The question box opens over this space")
open(D + 'LeadVariants.swift', 'w').write(t)

P = B + 'share/'
t = open(P + 'src/extra.css').read()
t += '''/* the choices stand 16 under the last field, like the fields themselves */
.enq h5{margin-top:16px}
'''
open(P + 'src/extra.css', 'w').write(t)
t = open(P + 'site/css/page.css').read()
t = swap(t, "--sb: 54px; --bb: 16px;", "--sb: 68px; --bb: 34px;")
t = swap(t, "/* long lists only draw", '''/* the iPhone's own numbers: the clock's strip is 62, the page's name stands in the middle of the 68 under it, the pills 80 */
@media (min-width: 601px) {
  .phone .eng { --tb: calc(var(--sb) + 62px); }
  .phone .eng .sb { height: 62px; padding-top: 4px; }
  .phone .eng .o-h { height: 130px; padding-top: 62px; }
}
/* long lists only draw''')
t = swap(t, "top: 11px; width: 126px; height: 37px;", "top: 14px; width: 126px; height: 37px;")
t = swap(t, "bottom: 6px; width: 140px;", "bottom: 8px; width: 140px;")
open(P + 'site/css/page.css', 'w').write(t)
print('spacing in')
