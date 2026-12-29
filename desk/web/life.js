// what moves on the board, and why. nothing here is only for show: motes are the day's income on its way home, sparks are
// borders two rivals share, frost is a colony near 0K, and so on. most of it is a function of the time, so it costs no memory
import { near, dist, hubs, friends, alive, at, C, land } from './engine.js';
const TAU = Math.PI * 2, R3 = Math.sqrt(3), rnd = (n) => { const x = Math.sin(n * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); }, clamp = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x)), out = (u) => 1 - (1 - u) ** 3, mid = (u) => (u < .5 ? 2 * u * u : 1 - (2 - 2 * u) ** 2 / 2);
export function life({ g, X, Y, c, path, pos, view, hue, corners, sides, tag, ink, size }) {
  let S = null, me = '', flows = [], ties = [], rim = {}, fronts = [], homes = [], parts = [], rings = [], words = [], sprites = {}, shake = 0;
  const stars = [...Array(190)].map((_, i) => [rnd(i), rnd(i + .3), .15 + rnd(i + .6) * .5, rnd(i + .9)]);
  // a soft dot of light, made once for each colour
  const dot = (col, soft) => { const key = c(col, 1) + (soft ? 's' : ''); if (sprites[key]) return sprites[key]; const e = document.createElement('canvas'), q = e.getContext('2d'); e.width = e.height = 32; const r = q.createRadialGradient(16, 16, 0, 16, 16, 16); r.addColorStop(0, soft || ink().light ? c(col, soft ? .8 : 1) : 'rgba(255,255,255,1)'); r.addColorStop(soft ? .5 : .25, c(col, soft ? .45 : .9)); r.addColorStop(1, c(col, 0)); q.fillStyle = r; q.fillRect(0, 0, 32, 32); return (sprites[key] = e); };
  const glow = (x, y, r, col, a, soft) => { if (a <= 0) return; g.globalAlpha = a; g.drawImage(dot(col, soft), x - r, y - r, r * 2, r * 2); g.globalAlpha = 1; };
  const bend = (a, b, u, k = .16) => { const [x, y] = a, [e, f] = b, mx = (x + e) / 2 - (f - y) * k, my = (y + f) / 2 + (e - x) * k, w = 1 - u; return [w * w * x + 2 * w * u * mx + u * u * e, w * w * y + 2 * w * u * my + u * u * f]; };
  const on = (x, y, m = 40) => x > -m && y > -m && x < size().W + m && y < size().H + m;

  // worked out again only when the world changes
  function learn(world, who) {
    S = world; me = who; flows = []; ties = []; rim = {}; fronts = []; homes = []; sprites = {};
    for (const p of alive(S)) { const P = S.P[p], H = hubs(S, p), h0 = pos(P.home); homes.push({ p, k: P.home, P, at: h0 }); for (const k of H) if (k !== P.home) flows.push([pos(k), h0, 'hub', p, +k]);
      if (P.to && S.P[P.to] && !S.P[P.to].dead) ties.push([h0, pos(S.P[P.to].home), p, P.to]); }
    const hubOf = {}; for (const h of homes) hubOf[h.p] = hubs(S, h.p);
    for (const k in S.hex) { const h = S.hex[k]; if (!h.o || !hubOf[h.o]) continue; const [e, d] = C.land[h.t] || [0, 0]; if (!h.hub && (e > 1 || d)) { const to = hubOf[h.o].filter((x) => dist(x, k) <= 2).sort((a, b) => dist(a, k) - dist(b, k))[0]; if (to) { if (e) flows.push([pos(k), pos(to), 'e', h.o, +k]); if (d) flows.push([pos(k), pos(to), 'd', h.o, +k + .5]); } }
      const N = near(k); for (let i = 0; i < 6; i++) { const o = S.hex[N[i]]?.o; if (o === h.o) continue; const [x, y] = pos(k), [a, b] = sides[i], seg = [x + corners[a][0] * .93, y + corners[a][1] * .93, x + corners[b][0] * .93, y + corners[b][1] * .93]; (rim[h.o] ||= []).push(seg); if (o && k < N[i] && !friends(S, o, h.o)) fronts.push([seg, h.o, o]); } }
  }

  /* ---------- behind the land ---------- */
  function sky(s) {
    const { W, H } = size(), v = view(), t = ink().light ? .35 : .8; g.fillStyle = c('t', 1); for (const [a, b, z, w] of stars) { const x = (((a * W * 1.3 - v.x * v.z * z * .35) % (W + 20)) + W + 20) % (W + 20) - 10, y = (((b * H * 1.3 - v.y * v.z * z * .35) % (H + 20)) + H + 20) % (H + 20) - 10; g.globalAlpha = t * z * (.55 + .45 * Math.sin(s * (.5 + w) + w * 40)); const r = z > .5 ? 1.7 : 1.1; g.fillRect(x, y, r, r); } g.globalAlpha = 1;
    const n = Math.floor(s / 7), u = (s - n * 7) / .9; if (s && u < 1) { const x = rnd(n) * W, y = rnd(n + .5) * H * .6, w = .5 + rnd(n + .2) * .5, x2 = x + u * 260, y2 = y + u * 260 * w, q = g.createLinearGradient(x2 - 90, y2 - 90 * w, x2, y2); q.addColorStop(0, c('acc', 0)); q.addColorStop(1, c('t', .7 * (1 - u))); g.strokeStyle = q; g.lineWidth = 1.4; g.beginPath(); g.moveTo(x2 - 90, y2 - 90 * w); g.lineTo(x2, y2); g.stroke(); }
  }
  /* ---------- on the land ---------- */
  function ground(s, z, lit, fast) {
    if (!S) return; const far = z < 17; if (!ink().light) g.globalCompositeOperation = 'lighter';
    // what the land gives, on its way home; what's sent up to a sponsor, and what comes back
    for (const [a, b, what, p, seed] of flows) { if (far && what !== 'hub' && seed % 3) continue; const T = what === 'hub' ? 3.2 : 5.5, u = (s / T + rnd(seed)) % 1, go = what === 'hub' ? 1 : .55; if (u > go) continue; const w = u / go, [x, y] = bend(a, b, mid(w), .12), sx = X(x), sy = Y(y); if (!on(sx, sy)) continue; const col = what === 'hub' ? hue(p) : what, f = Math.sin(w * Math.PI), [x0, y0] = bend(a, b, mid(Math.max(0, w - .09)), .12); glow(sx, sy, z * (what === 'hub' ? .15 : .13), col, .95 * f); glow(X(x0), Y(y0), z * .09, col, .5 * f); }
    for (const [a, b, p, q] of ties) { const show = lit === p || lit === q; g.beginPath(); for (let i = 0; i <= 16; i++) { const [x, y] = bend(a, b, i / 16, .1); g.lineTo(X(x), Y(y)); } g.lineWidth = show ? 2 : 1; g.strokeStyle = c(hue(q), show ? .6 : .16); g.stroke(); for (let i = 0; i < 3; i++) { const u = (s / 4.5 + i / 3 + rnd(p.length + a[0])) % 1, [x, y] = bend(a, b, u, .1), [e, f] = bend(a, b, 1 - (u + .17) % 1, .1); glow(X(x), Y(y), z * .13, 'e', (show ? 1 : .6) * Math.sin(u * Math.PI)); glow(X(e), Y(f), z * .1, 'd', (show ? .9 : .5) * Math.sin(u * Math.PI)); } }
    // a light goes round your borders, and round whoever's you're pointing at
    for (const p of new Set([me, lit])) { const h = homes.find((x) => x.p === p); if (!h || !rim[p]) continue; const [hx, hy] = h.at; g.lineCap = 'round'; for (const [a, b, e, f] of rim[p]) { const w = Math.atan2((b + f) / 2 - hy, (a + e) / 2 - hx) - s * .7, m = Math.max(0, Math.cos(w)) ** 14 + (Math.max(0, Math.cos(w + Math.PI))) ** 14 * .6; if (m < .03 && p !== lit) continue; g.beginPath(); g.moveTo(X(a), Y(b)); g.lineTo(X(e), Y(f)); g.lineWidth = Math.max(2, z * .1); g.strokeStyle = c('t', clamp(m * .85 + (p === lit ? .12 : 0))); g.stroke(); } g.lineCap = 'butt'; }
    // rivals who share a border strike sparks off it
    if (fronts.length && s) { const rate = clamp(fronts.length / 14, 2, 9); for (let i = 0; i < rate; i++) { const slot = s * 1.4 + i * .37, n = Math.floor(slot), u = slot - n; if (u > .45) continue; const [seg, p, q] = fronts[Math.floor(rnd(n * 7 + i * 131) * fronts.length)], m = rnd(n + i * 17), x = X(seg[0] + (seg[2] - seg[0]) * m), y = Y(seg[1] + (seg[3] - seg[1]) * m); if (!on(x, y)) continue; const w = u / .45; glow(x, y, z * .34 * (1 - w), 't', .9 * (1 - w)); for (let j = 0; j < 5; j++) { const r = rnd(n + j * 3.3 + i) * TAU, l = z * .5 * out(w) * (.5 + rnd(j + n)); glow(x + Math.cos(r) * l, y + Math.sin(r) * l, z * .06, j % 2 ? hue(p) : hue(q), 1 - w); } } }
    // homes: they breathe; a new one is under glass; near 0K it freezes; one that's been hit burns
    for (const { p, P, at: [hx, hy] } of homes) { const x = X(hx), y = Y(hy); if (!on(x, y, z * 2)) continue; const ph = rnd(hx * 9 + hy); glow(x, y, z * (1.5 + .2 * Math.sin(s * 1.3 + ph * 9)), hue(p), .26 + .08 * Math.sin(s * 1.3 + ph * 9) + (fast ? .3 * fast : 0), true);
      if (P.k < 140 && !far) { const a = clamp((140 - P.k) / 140), r = z * (.8 + .1 * a); g.strokeStyle = c(ink().light ? 'd' : 't', .25 + .6 * a); g.lineWidth = Math.max(1, z * .03); g.beginPath(); for (let i = 0; i < 6; i++) { const w = i * TAU / 6 + s * .1, cx = Math.cos(w), cy = Math.sin(w), r2 = r + z * .34 * a; g.moveTo(x + cx * r, y + cy * r); g.lineTo(x + cx * r2, y + cy * r2); for (const e of [-1, 1]) { g.moveTo(x + cx * (r + z * .12 * a), y + cy * (r + z * .12 * a)); g.lineTo(x + Math.cos(w + e * .16) * (r + z * .24 * a), y + Math.sin(w + e * .16) * (r + z * .24 * a)); } } g.stroke(); for (let i = 0; i < 5; i++) { const u = (s * .22 + i / 5 + ph) % 1, w = i * 2.4 + ph * 9; glow(x + Math.cos(w) * z * (.5 + u * .8), y + Math.sin(w) * z * (.5 + u * .8) + u * z * .2, z * .05, 't', a * (1 - u)); } }
      if (P.hull < S.cfg.siege) for (let i = 0; i < 7; i++) { const u = (s * .55 + i / 7 + ph) % 1, w = rnd(i + ph) * 2 - 1; glow(x + w * z * .55 + Math.sin(s * 2 + i) * z * .08, y - u * z * 1.25 + z * .2, z * .11 * (1 - u) + 1, i % 3 ? 'bad' : 'e', (1 - u) * .95); } }
    g.globalCompositeOperation = 'source-over';
    for (const { p, P, at: [hx, hy] } of homes) if (P.shield > S.day && P.hull === S.cfg.siege) { const x = X(hx), y = Y(hy); if (!on(x, y, z * 2)) continue; g.lineWidth = 1; for (let i = 0; i < 3; i++) { const u = (s * .22 + i / 3) % 1; path(g, x, y, z * (1.05 + u * .75)); g.strokeStyle = c(hue(p), .4 * Math.sin(u * Math.PI)); g.stroke(); } }
  }
  // a fleet flies round where it's kept: more ships, more of them to see
  function fleet(x, y, n, col, r, z, s, seed) {
    if (z < 17) return; const m = clamp(Math.ceil(Math.sqrt(n) * .8), 1, 9); for (let i = 0; i < m; i++) { const w = s * (.55 - .02 * m) + i * TAU / m + rnd(seed) * TAU, q = r * (1 + .09 * Math.sin(s * 1.7 + i * 2)), a = x + Math.cos(w) * q, b = y + Math.sin(w) * q * .86; g.save(); g.translate(a, b); g.rotate(w + Math.PI / 2 + .1); g.beginPath(); g.moveTo(z * .115, 0); g.lineTo(-z * .08, z * .07); g.lineTo(-z * .04, 0); g.lineTo(-z * .08, -z * .07); g.closePath(); g.fillStyle = c(col, 1); g.fill(); g.restore(); if (s) glow(x + Math.cos(w - .16) * q, y + Math.sin(w - .16) * q * .86, z * .07, col, .55); }
  }
  // a camp of comets: they circle, and lean towards what they'd raid
  function camp(k, m, x, y, z, s) { for (let i = 0; i < clamp(Math.ceil(m / 7), 2, 6); i++) { const w = -s * (1.5 + i * .13) + i * 2.1 + rnd(+k) * 6, r = z * (.5 + .12 * Math.sin(s + i)); for (let j = 0; j < 6; j++) glow(x + Math.cos(w + j * .14) * r, y + Math.sin(w + j * .14) * r * .75, z * (.1 - j * .013), j ? 'bad' : 'e', .95 - j * .15); } }

  /* ---------- things that happen ---------- */
  const spray = (k, col, n, speed = 1, o = {}) => { const [x, y] = Array.isArray(k) ? k : pos(k), t = performance.now(); for (let i = 0; i < n && parts.length < 500; i++) { const w = Math.random() * TAU, v = speed * (.35 + Math.random()); parts.push({ x, y, vx: Math.cos(w) * v, vy: Math.sin(w) * v, t: t + (o.wait || 0) + Math.random() * 60, ms: (o.ms || 650) * (.6 + Math.random() * .7), col, r: (o.r || .09) * (.6 + Math.random() * .8), pull: o.pull }); } };
  const ring = (k, col, to = 1.6, o = {}) => rings.push({ at: pos(k), col, to, from: o.from ?? .6, t: performance.now() + (o.wait || 0), ms: o.ms || 620, hex: o.hex, w: o.w || .12 });
  const say = (k, text, col, wait = 0) => words.push({ at: pos(k), text, col, t: performance.now() + wait, ms: 1100 });
  function air(t, z) {
    if (shake > .2) shake *= .88; else shake = 0; if (!ink().light) g.globalCompositeOperation = 'lighter';
    parts = parts.filter((p) => t < p.t + p.ms); for (const p of parts) { if (t < p.t) continue; const u = (t - p.t) / p.ms, e = p.pull ? 1 - mid(u) : out(u); glow(X(p.x + p.vx * e), Y(p.y + p.vy * e), z * p.r * (1.2 - u * .7), p.col, p.pull ? Math.sin(u * Math.PI) : 1 - u * u); }
    rings = rings.filter((p) => t < p.t + p.ms); for (const p of rings) { if (t < p.t) continue; const u = (t - p.t) / p.ms, r = z * (p.from + (p.to - p.from) * out(u)), [x, y] = p.at; if (p.hex) path(g, X(x), Y(y), r); else { g.beginPath(); g.arc(X(x), Y(y), Math.max(0, r), 0, TAU); } g.lineWidth = Math.max(.5, z * p.w * (1 - u)); g.strokeStyle = c(p.col, 1 - u); g.stroke(); }
    g.globalCompositeOperation = 'source-over'; words = words.filter((p) => t < p.t + p.ms); for (const p of words) { if (t < p.t) continue; const u = (t - p.t) / p.ms; g.globalAlpha = u > .6 ? (1 - u) / .4 : 1; tag(X(p.at[0]), Y(p.at[1]) - z * (.75 + out(u) * .8), p.text, p.col, z * 1.15); g.globalAlpha = 1; }
  }
  return { learn, sky, ground, fleet, camp, air, spray, ring, say, glow, bend, jolt: (n) => { shake = Math.max(shake, n); }, shake: () => shake, busy: () => parts.length + rings.length + words.length > 0, homes: () => homes, redye() { sprites = {}; }, out, mid, rnd, clamp };
}
