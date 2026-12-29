// %colony's rules. whole numbers only, and nothing random but `roll`, so lib/colony.hoon can match it exactly.
// a world is a seed, how many days it can last, who joined when, and each day's orders. everyone's orders happen together, at midnight.
export const C = {
  start: 420, shield: 3, cycles: 5, bank: 10, reach: 3, hold: 3, base: 2, wide: 140, court: 34,
  minR: 7, apart: 5, idle: 5,
  land: { plain: [1, 0], vein: [3, 0], array: [0, 3], ridge: [1, 1], galaxy: [4, 4], dark: [0, 0] }, // [energy, data] a day
  claim: (n) => 5 + (n >> 1), moon: (m) => 40 + 25 * m, grow: (hub, l) => (hub === 'home' ? 45 : 35) * l, ship: 3, most: { home: 5, moon: 3 },
  upkeep: (n, ships) => Math.floor(n * n / 70) + Math.floor(ships * ships / 900) + (ships >> 2), cost: (k) => 2 + Math.floor((420 - k) / C.steep), steep: 80,
  wall: (hub, l) => (hub === 'home' ? 12 * l : hub === 'moon' ? 10 * l : 1), muster: (l) => 8 + 6 * l,
};
// what a host can set, and every world keeps its own. size: hexes for each colony. rivals: how many the host may add. meek: they don't outgrow the players.
// purse and first: energy and cycles to begin with. siege: nights to take a home. quorum: the fewest votes that win the senate. ways: of winning before the last day.
// earn: percent of energy land and hubs give. a short game earns faster, so that it gets as far
export const earning = (len) => Math.min(200, Math.max(100, Math.floor(3000 / len)));
export const CFG = { earn: 0, size: 34, rivals: 4, meek: true, purse: 160, first: 10, siege: 2, quorum: 4, ways: ['freeze', 'network', 'senate'] };
// each 70 kelvins, a vane: one of two
export const VANES = [[350, 'behn', 'ames'], [280, 'clay', 'gall'], [210, 'eyre', 'dill'], [140, 'iris', 'jael'], [70, 'khan', 'lick']];
// behn: a cycle more a day. ames: ships go one further. clay: a fifth more energy. gall: a fifth more data. eyre: walls half as strong again.
// dill: ships cost 2. iris: claims cost half. jael: sponsored ships count double in the senate. khan: ships hit a fifth harder. lick: home heals every day

export const mix = (a, b) => { let h = (Math.imul(a ^ 0x9e3779b9, 0x85ebca6b) ^ Math.imul(b + 0x7f4a7c15, 0xc2b2ae35)) >>> 0; h = Math.imul(h ^ (h >>> 15), 0x2c1b3c6d) >>> 0; h = Math.imul(h ^ (h >>> 12), 0x297a2d39) >>> 0; return (h ^ (h >>> 15)) >>> 0; };
export const key = (q, r) => String((q + 500) * 1000 + r + 500), at = (k) => [Math.floor(k / 1000) - 500, k % 1000 - 500];
export const dist = (a, b) => { const [q, r] = at(a), [x, y] = at(b), d = q - x, e = r - y; return Math.max(Math.abs(d), Math.abs(e), Math.abs(d + e)); };
const DIRS = [[1, 0], [1, -1], [0, -1], [-1, 0], [-1, 1], [0, 1]];
const nearMemo = new Map(); export const near = (k) => { let n = nearMemo.get(k); if (!n) { const [q, r] = at(k); nearMemo.set(k, n = DIRS.map(([a, b]) => key(q + a, r + b))); } return n; };
export const isqrt = (n) => { let x = Math.floor(Math.sqrt(n)); while (x * x > n) x--; while ((x + 1) * (x + 1) <= n) x++; return x; };
const roll = (S, a, b, n) => mix(mix(S.seed, a), b) % n;

function ring(S, d) { // the land d from the middle
  for (let q = -d; q <= d; q++) for (let r = -d; r <= d; r++) { if (Math.max(Math.abs(q), Math.abs(r), Math.abs(q + r)) !== d) continue;
    const x = roll(S, q + 500, r + 500, 100); S.hex[key(q, r)] = { t: x < 48 ? 'plain' : x < 63 ? 'vein' : x < 78 ? 'array' : x < 88 ? 'ridge' : x < 90 ? 'galaxy' : 'dark', o: null, hub: null, l: 0 }; } }
