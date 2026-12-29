// players with habits, to find out what the rules reward
import * as G from '../desk/web/engine.js'; const { C, dist, near } = G;
export const KINDS = {
  thinker: { tech: 3, land: 1, war: 0, guard: .5, vanes: ['behn', 'gall', 'eyre', 'iris', 'lick'] },
  settler: { tech: 1, land: 3, war: .3, guard: .35, vanes: ['behn', 'clay', 'dill', 'iris', 'khan'] },
  raider: { tech: .6, land: 1.4, war: 2, guard: .3, vanes: ['ames', 'clay', 'dill', 'iris', 'khan'] },
  senator: { tech: 1.5, land: 1.5, war: .4, guard: .6, court: 1, vanes: ['behn', 'clay', 'eyre', 'jael', 'lick'] },
  follower: { tech: 1.5, land: 1.5, war: .2, guard: .5, follow: 1, vanes: ['behn', 'gall', 'eyre', 'iris', 'lick'] },
  casual: { tech: 1.3, land: 1.6, war: .3, guard: .5, skip: 2, vanes: ['behn', 'clay', 'eyre', 'iris', 'lick'] }, // plays one day in two
  advised: { vanes: [] }, // does what the page suggests
  ghost: { tech: 1, land: 1, war: 0, guard: .3, quit: 7, vanes: ['behn', 'clay', 'eyre', 'iris', 'lick'] }, // gone after a week
};
const val = (S, k, b) => { const [e, d] = C.land[S.hex[k].t]; return e * (.6 + .4 * b.land) + d * (.4 + .7 * b.tech) + (S.hex[k].t === 'galaxy' ? 4 : 0); };
export function play(S, p, kind, rnd) {
  if (kind === 'advised') return G.think(S, p, true);
  const b = KINDS[kind], P = S.P[p], out = []; 
  const age = S.day - P.born; if (b.quit && age >= b.quit || b.skip && rnd() < 1 / b.skip) return out;
  // plan on a copy, so what's planned can be paid for
  const T = structuredClone(S), mv = [], go = (o) => { if (G.order(T, p, o, mv)) { out.push(o); return true; } return false; }, Q = T.P[p]; for (let d; (d = G.due(T, p));) go({ a: 'vane', v: d.find((v) => b.vanes.includes(v)) || d[0] });
  const live = G.alive(S), H = G.hubs(S, p), foes = live.filter((x) => !G.friends(S, x, p)), str = (x) => G.ships(S, x), me = str(p), [inc] = G.yields(S, p);
  // politics: the weak go under the strongest neighbour, more so when followers by nature. a leader near winning loses friends
  const lead = Object.keys(S.hold).map((x) => x.split(' ')); const boss = lead.find(([x]) => x !== p);
  if (P.to && (rnd() < .04 || boss && boss[0] === P.to && rnd() < (b.follow ? .15 : .4))) go({ a: 'back', to: null });
  else if (!P.to && !G.under(S, p).length && S.day > 3 && rnd() < (b.follow ? .3 : .03) * (P.hull < S.cfg.siege ? 3 : 1)) { const c = foes.filter((x) => !S.P[x].to && dist(S.P[x].home, P.home) < 14 && !lead.some(([y]) => y === x)).sort((x, y) => str(y) + (KINDS_OF[y] === 'senator' ? 40 : 0) - str(x) - (KINDS_OF[x] === 'senator' ? 40 : 0))[0]; if (c && (b.follow || str(c) > me)) go({ a: 'back', to: c }); }
  const foeNear = (k, r) => { let n = 0; for (const x in S.fl) if (dist(x, k) <= r) for (const f in S.fl[x]) if (!G.friends(S, f, p)) n += S.fl[x][f]; for (const x in S.comets) if (dist(x, k) <= r) n += S.comets[x] >> 1; return n; };
  const guard = Math.max(10, Math.floor(foeNear(P.home, 5) * b.guard + S.day * b.guard)), home = S.fl[P.home]?.[p] || 0;
  if ((P.hull < S.cfg.siege || home < guard) && Q.e > 12) { go({ a: 'muster', k: P.home, n: Math.max(4, guard - home) }); if (P.hull < S.cfg.siege) { go({ a: 'muster', k: P.home, n: 99 }); for (const x in S.fl) if (x !== P.home && S.fl[x][p] && dist(x, P.home) <= C.reach) go({ a: 'send', k: x, to: P.home, n: S.fl[x][p] }); } }
  // war
  const targets = []; const stacks = Object.keys(S.fl).filter((k) => S.fl[k][p]);
  for (const k of stacks) { const spare = S.fl[k][p] - (k === P.home ? guard : 0); if (spare < 6) continue;
    for (const t in S.hex) { const d = dist(k, t), h = S.hex[t]; if (!d || d > C.reach + (P.vanes.includes('ames') ? 1 : 0) || h.t === 'dark') continue;
      if (S.comets[t]) { if (spare > S.comets[t] * 1.4 + 2) targets.push([12, k, t, Math.ceil(S.comets[t] * 1.5 + 3)]); continue; }
      if (!h.o || G.friends(S, h.o, p) || S.P[h.o].shield > S.day) continue; const threat = boss && h.o === boss[0]; if (!b.war && !threat) continue;
      let def = C.wall(h.hub, h.l) * (S.P[h.o].vanes.includes('eyre') ? 1.5 : 1); for (const f in S.fl[t] || {}) if (!G.friends(S, f, p)) def += S.fl[t][f]; if (spare < def * 1.3 + 2) continue;
      const worth = (h.hub === 'home' ? 14 + 8 * (S.cfg.siege - S.P[h.o].hull) : h.hub ? 10 : val(S, t, b)) * (b.war + (threat ? 2 : 0)) - def / 12 + (threat && h.hub === 'home' ? 12 : 0); if (worth > 2) targets.push([worth, k, t, h.hub ? spare : Math.ceil(def * 1.4 + 3)]); } }
  targets.sort((x, y) => y[0] - x[0]); const used = new Set();
  // a campaign: one goal, one army, straight at their home
  const big0 = stacks.filter((k) => S.fl[k][p] - (k === P.home ? guard : 0) > 0).sort((x, y) => S.fl[y][p] - S.fl[x][p])[0];
  if ((b.war > 1 || boss && !G.friends(S, boss[0], p)) && big0 && S.day > S.len * .27) {
    const cand = foes.filter((x) => S.P[x].shield <= S.day), cost = (x) => dist(S.P[x].home, big0) * 6 + (S.fl[S.P[x].home]?.[x] || 0) + C.wall('home', S.hex[S.P[x].home].l) - (S.cfg.siege - S.P[x].hull) * 40 - (boss && boss[0] === x ? 80 : 0), goal = cand.sort((x, y) => cost(x) - cost(y) || (x < y ? -1 : 1))[0];
    if (goal) { const g = S.P[goal].home, D = (k) => { const h = S.hex[k]; let d = h.o && !G.friends(S, h.o, p) ? C.wall(h.hub, h.l) * (S.P[h.o].vanes.includes('eyre') ? 1.5 : 1) : 0; for (const f in S.fl[k] || {}) if (!G.friends(S, f, p)) d += S.fl[k][f]; return d; }, reach = C.reach + (P.vanes.includes('ames') ? 1 : 0), spare = S.fl[big0][p] - (big0 === P.home ? guard : 0), need = D(g) * 1.35 + 20;
      if (big0 !== g && spare >= need) { const t = dist(big0, g) <= reach ? g : Object.keys(S.hex).filter((k) => S.hex[k].t !== 'dark' && !S.comets[k] && dist(k, big0) <= reach && (!S.hex[k].o || G.friends(S, S.hex[k].o, p) || S.P[S.hex[k].o].shield <= S.day) && D(k) * 1.3 + 2 < spare / 3).sort((x, y) => dist(x, g) - dist(y, g) || (x < y ? -1 : 1))[0]; if (t && (t === g || dist(t, g) < dist(big0, g)) && go({ a: 'send', k: big0, to: t, n: spare })) used.add(t); }
      else if (big0 === g) used.add(g); // hold on, the siege goes on by staying
      for (const k of stacks) if (k !== big0 && k !== P.home && dist(k, big0) <= reach && Q.cyc > 2) go({ a: 'send', k, to: big0, n: S.fl[k][p] }); } }
 for (const [, k, t, n] of targets) { if (used.has(t) || used.size > 1 || Q.cyc < 2) continue; if (go({ a: 'send', k, to: t, n })) used.add(t); }
  // march a big army towards someone weaker
  if ((b.war > 1 || boss) && !used.size && me > 24 + S.day) { const big = stacks.sort((x, y) => S.fl[y][p] - S.fl[x][p])[0], goal = (boss && !G.friends(S, boss[0], p) ? [boss[0]] : foes.filter((x) => S.P[x].shield <= S.day)).sort((x, y) => dist(S.P[x].home, P.home) * 3 + str(x) - dist(S.P[y].home, P.home) * 3 - str(y))[0];
    if (goal && big) { const g = S.P[goal].home, spare = S.fl[big][p] - (big === P.home ? guard : 0), t = Object.keys(S.hex).filter((k) => S.hex[k].t !== 'dark' && dist(k, big) <= C.reach && !S.comets[k] && (!S.hex[k].o || G.friends(S, S.hex[k].o, p) || S.P[S.hex[k].o].shield <= S.day && spare > 1.3 * (C.wall(S.hex[k].hub, S.hex[k].l) + Object.values(S.fl[k] || {}).reduce((x, y) => x + y, 0)) + 2)).sort((x, y) => dist(x, g) - dist(y, g))[0]; if (spare > 14 && t && dist(t, g) < dist(big, g)) go({ a: 'send', k: big, to: t, n: spare }); } }
  // build
  for (let i = 0; i < 12 && Q.cyc > 0; i++) {
    const M = G.mine(T, p), HH = G.hubs(T, p), n = M.length, opts = [];
    const edge = new Set(M.flatMap(near)); for (const k of edge) { const h = T.hex[k]; if (!h || h.o || h.t === 'dark' || T.comets[k]) continue; const inR = HH.some((x) => dist(x, k) <= 2), v = val(S, k, b) * (inR ? 1 : .12) + .4 * b.land - n * n / 70 / Math.max(6, n) * 1.2; opts.push([v / C.claim(n) * 10, { a: 'claim', k }]); }
    if (HH.length < 2 + S.day / 4) for (const k of M) if (!T.hex[k].hub && HH.every((x) => dist(x, k) >= 3)) { let v = 5; for (const x in T.hex) if (dist(x, k) <= 2 && HH.every((y) => dist(x, y) > 2)) v += T.hex[x].o === p ? val(S, x, b) : T.hex[x].o ? 0 : val(S, x, b) * .35; opts.push([v / C.moon(HH.length - 1) * 10, { a: 'moon', k }]); }
    for (const k of HH) { const h = T.hex[k]; if (h.l < C.most[h.hub]) opts.push([(h.hub === 'home' ? 6 + 4 * b.tech : 3 + 2 * b.tech) / C.grow(h.hub, h.l) * 10, { a: 'grow', k }]); }
    if (b.war > .5 && Q.e > 30) opts.push([b.war * .42, { a: 'muster', k: P.home, n: 99 }]); if (boss && !G.friends(S, boss[0], p)) opts.push([1.1, { a: 'muster', k: P.home, n: 99 }]);
    opts.sort((x, y) => y[0] - x[0]); const best = opts[0]; if (!best || best[0] < .05) break; if (go(best[1])) continue; if (Q.e >= 150 || best[1].a === 'claim') { if (!opts.slice(1).some(([v, o]) => v > .05 && go(o))) break; } else if (!opts.slice(1).some(([v, o]) => v > best[0] * .8 && go(o))) break;
  }
  return out;
}
export let KINDS_OF = {}; export const kinds = (m) => { KINDS_OF = m; };
