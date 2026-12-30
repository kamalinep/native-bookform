// One phone on the page. The second version is only made when it is asked for, so nothing runs behind the first.
const phones = [...document.querySelectorAll('.phone')], forms = [], all = s => [...document.querySelectorAll(s)];
const stage = document.querySelector('main'), device = document.querySelector('.device'), screenBox = document.querySelector('.screen'), flo = document.querySelector('.flo');
let shown = 0;

// The design is drawn for a phone of at least 375 by 700. Where a browser leaves less, everything gets a touch smaller together, so nothing is ever cut.
const fit = () => {
  const phone = matchMedia('(max-width: 600px) and (pointer: coarse)').matches, W = stage.clientWidth, H = stage.clientHeight;
  if (!phone) {
    const k = Math.min(1, (H - 24) / 898, (W - 24) / 438);
    device.style.transform = `translateX(-50%) scale(${k})`; device.style.transformOrigin = '50% 0';
    phones.forEach(p => { p.style.cssText = ''; });
    return;
  }
  device.style.transform = device.style.transformOrigin = '';
  const k = Math.min(1, W / 375, H / 700);
  phones.forEach(p => { p.style.width = Math.round(W / k) + 'px'; p.style.height = Math.round(H / k) + 'px'; p.style.transform = k < 1 ? `scale(${k})` : ''; });
};
fit();
new ResizeObserver(fit).observe(stage);

// the same for browsers that don't know overflow: clip
document.addEventListener('scroll', e => { const t = e.target; if (t.nodeType === 1 && t.matches('body, .screen, .phone, .eng, .ph, .o-all, .x-all, .ho, .q-s') && (t.scrollTop || t.scrollLeft)) t.scrollTo(0, 0); }, true);

const make = i => forms[i] ||= bookform(phones[i], phones[i].dataset.mode);
const form = i => { make(i); return phones[i]._t; };

// the little tab shows its name on the property page and keeps to the edge everywhere else
const at = () => { const h = phones[shown].querySelector('.ph').classList; flo.classList.toggle('out', phones[shown]._t.at() === 'prop'); flo.classList.toggle('away', ['kon', 'son', 'eon', 'lvo'].some(c => h.contains(c))); };
const watch = i => new MutationObserver(at).observe(phones[i].querySelector('.ph'), { attributes: true, attributeFilter: ['data-at', 'class'] });

const show = i => {
  const first = !forms[i];
  make(i); if (first) watch(i);
  shown = i; LIVE = phones[i];
  phones.forEach((p, n) => p.classList.toggle('on', n === i));
  all('[data-tab]').forEach(b => b.setAttribute('aria-selected', +b.dataset.tab === i));
  flo.querySelector('.tab span').textContent = i ? 'One long page' : 'Step by step';
  at();
};
show(0);

const open = y => { flo.classList.toggle('open', y); flo.querySelector('.tab').setAttribute('aria-expanded', y); };
all('[data-tab]').forEach(b => b.onclick = () => { open(false); show(+b.dataset.tab); });
all('[data-again]').forEach(b => b.onclick = () => { open(false); forms[shown].restart(); LIVE = phones[shown]; });
document.addEventListener('pointerdown', e => { if (!e.target.closest('.flo')) open(false); }, true);

// tap it to open, or move it up and down if it is in the way
{ let y0 = null, t0 = 0, moved = false; const tab = flo.querySelector('.tab');
  tab.addEventListener('pointerdown', e => { y0 = e.clientY; t0 = flo.offsetTop; moved = false; tab.setPointerCapture(e.pointerId); });
  tab.addEventListener('pointermove', e => { if (y0 === null) return; const d = e.clientY - y0; if (Math.abs(d) > 5) moved = true; if (moved) flo.style.top = Math.max(110, Math.min(innerHeight - 130, t0 + d)) + 'px'; });
  const up = () => { y0 = null; }; tab.addEventListener('pointerup', up); tab.addEventListener('pointercancel', up);
  tab.onclick = () => { if (!moved) open(true); moved = false; }; }

// Android's own Back goes back inside the prototype, and only leaves it from the property page
if (/Android/i.test(navigator.userAgent)) {
  let held = false; const hold = () => { if (!held) { held = true; history.pushState({ in: 1 }, ''); } };
  document.addEventListener('click', hold, true);
  addEventListener('popstate', () => { held = false; if (flo.classList.contains('open')) { open(false); hold(); } else if (phones[shown]._t.back()) hold(); else history.back(); });
}

// pictures of the later pages are fetched and unpacked before they are needed
const warm = () => ['room-deluxe1.jpg', 'room-deluxe2.jpg', 'room-bronze.jpg', 'room-gold.jpg', 'stone.jpg', 'coin.png', 'guarantee-envelope.jpg', 'pass-navy.png', 'done-door.jpg', 'done-tag.webp'].reduce((p, f) => p.then(() => { const i = new Image(); i.src = 'img/' + f; warm.kept.push(i); return i.decode().catch(() => 0); }), Promise.resolve());
warm.kept = [];
addEventListener('load', () => setTimeout(warm, 400));

// the widths of the letters are only right once the font is there
document.fonts.ready.then(() => forms.forEach(f => f && f.restart()));
