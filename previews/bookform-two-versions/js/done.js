// What plays after paying: the door, the tag "Processing your booking", then the page with the ticket.
// root: an empty element. book(): the chosen room and dates. leave(): what View bookings and the cross do.
function afterPayment(root, book, leave) {
  const im = (n, c = '') => `<img src="img/done-${n}" alt=""${c ? ` class="${c}"` : ''}>`;
  const X = '<button type="button" class="x" aria-label="Close"><svg width="16" height="16" viewBox="0 0 16 16" stroke="#1F2A37" stroke-width="1.8" stroke-linecap="round"><path d="M3 3l10 10M13 3L3 13"/></svg></button>';
  const BAR = '<div class="bar"><span class="chat"><svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#1F2A37" stroke-width="1.8" stroke-linejoin="round"><path d="M4 5h16v11H11l-4 3.5V16H4z"/></svg></span><button type="button" class="vb">View bookings</button></div>';
  const CH = '<svg width="7" height="12" viewBox="0 0 7 12" fill="none" stroke="#1F2A37" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><path d="M1 1l5 5-5 5"/></svg>';
  const EXTRAS = [['Kit.png', 'Essential Kit', 'Save 70%'], ['Flights.png', 'Flights', 'Flat 7% Off'], ['Forex.png', 'Forex Card'], ['Pickup.png', 'Airport Pickup'], ['Sim.png', 'SIM Card']];
  const READY = `<div class="am" style="top:268px"><div class="hd"><b>Move-In Ready</b><div class="by">Powered by <img src="img/done-logo.svg" alt="amber+"></div></div><div class="g">${EXTRAS.map(([k, n, d]) => `<div class="t"><span>${im(k)}${d ? `<em>${d}</em>` : ''}</span><span>${n}${CH}</span></div>`).join('')}</div></div>`;
  const paper = (h, c) => `<svg width="358" height="${h}" viewBox="0 0 358 ${h}" fill="#fff" stroke="#DDE1E6"><path d="M16.5.5h325a16 16 0 0 1 16 16v${c - 24.5}a8 8 0 0 0 0 16v${h - c - 25}a16 16 0 0 1-16 16h-325a16 16 0 0 1-16-16V${c + 8}a8 8 0 0 0 0-16V16.5a16 16 0 0 1 16-16z"/><path d="M17 ${c}h324" stroke-dasharray="4 4" stroke-linecap="round" stroke="#CDD2DA"/></svg>`;
  const ticket = b => `<div class="tk" style="top:16px;height:228px">${paper(228, 104)}<div style="padding:20px 20px 0"><h1 style="font-size:18px;line-height:22px">We’re processing your booking!</h1><p class="sub">Our team will connect with you in<br>the next few hours.</p></div><div style="padding:40px 20px 0"><div class="rn">${b.room} at<br>${b.property}</div><div class="dt"><b>${b.moveIn}</b><s></s><span>${b.weeks} weeks</span><s></s><b>${b.moveOut}</b><span class="n">Move in</span><span class="o">Move out</span></div></div></div>`;
  const CLOCK = '<svg class="ck" width="44" height="44" viewBox="0 0 44 44" fill="none" stroke-linecap="round" stroke-linejoin="round"><circle cx="22" cy="22" r="16.5" stroke="#166534" stroke-width="2.4"/><g stroke="#166534" stroke-width="2.4"><path class="h1" d="M22 22V13"/><path class="h2" d="M22 22v-6.4"/></g></svg>';
  const MUG = '<svg class="mug" width="60" height="54" viewBox="0 0 60 54" fill="none" stroke="#1F2A37" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path class="s1" d="M22.5 14.5c-2.4-2.8 2.4-4.7 0-8"/><path class="s2" d="M32 14.5c-2.4-2.8 2.4-4.7 0-8"/><path d="M13 21H41V40.5a6 6 0 0 1-6 6H19a6 6 0 0 1-6-6Z"/><path d="M41 26.5h3.5a6 6 0 0 1 6 6v2.5a6 6 0 0 1-6 6H41"/></svg>';
  const TAG = `<div class="on"><div class="tg"><span class="crb">${im('cb.png')}</span><img class="crd crf" src="img/done-cf.png" alt=""><div class="pp"><div class="fa w">${im('tag.webp')}<div>${CLOCK}<b>Processing<br>your booking</b><span><i class="w1">Taking your payment</i><i class="w2">Sending it to our team</i></span></div></div><div class="fa bk">${im('tag.webp')}<div class="b3">${MUG}<span>Sit back<br>and relax</span></div></div></div></div></div>`;
  const roll = (...n) => `<i class="co"><i>${n.map(x => `<u>${x}</u>`).join('')}</i></i>`;
  const SAVED = n => `<p class="el"><b class="ny" aria-label="£${n}"><u>£</u>${(n > 400 ? roll(0, 1, 2, 3, 4, 5) : roll(9, 0, 1, 2, 3, 4))}${roll(5, 6, 7, 8, 9, 0)}${roll(5, 6, 7, 8, 9, 0)}</b><span class="wy">saved with property cashback</span></p>`;
  const page = b => `<div class="scr2"><div class="in2"><div class="top"><div class="sc c2">${im('door.jpg')}${im('door.jpg', 'up')}${TAG}</div><div class="lite"></div></div><div class="edw"><div class="ed"></div></div><div class="sheet">${SAVED(b.saved)}${ticket(b)}${READY}</div></div></div>${STATUS}${X}${BAR}`;

  // motion: one calm curve for everything that travels
  const settle = (x, w) => x <= 0 ? 0 : x >= 1 ? 1 : (1 - (1 + w * x) * Math.exp(-w * x)) / (1 - (1 + w) * Math.exp(-w));
  const curve = (f, n = 60) => 'linear(' + Array.from({ length: n + 1 }, (_, i) => f(i / n).toFixed(4)).join(',') + ')';
  const SPRING = curve(x => settle(x, 6.6)), OUT = 'cubic-bezier(.22,.8,.3,1)', GLIDE = 'cubic-bezier(.36,.02,.14,1)', ROLL = 'cubic-bezier(.24,.4,.2,1)', TURN = 'cubic-bezier(.45,.05,.2,1)';
  const move = x => ({ transform: x }), fade = (x, o) => ({ transform: x, opacity: o }), Y = y => move(`translateY(${y}px)`);
  const EDGE = 204, TOP = 240, OFF = 870, START = 60, TAG_IN = START + 350, LINE2 = 2060, RISE = 3700, S = 1.45;
  let running = [];

  const play = () => {
    root.innerHTML = `<div class="ph k2 m4">${page(book())}</div>`;
    const ph = root.firstChild, calm = matchMedia('(prefers-reduced-motion:reduce)').matches;
    size();
    const A = (s, frames, delay, duration, easing = SPRING) => ph.querySelectorAll(s).forEach(e => running.push(e.animate(frames, { delay, duration, easing, fill: 'both' })));
    const swing = (a, ms, per, k, n = 72) => Array.from({ length: n + 1 }, (_, j) => { const t = j / n * ms / 1000; return move(`rotate(${(a * Math.exp(-k * t) * Math.cos(2 * Math.PI * t / per) * (1 - j / n)).toFixed(3)}deg)`); });
    // the tag slides onto the handle and swings, its small line changes once
    A('.on', [fade('translateX(-52px)', 0), { ...fade('translateX(-40px)', 1), offset: .3 }, fade('none', 1)], TAG_IN, 820, OUT);
    A('.tg', swing(-11, 2600, 1.05, 1.7), TAG_IN + 350, 2600, 'linear');
    A('.h1', [move('rotate(0deg)'), move('rotate(720deg)')], TAG_IN, 3000, 'cubic-bezier(.4,.1,.3,1)');
    A('.w1', [fade('none', 1), fade('translateY(-8px)', 0)], LINE2, 300, 'ease-out');
    A('.w2', [fade('translateY(8px)', 0), fade('none', 1)], LINE2 + 180, 520);
    // the page rises and the door draws back with it
    A('.sheet', [Y(OFF), Y(TOP)], RISE, 1100);
    A('.edw', [Y(OFF - TOP), Y(0)], RISE, 1100);
    A('.c2', [move(`translate3d(${195 - 318 * S}px,-15px,0) scale(${S})`), move('translate3d(-28px,-68px,0) scale(.7)')], RISE, 1100);
    A('.bar', [move('translateY(100px)'), move('none')], RISE + 140, 960);
    A('.x', [{ opacity: 0 }, { opacity: 1 }], RISE + 420, 420, 'ease-out');
    // what they saved comes up from behind the ticket
    const up = RISE + 780, flip = up + 820;
    A('.ed', [Y(EDGE + 48), Y(EDGE)], up, 900, GLIDE);
    A('.el', [Y(48), Y(0)], up, 900, GLIDE);
    ph.querySelectorAll('.co>i').forEach((e, k) => running.push(e.animate([move('none'), Y(-90)], { delay: up + k * 70, duration: 760 + k * 70, easing: ROLL, fill: 'both' })));
    // then the tag turns over
    A('.pp', [move('perspective(900px) rotateY(0deg)'), move('perspective(900px) rotateY(180deg)')], flip, 1150, TURN);
    ['.s1', '.s2'].forEach((s, n) => A(s, [fade('none', 1), { ...fade('translateY(-2.4px)', .35), offset: .5 }, fade('none', 1)], flip + 1150 + n * 420, 3600, 'ease-in-out'));
    if (calm) running.forEach(a => a.finish());
    ph.querySelector('.x').onclick = ph.querySelector('.vb').onclick = leave;
    root.classList.add('y');
  };
  const stop = () => { root.classList.remove('y'); setTimeout(() => { if (root.classList.contains('y')) return; running.forEach(a => a.cancel()); running = []; root.innerHTML = ''; }, 320); };
  const size = () => { const w = root.clientWidth, h = root.clientHeight; if (!w) return; root.style.setProperty('--k', (w / 390).toFixed(4)); root.style.setProperty('--h', Math.round(h / (w / 390)) + 'px'); };
  addEventListener('resize', size);
  return { play, stop, get running() { return running; } };
}
