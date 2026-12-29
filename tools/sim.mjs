// node tools/sim.mjs [games] [players] [from] [days]: what kind of player wins, how, and how many are left
import * as G from '../desk/web/engine.js'; import { play, KINDS, kinds } from './bots.mjs';
if (process.env.C) Object.assign(G.C, JSON.parse(process.env.C)); const [months = 60, N = 12, from = 0, L = 30] = process.argv.slice(2).map(Number), names = Object.keys(KINDS), W = {}, by = {}, seats = {}, days = [], dead = [], when = [], t = { up: 0, n: 0 }, lateS = [], sizes = [], ks = [], flips = []; const t0 = Date.now();
const hows = {}, live = {}, K0 = {}, rank = {}; let sieges = 0, gone = 0; const ev = {};
for (let m = from; m < from + months; m++) {
  let r = m * 7919 + 13; const rnd = () => (r = G.mix(r, 5)) / 2 ** 32, who = {}; for (let i = 0; i < N; i++) who['p' + i] = i < names.length ? names[(i + m) % names.length] : names[Math.floor(rnd() * names.length)];
  const S = G.begin(m * 31 + 7, Object.keys(who), L, JSON.parse(process.env.CFG || '{}')); kinds(who); G.fill(S); for (const p in S.P) who[p] ||= 'rival ' + ['builder', 'raider', 'scholar'][G.RIVALS.indexOf(p) % 3]; let lead = null, fl = 0;
  for (let d = 1; d <= L && !S.won; d++) {
    if (d === 8 || d === 15) { const p = 'late' + d; who[p] = 'settler'; G.join(S, p); }
    const o = {}; for (const p of G.people(S)) o[p] = play(S, p, who[p], rnd); for (const p in S.P) if (S.P[p].dead && !G.rival(p)) { const c = Object.keys(S.hex).filter((k) => G.prey(S, k, S.day)), l = G.alive(S).sort((a, b) => G.score(S, b) - G.score(S, a))[0], t = c.filter((k) => S.hex[k].o === l), f = t.length ? t : c; if (f.length) o[p] = [{ a: 'haunt', k: f[Math.floor(rnd() * f.length)] }]; } G.tick(S, o);
    const top = G.alive(S).sort((a, b) => G.score(S, b) - G.score(S, a))[0]; if (d > 5 && top !== lead) { if (lead) fl++; lead = top; }
  }
  const [w, how, day] = S.won; W[who[w]] = (W[who[w]] || 0) + 1; by[how] = (by[how] || 0) + 1; const hw = how + ':' + who[w]; hows[hw] = (hows[hw] || 0) + 1; days.push(day); flips.push(fl); if (w.startsWith('late')) lateS.push(w);
  for (const p in who) { const k = p.startsWith('late') ? p : who[p]; seats[k] = (seats[k] || 0) + 1; if (!S.P[p]) { gone++; continue; } if (!S.P[p].dead) live[k] = (live[k] || 0) + 1; else when.push(S.P[p].dead); }
  for (const x of S.news) ev[x[1]] = (ev[x[1]] || 0) + 1; for (const p in who) if (!S.P[p]) delete who[p]; sieges += S.news.filter((x) => x[1] === 'siege').length; const R = Object.keys(who).sort((a, b) => G.score(S, b) - G.score(S, a)); R.forEach((p, i) => { const k = p.startsWith('late') ? p : who[p]; (rank[k] ||= []).push(100 - 100 * i / (R.length - 1)); });
  dead.push(Object.values(S.P).filter((x) => x.dead).length); sizes.push(G.mine(S, w).length / G.land(S)); ks.push(Math.min(...Object.values(S.P).filter((x) => !x.dead).map((x) => x.k)));
}
if (process.env.C) { const a = (x) => (x.reduce((p, q) => p + q, 0) / x.length).toFixed(1); console.log(process.env.C, N, JSON.stringify(by), 'day', a(days), 'earliest', Math.min(...days), 'bestK', a(ks), JSON.stringify(hows)); process.exit(); }
const avg = (a) => (a.length ? (a.reduce((x, y) => x + y, 0) / a.length).toFixed(1) : '-');
console.log(`${months} games of ${N}+2 players, ${((Date.now() - t0) / 1000).toFixed(1)}s\nended by`, by, '\nlast day', avg(days), 'sieges', (sieges / months).toFixed(1), 'fallen', avg(dead), 'on day', avg(when), 'lead changed', avg(flips), 'lowest K', avg(ks), 'winner’s land', (100 * avg(sizes.map((x) => x * 1))).toFixed(0) + '%');
console.log('rivals withdrawn', gone, JSON.stringify(ev)); console.table(Object.fromEntries(Object.keys(seats).map((k) => [k, { played: seats[k], 'won %': +(100 * (k.startsWith('late') ? lateS.filter((x) => x === k).length : W[k] || 0) / seats[k]).toFixed(1), 'finish (100 best)': +avg(rank[k] || []), 'lived %': +(100 * (live[k] || 0) / seats[k]).toFixed(0) }])));
