// CFG='{"siege":2}' node tools/tune.mjs [games] [players] [days]: one line on what the settings lead to
import * as G from '../desk/web/engine.js'; import { play, KINDS, kinds } from './bots.mjs';
const [M = 60, N = 8, L = 20] = process.argv.slice(2).map(Number), cfg = JSON.parse(process.env.CFG || '{}'), names = Object.keys(KINDS), how = {}, wins = {}, seats = {}; let siege = 0, dead = 0, big = 0, top = 0, end = 0, took = 0, first = 0, gone = {}, n0 = 0;
for (let m = 0; m < M; m++) {
  let r = m * 7919 + 13; const rnd = () => (r = G.mix(r, 5)) / 2 ** 32, who = {}; for (let i = 0; i < N; i++) who['p' + i] = names[(i + m) % names.length];
  const S = G.begin(m * 31 + 7, Object.keys(who), L, cfg); kinds(who); G.fill(S);
  while (!S.won) { const o = {}; for (const p of G.people(S)) o[p] = play(S, p, who[p], rnd); if (!S.day) for (const p in o) { first += o[p].length; n0++; } G.tick(S, o); }
  how[S.won[1]] = (how[S.won[1]] || 0) + 1; for (const p in who) seats[who[p]] = (seats[who[p]] || 0) + 1; const w = who[S.won[0]]; wins[w] = (wins[w] || 0) + 1; end += S.won[2];
  siege += S.news.filter((x) => x[1] === 'siege').length; took += S.news.filter((x) => x[1] === 'took').length; dead += Object.keys(who).filter((p) => S.P[p].dead).length; for (const p in who) if (S.P[p].dead) gone[who[p]] = (gone[who[p]] || 0) + 1;
  const land = (l) => l.map((p) => G.mine(S, p).length), hu = land(G.people(S)), ri = land(G.alive(S).filter(G.rival)); if (ri.length && Math.max(...ri) > Math.max(...hu)) top++; if (ri.length) big += Math.max(...ri) / (hu.reduce((a, b) => a + b, 0) / hu.length) / M;
}
const f = (x) => (x / M).toFixed(1); console.log(`${process.env.CFG || 'as is'} | ${N}p ${L}d | ${Object.entries(how).map(([k, v]) => k + ' ' + Math.round(100 * v / M)).join(' ')} % | ends ${f(end)} | sieges ${f(siege)} fallen ${f(dead)} took ${f(took)} | first orders ${(first / n0).toFixed(1)} | rival biggest ${Math.round(100 * top / M)}% ×${big.toFixed(2)} | won% ${Object.keys(seats).map((k) => k.slice(0, 5) + ' ' + Math.round(100 * (wins[k] || 0) / seats[k])).join(' ')} | fell ${JSON.stringify(gone)}`);
