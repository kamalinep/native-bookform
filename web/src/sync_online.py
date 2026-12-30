# copies the built page into the public link's folder, with the lines only the public page needs
import os, shutil, json
S = '/private/tmp/claude-502/s/707797389074/scratchpad/share/site/'
O = '/private/tmp/claude-502/s/707797389074/scratchpad/online/'
head = '''<meta name="robots" content="noindex,nofollow">
<meta name="theme-color" content="#ffffff">
<meta name="description" content="Clickable prototype. Names, prices and dates are samples; nothing is sent or saved.">
<meta property="og:title" content="Amber bookform, two versions">
<meta property="og:description" content="Clickable prototype. Tap through it on your phone.">
<meta property="og:type" content="website">
<meta property="og:url" content="https://kamalinep.github.io/bookform-prototype/">
<meta property="og:image" content="https://kamalinep.github.io/bookform-prototype/img/preview.jpg">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">'''
h = open(S + 'index.html').read()
assert h.count('<!-- online only -->') == 1
i = h.index('<meta name="claude:search"')
h = h[:i] + h[h.index('\n', i) + 1:]
open(O + 'index.html', 'w').write(h.replace('<!-- online only -->', head))
n = 0
for d, _, fs in os.walk(S):
    for f in fs:
        a = os.path.join(d, f)
        r = os.path.relpath(a, S)
        if r == 'index.html' or f.startswith('.'):
            continue
        b = O + r
        if not os.path.exists(b) or open(a, 'rb').read() != open(b, 'rb').read():
            os.makedirs(os.path.dirname(b), exist_ok=True)
            shutil.copyfile(a, b)
            n += 1
            print('changed', r)
print(n, 'files')

# every file carries its own number, so a phone that opened the page before never mixes old parts with new ones
import re as _re, hashlib as _h
_O = '/private/tmp/claude-502/s/707797389074/scratchpad/online/'
_t = open(_O + 'index.html').read()
_t = _re.sub(r'((?:href|src)=")((?:css/|js/)?[\w-]+\.(?:css|js))(?:\?v=\w+)?"', lambda m: m[1] + m[2] + '?v=' + _h.sha1(open(_O + m[2], 'rb').read()).hexdigest()[:8] + '"', _t)
open(_O + 'index.html', 'w').write(_t)
print(_re.findall(r'[\w/.-]+\?v=\w+', _t))
