// Makes this Mac's Figma redraw every Open Sauce One text, and switches any Figtree, Inter or Roboto text that was missed.
// Keeps sizes, weights, colours and links. The pages with screens from other apps are left alone.
const FROM = ['Figtree', 'Inter', 'Roboto'];
const TO = 'Open Sauce One', TEMP = 'Inter';
const STYLE = { 'Semi Bold': 'SemiBold', 'Extra Bold': 'ExtraBold' };
const PAGES = ['5:86', '5:84', '9068:12574', '9231:195'];
const fix = s => STYLE[s] || s;

async function main() {
  if (!(await figma.getNodeByIdAsync('9652:20'))) { figma.closePlugin('Open the Bookform file first.'); return; }
  const have = (await figma.listAvailableFontsAsync()).filter(f => f.fontName.family === TO).map(f => f.fontName.style);
  if (!have.includes('SemiBold')) { figma.closePlugin('Figma cannot see Open Sauce One yet. Quit Figma, open it again, then run this.'); return; }
  await Promise.all(have.map(style => figma.loadFontAsync({ family: TO, style })));
  const temp = { family: TEMP, style: 'Regular' };
  await figma.loadFontAsync(temp);

  for (const s of await figma.getLocalTextStylesAsync()) {
    if (s.fontName.family !== TO && !FROM.includes(s.fontName.family)) continue;
    const to = { family: TO, style: fix(s.fontName.style) };
    s.fontName = temp; s.fontName = to;
  }
  let n = 0, skipped = 0;
  for (const id of PAGES) {
    const page = await figma.getNodeByIdAsync(id);
    if (!page) continue;
    await page.loadAsync();
    for (const t of page.findAllWithCriteria({ types: ['TEXT'] })) {
      if (!t.characters.length || t.id.startsWith('I')) continue;
      try {
        for (const g of t.getStyledTextSegments(['fontName', 'textStyleId'])) {
          if (g.textStyleId || (g.fontName.family !== TO && !FROM.includes(g.fontName.family))) continue;
          const to = { family: TO, style: fix(g.fontName.style) };
          t.setRangeFontName(g.start, g.end, temp); t.setRangeFontName(g.start, g.end, to); n++;
        }
      } catch (e) { skipped++; }
    }
    figma.notify(page.name + ' done', { timeout: 1200 });
    await new Promise(r => setTimeout(r, 30));
  }
  figma.commitUndo();
  figma.closePlugin('Done. Everything is drawn in Open Sauce One' + (skipped ? ', ' + skipped + ' texts skipped.' : '.'));
}
main().catch(e => figma.closePlugin('Stopped: ' + e));