export function begin(seed, players, len = 30, cfg = {}) {
  const S = { seed, day: 0, len, cfg: { ...CFG, ...cfg }, R: 0, hex: {}, fl: {}, P: {}, comets: {}, sites: {}, moves: [], hold: {}, won: null, news: [], pacts: {}, offers: {}, gave: {} };
  S.cfg.earn ||= earning(len); S.R = C.minR;
  for (let d = 0; d <= S.R; d++) ring(S, d);
  for (const p of players) join(S, p); return S;
}
export const alive = (S) => Object.keys(S.P).filter((p) => !S.P[p].dead);
export const mine = (S, p) => Object.keys(S.hex).filter((k) => S.hex[k].o === p);
export const hubs = (S, p) => mine(S, p).filter((k) => S.hex[k].hub);
export const ships = (S, p) => Object.values(S.fl).reduce((n, f) => n + (f[p] || 0), 0);
const has = (S, p, v) => S.P[p]?.vanes.includes(v);

// colonies the host plays, so a small world isn't an empty one. they can't win, and make way as people come
export const RIVALS = ['dyr-fampun', 'del-pocwyl', 'bes-rabpyx', 'sem-finryt', 'wyx-lossyl', 'ter-hidtul'].map((x) => '~rilzod-dozzod-dozzod-dozzod--dozzod-dozzod-doz' + x);
export const rival = (p) => RIVALS.includes(p);
export const people = (S) => alive(S).filter((p) => !rival(p));
export function withdraw(S, p) { for (const k of mine(S, p)) Object.assign(S.hex[k], { o: null, hub: null, l: 0 }); for (const k of Object.keys(S.fl)) { delete S.fl[k][p]; if (!Object.keys(S.fl[k]).length) delete S.fl[k]; } delete S.P[p]; }
export function fill(S) { for (const p of RIVALS.slice(0, S.cfg.rivals)) if (alive(S).length < 6 && !S.P[p]) join(S, p); return S; }
// a place with room round it. no room: the world gets bigger
export function join(S, p) {
  if (!rival(p) && alive(S).length >= 6) { const r = alive(S).filter(rival).sort((a, b) => score(S, a) - score(S, b) || (a < b ? -1 : 1))[0]; if (r) withdraw(S, r); }
  while (3 * S.R * (S.R + 1) + 1 < S.cfg.size * (alive(S).length + 1)) ring(S, ++S.R);
  const homes = Object.values(S.P).filter((x) => !x.dead).map((x) => x.home);
  let best = null, bs = -1;
  for (let tries = 0; !best && tries < 6; tries++) {
    for (const k of Object.keys(S.hex).sort()) { const h = S.hex[k]; if (h.o || h.t === 'dark' || S.comets[k] || S.fl[k]) continue; const N = near(k); if (N.some((n) => !S.hex[n] || S.hex[n].o) || N.filter((n) => S.hex[n].t !== 'dark').length < 4) continue;
      const d = homes.length ? Math.min(...homes.map((x) => dist(x, k))) : 9; if (d < C.apart) continue; const s = Math.min(d, 7) * 1000 + roll(S, S.day + 77, +k, 1000); if (s > bs) { bs = s; best = k; } }
    if (!best) { S.R++; ring(S, S.R); }
  }
  const live = alive(S), avg = live.length ? Math.floor(live.reduce((n, x) => n + S.P[x].k, 0) / live.length) : C.start, d = S.day;
  S.P[p] = { home: best, e: S.cfg.purse + 35 * d, k: d ? Math.min(C.start, avg + 5) : C.start, prog: 0, cyc: S.cfg.first, hull: S.cfg.siege, born: d, shield: d + C.shield, vanes: [], to: null, last: d, dead: 0 };
  Object.assign(S.hex[best], { o: p, hub: 'home', l: 1 + Math.floor(d / 10), t: 'plain' });
  // someone who comes late gets land like someone who has been here a while
  const want = 6 + d; let edge = [best], got = 0; while (edge.length && got < want) { const next = []; for (const k of edge) for (const n of near(k)) { const h = S.hex[n]; if (h && !h.o && h.t !== 'dark' && !S.comets[n] && !S.fl[n] && got < want) { h.o = p; got++; next.push(n); } } edge = next; }
  S.fl[best] = { ...S.fl[best], [p]: 10 + 2 * d };
}
// who won't fight whom: a sponsor, and everyone under them
export const lord = (S, p) => { const t = S.P[p]?.to; return t && S.P[t] && !S.P[t].dead ? t : p; };
export const friends = (S, a, b) => a === b || lord(S, a) === lord(S, b);
export const under = (S, p) => alive(S).filter((x) => x !== p && S.P[x].to === p);
// a pact: neither attacks the other's land. 'a b' in order, until that day. 'a a' is somebody who broke one, whom nobody trusts
const pair = (a, b) => (a < b ? `${a} ${b}` : `${b} ${a}`);
export const pact = (S, a, b) => a !== b && (S.pacts[pair(a, b)] || 0) > S.day, loose = (S, p) => (S.pacts[`${p} ${p}`] || 0) > S.day;
export const pacts = (S, p) => Object.keys(S.pacts).map((x) => x.split(' ')).filter(([a, b]) => a !== b && (a === p || b === p) && pact(S, a, b)).map(([a, b]) => (a === p ? b : a));
export function yields(S, p) {
  const H = hubs(S, p); let e = 0, d = 0;
  for (const k of mine(S, p)) { const h = S.hex[k]; if (h.hub === 'home') { e += 10 + 6 * h.l; d += 4 + 4 * h.l; continue; } if (h.hub) { e += 2 + 3 * h.l; d += 1 + 2 * h.l; } if (H.some((x) => dist(x, k) <= 2)) { e += C.land[h.t][0]; d += C.land[h.t][1]; } }
  if (has(S, p, 'clay')) e += Math.floor(e / 5); if (has(S, p, 'gall')) d += Math.floor(d / 5);
  e = Math.floor(e * S.cfg.earn / 100);
  return [e, d];
}
// one order. false if it can't be done
export function order(S, p, o, moves) {
  const P = S.P[p]; if (!P) return false; if (P.dead) return o.a === 'haunt' && prey(S, o.k, S.day); const h = S.hex[o.k];
  if (o.a === 'back') { if (o.to && (!S.P[o.to] || rival(o.to) || S.P[o.to].dead || o.to === p || S.P[o.to].to || under(S, p).length)) return false; P.to = o.to || null; return true; } // costs nothing
  if (o.a === 'vane') { if (!due(S, p)?.includes(o.v)) return false; P.vanes.push(o.v); return true; }
  if (o.a === 'pact') { const t = S.P[o.to], x = pair(p, o.to), left = (S.pacts[x] || 0) - S.day; if (!t || t.dead || rival(p) || rival(o.to) || friends(S, p, o.to) || loose(S, p) || loose(S, o.to) || left > 3 || left < 1 && (pacts(S, p).length > 2 || pacts(S, o.to).length > 2)) return false;
    if (S.offers[`${o.to} ${p}`]) { delete S.offers[`${o.to} ${p}`]; delete S.offers[`${p} ${o.to}`]; S.pacts[x] = S.day + 8; S.news.push([S.day, 'pact', p, o.to]); } else S.offers[`${p} ${o.to}`] = S.day + 4; return true; }
  if (o.a === 'break') { const x = pair(p, o.to); if (p === o.to || (S.pacts[x] || 0) < S.day + 2) return false; S.pacts[x] = S.day + 1; S.pacts[`${p} ${p}`] = S.day + 8; S.news.push([S.day, 'broke', p, o.to]); return true; } // it holds for one more night
  if (o.a === 'gift') { const t = S.P[o.to], f = S.fl[P.home] || {}; if (P.cyc < 1 || !t || t.dead || p === o.to || rival(p) || rival(o.to) || S.day < P.born + 3 || S.gave[p] || Object.values(S.gave).includes(o.to)) return false; // one a night, given or got
    const n = Math.min(o.n | 0, (o.w === 'e' ? P.e : f[p] || 0) >> 2), got = n - Math.floor((n + 4) / 5); if (got < 1) return false; // a fifth is lost on the way
    if (o.w === 'e') { P.e -= n; t.e += got; } else { f[p] -= n; (S.fl[t.home] ||= {})[o.to] = (S.fl[t.home][o.to] || 0) + got; } S.gave[p] = o.to; S.news.push([S.day, o.w === 'e' ? 'gift' : 'crew', o.to, p, got]); P.cyc--; P.last = S.day; return true; }
  if (P.cyc < 1 || !h) return false;
  if (o.a === 'claim') { const n = mine(S, p).length, c = has(S, p, 'iris') ? C.claim(n) >> 1 : C.claim(n); if (h.o || h.t === 'dark' || S.comets[o.k] || P.e < c || !near(o.k).some((x) => S.hex[x]?.o === p) || Object.keys(S.fl[o.k] || {}).some((x) => !friends(S, x, p))) return false; P.e -= c; h.o = p; }
  else if (o.a === 'moon') { const H = hubs(S, p), c = C.moon(H.length - 1); if (h.o !== p || h.hub || P.e < c || H.some((x) => dist(x, o.k) < 3)) return false; P.e -= c; h.hub = 'moon'; h.l = 1; }
  else if (o.a === 'grow') { if (h.o !== p || !h.hub || h.l >= C.most[h.hub] || P.e < C.grow(h.hub, h.l)) return false; P.e -= C.grow(h.hub, h.l); h.l++; }
  else if (o.a === 'muster') { const c = has(S, p, 'dill') ? 2 : C.ship, n = Math.min(o.n | 0, C.muster(h.l), Math.floor(P.e / c)); if (h.o !== p || !h.hub || n < 1) return false; P.e -= n * c; (S.fl[o.k] ||= {})[p] = (S.fl[o.k][p] || 0) + n; }
  else if (o.a === 'send') { const t = S.hex[o.to], have = S.fl[o.k]?.[p] || 0, n = Math.min(o.n | 0, have); if (!t || t.t === 'dark' || n < 1 || o.to === o.k || dist(o.k, o.to) > C.reach + (has(S, p, 'ames') ? 1 : 0)) return false;
    if (t.o && !friends(S, t.o, p)) { if (S.P[t.o].shield > S.day || pact(S, p, t.o)) return false; P.shield = 0; } S.fl[o.k][p] -= n; if (!S.fl[o.k][p]) delete S.fl[o.k][p]; moves.push([p, o.k, o.to, n]); }
  else return false;
  P.cyc--; P.last = S.day; return true;
}
function kill(S, p, by) { const P = S.P[p]; P.dead = S.day; P.to = null; S.news.push([S.day, 'fell', p, by]); for (const x of alive(S)) if (S.P[x].to === p) S.P[x].to = null; for (const m of [S.pacts, S.offers]) for (const x in m) if (x.split(' ').includes(p)) delete m[x];
  for (const k of mine(S, p)) { const h = S.hex[k]; if (k === P.home) { h.o = by; h.hub = 'moon'; h.l = Math.min(3, h.l); } else if (h.hub || dist(k, P.home) > 1) { h.o = null; h.hub = null; h.l = 0; } else h.o = by; } for (const f of Object.values(S.fl)) delete f[p]; if (by) { S.P[by].e += P.e >> 1; } }

