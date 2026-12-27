// node tools/game.mjs [seed] [players] [days]: one game, told as it happens
import * as G from '../desk/web/engine.js'; import { play, KINDS, kinds } from './bots.mjs';
const [seed = 1, N = 12, L = 30] = process.argv.slice(2).map(Number), names = Object.keys(KINDS); let r = seed * 7919 + 13; const rnd = () => (r = G.mix(r, 5)) / 2 ** 32, who = {};
for (let i = 0; i < N; i++) who['p' + i] = names[i % names.length]; const S = G.begin(seed, Object.keys(who), L); kinds(who); const acts = {};
console.log('land', G.land(S), 'radius', S.R, 'home gaps', Object.values(S.P).map((p) => Math.min(...Object.values(S.P).filter((x) => x !== p).map((x) => G.dist(x.home, p.home)))).join(' '));
for (let d = 1; d <= L && !S.won; d++) { const o = {}; for (const p of G.alive(S)) { o[p] = play(S, p, who[p], rnd); for (const x of o[p]) { const k = who[p] + ' ' + x.a; acts[k] = (acts[k] || 0) + 1; } } G.tick(S, o);
  if (d % 6 === 0 || S.won) { console.log('day', d, 'comets', Object.values(S.comets).join(' '), 'hold', JSON.stringify(S.hold)); console.table(Object.fromEntries(Object.keys(who).map((p) => { const P = S.P[p]; return [p + ' ' + who[p], P.dead ? { dead: P.dead } : { land: G.mine(S, p).length, hubs: G.hubs(S, p).length, ships: G.ships(S, p), e: P.e, inc: G.yields(S, p).join('/'), k: P.k, cyc: P.cyc, hull: P.hull, to: P.to || '', score: G.score(S, p) }]; }))); } }
const n = {}; for (const x of S.news) n[x[1]] = (n[x[1]] || 0) + 1; console.log(S.won, n); const byk = {}; for (const k in acts) { const [a, b] = k.split(' '); (byk[a] ||= {})[b] = acts[k]; } console.table(byk);
