// before anything paints: Vantage's colours. in its window it tells us them; in a tab of our own we work them out from the
// theme it keeps in this browser. the public page wears what the ship's visitor page does. never had a Vantage here? cyan
(() => {
  const el = document.documentElement, framed = parent !== window, read = (k) => { try { return JSON.parse(localStorage.getItem(k)); } catch { return null; } };
  el.classList.toggle('framed', framed);
  const lum = (c) => c.map((x) => (x /= 255) <= .03928 ? x / 12.92 : ((x + .055) / 1.055) ** 2.4).reduce((n, x, i) => n + x * [.2126, .7152, .0722][i], 0);
  const pale = (c, k) => { let i = 0; while (i++ < 60 && .84 / (lum(c) + .05) < 4.9) c = c.map((x) => x * k); return c.map(Math.round); }; // dark enough to read on a pale page
  const ink = (rgb) => { const lo = Math.min(...rgb), hi = Math.max(...rgb, 1), cut = lo * Math.min(1, (hi - lo) / hi * 2); return pale(rgb.map((x) => (x - cut) * hi / (hi - cut || 1)), .95); };
  function vantage() {
    const p = read('vantage-layout')?.prefs; if (!p) return null;
    return dress((p.wall === 'shuffle' && p.wallTint !== false && read('vantage-wall')?.tint) || p.accent || '#8be9fd', !!p.light, { square: 0, round: 1.7 }[p.corners] ?? 1, ink);
  }
  const plain = () => dress('#8be9fd', matchMedia('(prefers-color-scheme: light)').matches, 1, ink), visitor = (f) => f && dress(f.accent, !!f.light, 1, (c) => pale(c, .94));
  function dress(accent, light, rk, dark) {
    const m = /^#([\da-f]{2})([\da-f]{2})([\da-f]{2})$/i.exec(accent); if (!m) return null;
    const raw = m.slice(1).map((x) => parseInt(x, 16)), c = light ? dark(raw) : raw, [r, g, b] = c.map((x) => x / 255), hi = Math.max(r, g, b), d = hi - Math.min(r, g, b), l = hi - d / 2;
    const hue = 60 * (!d ? 0 : hi === r ? ((g - b) / d + 6) % 6 : hi === g ? (b - r) / d + 2 : (r - g) / d + 4), sat = d ? d / (1 - Math.abs(2 * l - 1)) * 28 : 0, grey = (min, k, at) => `hsl(${hue} ${Math.max(min, sat * k)}% ${at}%)`;
    return { light, vars: { '--acc': `rgb(${c})`, '--acc-rgb': c.join(', '), '--text2': grey(10, .8, light ? 30 : 67), '--dim': grey(12, 1, light ? 38 : 48), '--faint': grey(12, 1, light ? 47 : 30), '--rk': rk } };
  }
  const wear = window.wear = (look) => {
    el.classList.toggle('van', !!look); el.classList.toggle('light', look ? !!look.light : matchMedia('(prefers-color-scheme: light)').matches);
    if (!look) el.removeAttribute('style');
    for (const k in look?.vars) if (/^--[a-z0-9-]+$/.test(k)) el.style.setProperty(k, look.vars[k]);
    document.querySelector('meta[name=theme-color]').content = getComputedStyle(el).getPropertyValue('--bg').trim() || '#000';
  };
  if (/^\/colony(\/|$)/.test(location.pathname)) {
    let told = false; addEventListener('message', (e) => { if (e.source === parent && framed && e.data?.vantage === 'theme') told = true; }); // in the owner's own Vantage: that knows best
    const put = () => wear(visitor(read('colony.front')) || vantage() || plain()); put();
    fetch('/apps/vantage/front.json').then((r) => (r.ok && !r.redirected ? r.json() : null)).then((f) => { try { visitor(f) ? localStorage.setItem('colony.front', JSON.stringify({ accent: f.accent, light: !!f.light })) : localStorage.removeItem('colony.front'); } catch {} if (!told) wear(visitor(f) || vantage() || plain()); }).catch(() => {});
    matchMedia('(prefers-color-scheme: light)').addEventListener('change', () => { if (!told) put(); }); return;
  }
  wear((framed && read('colony.look')) || vantage() || plain());
  if (!framed) { addEventListener('storage', (e) => { if (/^vantage-(layout|wall)$/.test(e.key)) wear(vantage() || plain()); }); matchMedia('(prefers-color-scheme: light)').addEventListener('change', () => wear(vantage() || plain())); }
})();