function battle(S, k) {
  const h = S.hex[k], f = S.fl[k], own = h.o, sides = {}; for (const p of Object.keys(f).sort()) (sides[lord(S, p)] ||= []).push(p);
  const all = [...new Set([...Object.keys(f), ...(own ? [own] : [])])]; if (all.every((a, i) => all.slice(i + 1).every((b) => friends(S, a, b) || pact(S, a, b)))) return;
  const L = own && lord(S, own); if (own) sides[L] ||= []; if (Object.keys(sides).length < 2) return;
  const power = Object.keys(sides).sort().map((s) => { let v = 0; for (const p of sides[s]) v += f[p] * (has(S, p, 'khan') ? 12 : 10); let wall = 0; if (s === L) { wall = 10 * C.wall(h.hub, h.l); if (has(S, own, 'eyre')) wall += wall >> 1; v += (h.t === 'ridge' ? v >> 2 : 0) + wall; } return { s, v, wall }; }).sort((a, b) => b.v - a.v || (a.s === L ? -1 : b.s === L ? 1 : a.s < b.s ? -1 : 1));
  let left = power[0].v; for (const x of power.slice(1)) left = isqrt(Math.max(0, left * left - x.v * x.v));
  const win = power[0]; for (const x of power.slice(1)) for (const p of sides[x.s]) delete f[p];
  // walls take the first of the losses, and stand again tomorrow
  const lost = win.v - left, ships = win.v - win.wall, keep = win.wall ? Math.max(0, ships - Math.max(0, lost - (win.wall >> 1))) : left; for (const p of sides[win.s]) { f[p] = Math.floor(f[p] * keep / Math.max(1, ships)); if (!f[p]) delete f[p]; }
  if (!own || win.s === L || !sides[win.s].some((p) => f[p])) return;
  const by = sides[win.s].filter((p) => f[p]).sort((a, b) => f[b] - f[a] || (a < b ? -1 : 1))[0];
  if (h.hub === 'home') { const P = S.P[own]; P.hull--; P.hit = S.day; S.news.push([S.day, 'siege', own, by, P.hull]); if (P.hull < 1) kill(S, own, by); return; }
  h.o = by; if (h.hub && (h.l -= 2) < 1) { h.hub = null; h.l = 0; } S.news.push([S.day, 'took', by, own, k]);
}
// comets: camps on empty land that grow, and raid whoever is nearest
function comets(S) {
  const live = alive(S), n = Object.keys(S.comets).length, land = Object.keys(S.hex).sort();
  if (S.day > 1 && n < Math.floor((live.length * 6 + 9) / 10) + 1) { const k = land[roll(S, S.day, 901, land.length)], h = S.hex[k]; if (!h.o && h.t !== 'dark' && !Object.keys(S.fl[k] || {}).length && !live.some((p) => dist(S.P[p].home, k) < 4)) S.comets[k] = 6 + S.day; }
  for (const k of Object.keys(S.comets).sort()) {
    const here = S.fl[k] || {}, ps = Object.keys(here).sort(), sum = ps.reduce((a, p) => a + here[p], 0);
    if (sum) { const m = S.comets[k]; if (sum > m) { const left = isqrt(sum * sum - m * m), top = ps.sort((a, b) => here[b] - here[a] || (a < b ? -1 : 1))[0]; for (const p of ps) { here[p] = Math.floor(here[p] * left / sum); if (!here[p]) delete here[p]; } delete S.comets[k]; S.P[top].e += 30 + 3 * S.day; S.news.push([S.day, 'comet', top, k]); } else { S.comets[k] = isqrt(m * m - sum * sum); if (!S.comets[k]) delete S.comets[k]; delete S.fl[k]; } continue; }
    S.comets[k] += 1 + Math.floor(S.day / 8); if (roll(S, S.day, +k, 4)) continue;
    const t = land.filter((x) => S.hex[x].o && S.hex[x].hub !== 'home' && S.P[S.hex[x].o].shield <= S.day && dist(x, k) <= 4).sort((a, b) => dist(a, k) - dist(b, k) || (a < b ? -1 : 1))[0]; if (!t) continue;
    const g = S.comets[k] >> 1, h = S.hex[t], F = S.fl[t] || {}, d = Object.values(F).reduce((a, b) => a + b, 0) + C.wall(h.hub, h.l); S.comets[k] -= g;
    if (g > d) { delete S.fl[t]; S.news.push([S.day, 'raid', h.o, t]); if (h.hub && --h.l > 0) continue; h.o = null; h.hub = null; h.l = 0; } else if (Object.keys(F).length) { const left = isqrt(d * d - g * g), s = d - C.wall(h.hub, h.l); for (const p of Object.keys(F)) { F[p] = Math.min(F[p], Math.floor(F[p] * left / Math.max(1, s))); if (!F[p]) delete F[p]; } }
  }
}
// the fallen ride the comets. each names one hex a night; the colony named most is struck where most of them said.
// never a home, never under a shield, and never the same colony two nights running
export const prey = (S, k, last) => { const h = S.hex[k]; return !!h?.o && h.hub !== 'home' && S.P[h.o].shield <= S.day && !S.news.some((n) => n[0] === last && (n[1] === 'haunt' || n[1] === 'stood') && n[2] === h.o); };
function haunt(S, orders) {
  const by = {}, all = {}; for (const p of Object.keys(S.P).sort()) { const P = S.P[p]; if (!P.dead || P.dead >= S.day || rival(p)) continue; const o = (orders[p] || []).slice(0, 24).find((x) => x.a === 'haunt'); if (!o || !prey(S, o.k, S.day - 1)) continue; const who = S.hex[o.k].o; all[who] = (all[who] || 0) + 1; (by[who] ||= {})[o.k] = (by[who][o.k] || 0) + 1; }
  const top = (m) => Object.keys(m).sort((a, b) => m[b] - m[a] || (a < b ? -1 : 1))[0], who = top(all); if (!who) return;
  const k = top(by[who]), g = 6 + (S.day >> 1) + 4 * Math.min(10, all[who]), h = S.hex[k], F = S.fl[k] || {}, s = Object.values(F).reduce((a, b) => a + b, 0), d = s + C.wall(h.hub, h.l);
  if (g > d) { delete S.fl[k]; S.news.push([S.day, 'haunt', who, k]); if (h.hub && --h.l > 0) return; h.o = null; h.hub = null; h.l = 0; S.comets[k] = Math.max(3, (g - d) >> 1); return; }
  S.news.push([S.day, 'stood', who, k]); const left = isqrt(d * d - g * g); for (const p of Object.keys(F)) { F[p] = Math.min(F[p], Math.floor(F[p] * left / Math.max(1, s))); if (!F[p]) delete F[p]; }
}
// something to be first to: a wreck joins whoever has ships there, a flare gives its data to whoever owns the hex
function sites(S) {
  for (const k of Object.keys(S.sites).sort()) { const [t, end] = S.sites[k], f = S.fl[k] || {}, top = Object.keys(f).sort((a, b) => f[b] - f[a] || (a < b ? -1 : 1))[0], o = S.hex[k].o;
    if (t === 'wreck' && top) { f[top] += 6 + S.day; S.news.push([S.day, 'wreck', top, k]); delete S.sites[k]; } else if (t === 'flare' && o) { S.P[o].prog += 25 + 5 * S.day; S.news.push([S.day, 'flare', o, k]); delete S.sites[k]; } else if (end <= S.day) delete S.sites[k]; }
  const all = Object.keys(S.hex).sort(); if (Object.keys(S.sites).length > Math.floor(alive(S).length / 6) || !roll(S, S.day, 902, 3)) return;
  for (let i = 0; i < 12; i++) { const k = all[roll(S, S.day, 910 + i, all.length)], h = S.hex[k]; if (h.o || h.t === 'dark' || S.comets[k] || S.fl[k] || S.sites[k] || !all.some((x) => S.hex[x].o && dist(x, k) <= 3)) continue; S.sites[k] = [roll(S, S.day, 903, 2) ? 'wreck' : 'flare', S.day + 3]; return; }
}
export const land = (S) => Object.values(S.hex).filter((h) => h.t !== 'dark').length;
export function network(S, p) { let k = S.P[p].home; const seen = new Set([k]), q = [k]; while ((k = q.pop())) for (const n of near(k)) if (S.hex[n]?.o === p && !seen.has(n)) { seen.add(n); q.push(n); } return seen.size; }
export const senate = (S, p) => { const u = under(S, p).length; return 1 + (has(S, p, 'jael') ? u * 2 : u); };
export const score = (S, p) => { const P = S.P[p]; if (P.dead) return 0; return mine(S, p).reduce((n, k) => n + (S.hex[k].t === 'galaxy' ? 6 : 1) + (S.hex[k].hub ? 3 * S.hex[k].l : 0), 0) + Math.floor((C.start - P.k) / 4) + 8 * under(S, p).length; };
export const share = (n) => C.base + Math.floor(C.wide / n); // percent of the land that wins
export const seats = (S, n) => Math.max(S.cfg.quorum, Math.floor((n * C.court + 99) / 100) + S.cfg.quorum - 3); // votes that win

// midnight. orders: { ship: [order] }
// the first day that counts towards a win
export const from = (S) => Math.floor(S.len * 3 / 5);
export function tick(S, orders) {
  orders = { ...orders }; for (const p of alive(S).filter(rival)) orders[p] = think(S, p);
  S.day++; const moves = [], who = alive(S).sort((a, b) => roll(S, S.day, hash(a), 1e6) - roll(S, S.day, hash(b), 1e6) || (a < b ? -1 : 1));
  // one order each in turn, so nobody's whole list comes first
  for (let i = 0, more = true; more; i++) { more = false; for (const p of who) if (orders[p] && i < orders[p].length && i < 24) { more = true; order(S, p, orders[p][i], moves); } }
  S.moves = moves; for (const [p, , k, n] of moves) (S.fl[k] ||= {})[p] = (S.fl[k][p] || 0) + n;
  for (const k of Object.keys(S.fl).sort()) if (S.fl[k]) battle(S, k); comets(S); haunt(S, orders); sites(S);
  for (const k of Object.keys(S.fl)) if (!Object.keys(S.fl[k]).length) delete S.fl[k];
  const live = alive(S).sort();
  for (const p of live) {
    const P = S.P[p]; let [e, d] = yields(S, p); const up = C.upkeep(mine(S, p).length, ships(S, p)); if (P.to) { const t = Math.floor(e / 10); e -= t; S.P[P.to].e += t; d += Math.floor(d / 10); } // a tenth of the energy goes up; what they know comes down
    P.e += e - up; if (P.e < 0) { P.e = 0; for (const f of Object.values(S.fl)) if (f[p]) f[p] -= Math.ceil(f[p] / 4); } // can't pay: ships leave
    P.prog += d; let sum = 0; for (let c; P.k > 0 && P.prog * 30 >= (c = sum + C.cost(P.k)) * S.len; P.k--) sum = c; P.prog -= Math.ceil(sum * S.len / 30); // paced for thirty days, and stretched to the length of the game
    P.cyc = Math.min(C.bank, P.cyc + C.cycles + (has(S, p, 'behn') ? 1 : 0));
    if (P.hull < S.cfg.siege && S.day - P.hit >= (has(S, p, 'lick') ? 1 : 3)) { P.hull++; P.hit = S.day; }
  }
  for (const k of Object.keys(S.fl)) for (const p of Object.keys(S.fl[k])) if (S.fl[k][p] < 1) delete S.fl[k][p];
  for (const k of Object.keys(S.fl)) if (!Object.keys(S.fl[k]).length) delete S.fl[k];
  S.gave = {}; for (const m of [S.pacts, S.offers]) for (const x in m) if (m[x] <= S.day + 1) delete m[x];
  // a win has to be held, in the open, for three days
  const now = {}, all = land(S), n = Object.keys(S.P).length;
  const folk = live.filter((p) => !rival(p));
  for (const p of folk) { if (S.day < from(S)) break; if (S.P[p].k === 0 && S.P[p].hull === S.cfg.siege) now[p + ' freeze'] = 1; if (network(S, p) * 100 >= all * share(live.length)) now[p + ' network'] = 1; if (folk.length > S.cfg.quorum && senate(S, p) >= seats(S, folk.length)) now[p + ' senate'] = 1; }
  for (const x in now) if (!S.cfg.ways.includes(x.split(' ')[1])) delete now[x];
  for (const x in S.hold) if (!now[x]) delete S.hold[x]; for (const x in now) { S.hold[x] = (S.hold[x] || 0) + 1; }
  const won = Object.keys(S.hold).filter((x) => S.hold[x] >= C.hold).sort((a, b) => score(S, b.split(' ')[0]) - score(S, a.split(' ')[0]) || (a < b ? -1 : 1))[0];
  if (won) S.won = [...won.split(' '), S.day]; else if (live.length === 1 && folk.length && n > 1) S.won = [live[0], 'last', S.day]; else if (S.day >= S.len && folk.length) S.won = [[...folk].sort((a, b) => score(S, b) - score(S, a) || (a < b ? -1 : 1))[0], 'score', S.day];
  return S;
}
export const hash = (s) => { let h = 2166136261; for (let i = 0; i < s.length; i++) h = Math.imul(h ^ s.charCodeAt(i), 16777619) >>> 0; return h; };
// a vane is picked when its kelvin is reached
export const due = (S, p) => { const P = S.P[p], i = P.vanes.length; return i < VANES.length && P.k <= VANES[i][0] ? VANES[i].slice(1) : null; };

// a meek rival stops at what the players have on average
export const full = (S, p) => { if (!S.cfg.meek || !rival(p)) return false; const l = people(S); return !!l.length && mine(S, p).length >= Math.max(7, Math.floor(l.reduce((n, x) => n + mine(S, x).length, 0) / l.length)); };
// how a rival thinks: simple, and the same on the ship. also what a new player is advised to do
const WORTH = { galaxy: 8, vein: 3, array: 3, ridge: 2, plain: 1, dark: 0 };
export function think(S, p, calm = false) {
  const T = structuredClone(S), out = [], i = Math.max(0, RIVALS.indexOf(p)), mood = calm ? 0 : i % 3, d = S.day, home = S.P[p].home, go = (o) => (order(T, p, o, []) ? (out.push(o), true) : false); // 0 builds, 1 raids, 2 studies
  const v = due(S, p); if (v) go({ a: 'vane', v: v[mood === 1 ? 1 : 0] });
  const foes = (k, r) => { let n = 0; for (const x of Object.keys(S.fl)) if (dist(x, k) <= r) for (const f of Object.keys(S.fl[x])) if (!friends(S, f, p)) n += S.fl[x][f]; return n; }, keep = 8 + d;
  const danger = S.P[p].hull < S.cfg.siege || foes(home, 4) > (S.fl[home]?.[p] || 0); if (danger) go({ a: 'muster', k: home, n: 99 });
  // one attack a night, by the biggest army that can be spared
  if (!calm && !danger && !full(S, p) && (mood === 1 || !roll(S, d, 700 + i, 3))) {
    const st = Object.keys(S.fl).filter((k) => S.fl[k][p]).map((k) => [k, S.fl[k][p] - (k === home ? keep : 0)]).sort((a, b) => b[1] - a[1] || a[0] - b[0])[0]; let best = null, bw = 0;
    if (st && st[1] > 5) for (const k of Object.keys(S.hex).sort()) { const h = S.hex[k]; if (h.t === 'dark' || dist(k, st[0]) > C.reach || S.fl[k]?.[p]) continue; let w = 0, def = S.comets[k] || 0; for (const f of Object.keys(S.fl[k] || {})) if (f !== p) def += S.fl[k][f];
      if (S.sites[k]?.[0] === 'wreck') w = 9; else if (S.comets[k]) w = 5; else if (h.o && h.o !== p && S.P[h.o].shield <= d) { w = h.hub ? 7 : WORTH[h.t]; } if (h.o && h.o !== p) { if (S.P[h.o].shield > d) continue; def += C.wall(h.hub, h.l); } if (w > bw && st[1] * 2 > def * 3 + 4) { bw = w; best = [k, def]; } }
    if (best) go({ a: 'send', k: st[0], to: best[0], n: Math.min(st[1], best[1] * 2 + 6) });
  }
  for (let n = 0; n < 8 && T.P[p].cyc > 0; n++) {
    const M = mine(T, p).sort(), H = M.filter((k) => T.hex[k].hub), hh = T.hex[home];
    if (hh.l < C.most.home && hh.l < 2 + Math.floor(d / (mood === 2 ? 3 : 5)) && go({ a: 'grow', k: home })) continue;
    if (H.length < 1 + Math.floor((d + 3) / 5)) { let b = null, bw = 0; for (const k of M) if (!T.hex[k].hub && H.every((x) => dist(x, k) >= 3)) { const w = M.filter((x) => dist(x, k) <= 2).length; if (w > bw) { bw = w; b = k; } } if (b && go({ a: 'moon', k: b })) continue; }
    if (M.length < 12 + 2 * d && !full(T, p)) { let b = null, bw = 0; for (const k of [...new Set(M.flatMap(near))].sort()) { const h = T.hex[k]; if (!h || h.o || h.t === 'dark' || T.comets[k]) continue; const w = WORTH[h.t] * (H.some((x) => dist(x, k) <= 2) ? 4 : 1) + (T.sites[k]?.[0] === 'flare' ? 20 : 0); if (w > bw) { bw = w; b = k; } } if (b && go({ a: 'claim', k: b })) continue; }
    if (T.P[p].e > (mood === 1 ? 40 : 90) && go({ a: 'muster', k: home, n: 99 })) continue;
    break;
  }
  return out;
}
