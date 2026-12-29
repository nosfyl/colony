// how a game is set up. nothing here happens until Save, except the row at the bottom
import { h, $, short, left, lasting } from './common.js';
const HOUR = 3600, DAY = 86400;
export const PRESETS = [['Quick', 300, 20], ['Week', 43200, 14], ['Long', DAY, 30]];
const SIZES = [[24, 'Small'], [34, 'Normal'], [48, 'Large']], RIVALS = [[0, 'None'], [2, 'Few'], [4, 'Many']], PURSE = [[160, 'Normal'], [360, 'Rich']], SIEGE = [[1, '1 night'], [2, '2'], [3, '3']], WAYS = [['freeze', 'Freeze', 'Research down to 0K'], ['network', 'Network', 'Enough connected land'], ['senate', 'Senate', 'Enough players under you']];
const FIRST = { size: 34, rivals: 4, meek: true, purse: 160, first: 10, siege: 2, quorum: 4, ways: ['freeze', 'network', 'senate'] };
const NEXT = ['len', 'size', 'rivals', 'purse', 'siege', 'ways'], same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
export function setup({ act, adder, twice, go }) {
  const box = $('#setup'); let J = null, was = null, d = null, chats = null, look = '', out = '', back = '', begun = false;
  const pick = (all, now, f, name) => h('div', { class: 'seg', role: 'group', 'aria-label': name }, all.map(([v, t, title]) => { const on = Array.isArray(now) ? now.includes(v) : v === now; return h('button', { class: on ? 'on' : '', title, 'aria-pressed': on ? 'true' : 'false', onclick: () => { f(v); draw(); } }, t); }));
  const count = (v, min, max, name, f) => h('input', { class: 'txt num', type: 'number', inputmode: 'numeric', value: v, min, max, 'aria-label': name, onchange: (e) => { f(Math.max(min, Math.min(max, Math.round(+e.target.value) || v))); draw(); } });
  const row = (name, ...x) => h('div', { class: 'set' }, h('span', { class: 'k' }, name), h('div', null, ...x));
  // channels of ours that could be this game's chat
  async function rooms() { if (chats) return; chats = []; try { const r = await fetch('/~/scry/groups/v2/groups.json'); if (r.ok) for (const [flag, g] of Object.entries(await r.json())) for (const [nest, c] of Object.entries(g.channels || {})) if (nest.startsWith('chat/') && flag.startsWith(J.ship + '/')) chats.push([flag + ' ' + nest, c.meta?.title || nest.split('/')[2], g.meta?.title || flag]); chats.sort((a, b) => (a[2] + a[1] < b[2] + b[1] ? -1 : 1)); } catch { } if (box.open) draw(); }
  function chatRow() {
    const now = d.chat && (chats?.find(([v]) => v === d.chat) || [d.chat, d.chat.split(' ')[1]?.split('/')[2], d.chat.split(' ')[0]]), list = h('div', { class: 'rooms' }), item = ([v, t, g]) => h('button', { onclick: () => { d.chat = v; look = ''; draw(); } }, h('b', null, t), h('small', null, g));
    if (now) return h('div', { class: 'guests one' }, h('span', null, `${now[2]} / ${now[1]}`, h('button', { class: 'ib', title: 'No chat', onclick: () => { d.chat = ''; draw(); } }, '×')));
    if (!chats?.length) return h('span', { class: 'dim' }, chats ? 'No chat channels on your ship' : '…');
    const show = () => { const w = look.toLowerCase().split(/\s+/).filter(Boolean), l = w.length || chats.length < 7 ? chats.filter((c) => w.every((x) => (c[1] + ' ' + c[2]).toLowerCase().includes(x))) : []; list.replaceChildren(...l.slice(0, 30).map(item)); list.hidden = !l.length; };
    const i = h('input', { class: 'txt', type: 'search', value: look, placeholder: `Find one of ${chats.length} channels`, 'aria-label': 'Find a channel', oninput: () => { look = i.value; show(); } }); show(); return h('div', null, chats.length < 7 ? '' : i, list);
  }
  const said = () => { const { guests, ...x } = d; return { ...x, name: d.name.trim() }; };
  async function save() {
    const fresh = !was, add = d.guests.filter((p) => !was?.guests.includes(p)), drop = (was?.guests || []).filter((p) => !d.guests.includes(p));
    if (!d.name.trim()) { $('#setup .name').focus(); return; }
    if (await act('host', said())) { for (const p of add) await act('guest', { do: 'add', who: p }); for (const p of drop) await act('guest', { do: 'drop', who: p }); box.close(); if (fresh) go(J.ship); }
  }
  function draw() {
    const main = J.ship === J.main, half = d.every % HOUR, at = $('#setup .in')?.scrollTop || 0, name = h('input', { class: 'txt name', value: d.name, maxlength: 40, placeholder: 'Name', 'aria-label': 'Name', oninput: () => { d.name = name.value; foot(); } }), total = lasting(d.every * d.len);
    const end = h('div', { class: 'foot' }), foot = () => { const changed = !was || !same(was, d), later = begun && was && NEXT.some((k) => !same(was[k], d[k])); end.replaceChildren(h('span', { class: 'k' }, later ? 'The rules and length start with the next world' : ''), h('button', { class: 'act', onclick: () => box.close() }, 'Cancel'), h('button', { class: 'pri', disabled: !changed || !d.name.trim() && !(was && !was.name), onclick: save }, was ? 'Save' : 'Start')); };
    foot();
    box.replaceChildren(h('article', null, h('div', { class: 'row' }, h('h2', { class: 'grow0' }, was ? 'Settings' : 'New game'), h('button', { class: 'ib', title: 'Close', onclick: () => box.close() }, '×')), h('div', { class: 'in' }, name,
      h('div', { class: 'presets' }, PRESETS.map(([t, every, len]) => { const on = d.every === every && d.len === len; return h('button', { class: on ? 'on' : '', 'aria-pressed': on ? 'true' : 'false', onclick: () => { Object.assign(d, { every, len }); draw(); } }, h('b', null, t), h('span', null, `${len} turns of ${lasting(every)}`), h('small', null, `${lasting(every * len)} in all`)); })),
      h('div', { class: 'sets' },
        row('Turn', half ? count(d.every / 60, 5, 59, 'Minutes in a turn', (n) => { d.every = n * 60; }) : count(d.every / HOUR, 1, 24, 'Hours in a turn', (n) => { d.every = n * HOUR; }), pick([[true, 'min'], [false, 'hours']], !!half, (m) => { if (m !== !!half) d.every = m ? 600 : HOUR; }, 'Minutes or hours')),
        row('Turns', count(d.len, 5, 100, 'Turns in a game', (n) => { d.len = n; }), h('span', { class: 'dim' }, `${total} in all`)),
        row('Map', pick(SIZES, d.size, (v) => { d.size = v; }, 'Map')),
        row('Rivals', pick(RIVALS, d.rivals, (v) => { d.rivals = v; }, 'Computer rivals')),
        row('Start', pick(PURSE, d.purse, (v) => { d.purse = v; }, 'Start')),
        row('Siege', pick(SIEGE, d.siege, (v) => { d.siege = v; }, 'Nights to take a home')),
        row('Wins', pick(WAYS, d.ways, (v) => { d.ways = WAYS.map(([k]) => k).filter((k) => d.ways.includes(k) !== (k === v)); }, 'Ways to win'), d.ways.length ? '' : h('span', { class: 'dim' }, 'Points only')),
        main ? '' : row('Who', pick([[false, 'Invited'], [true, 'Anyone']], d.open, (v) => { d.open = v; }, 'Who can join')),
        main ? '' : row('Chat', chatRow()),
        main ? '' : row('Invite', d.guests.length ? h('div', { class: 'guests' }, d.guests.map((p) => h('span', null, short(p), h('button', { class: 'ib', title: 'Take back the invitation', onclick: () => { d.guests = d.guests.filter((x) => x !== p); draw(); } }, '×')))) : '', adder('~ship', (p) => { if (!d.guests.includes(p) && p !== J.ship) d.guests = [...d.guests, p].sort(); draw(); }))),
      tools(main)), h('p', { class: 'k gnote' }), end));
    $('#setup .in').scrollTop = at;
  }
  // at once: for when something has gone wrong
  function tools(main) {
    const t = was && J.tools; if (!t) return ''; const ago = (s) => (s < 60 ? 'just now' : left(s).split(' ')[0] + ' ago'), use = async (x) => { await act('tool', x); draw(); };
    const pickd = h('select', { class: 'txt', 'aria-label': 'Go back to', onchange: () => { back = pickd.value; } }, t.saves.map((s) => h('option', { value: s.at, selected: s.at === back }, `Day ${s.day}, ${ago(s.ago)}`)));
    return h('div', { class: 'now' }, h('div', { class: 'k sec' }, 'Right now'), h('div', { class: 'acts' }, h('button', { class: 'act' + (t.paused ? ' on' : ''), onclick: () => use({ do: t.paused ? 'resume' : 'pause' }) }, t.paused ? 'Resume' : 'Pause'), main ? '' : twice('turn', 'End turn', () => act('turn', {}), draw), t.saves.length ? [pickd, twice('back', 'Go back', () => use({ do: 'rewind', at: pickd.value }), draw)] : '', main ? '' : twice('stop', 'Delete game', async () => { if (await act('stop', {})) { box.close(); if (J.host === J.ship) go(J.main); } }, draw)),
      t.barred.length ? h('div', { class: 'guests' }, t.barred.map((p) => h('span', null, short(p), h('button', { class: 'ib', title: 'Let them back in', onclick: () => use({ do: 'welcome', who: p }) }, '×')))) : '',
      out ? h('div', { class: 'row end' }, h('span', { class: 'grow0' }, `Remove ${short(out)} and free their land?`), h('button', { class: 'act', onclick: () => { out = ''; draw(); } }, 'Cancel'), h('button', { class: 'act bad', onclick: () => { const p = out; out = ''; use({ do: 'remove', who: p }); } }, 'Remove')) : adder('Remove ~ship', (p) => { out = p; draw(); }));
  }
  box.onclick = (e) => { if (e.target === box) box.close(); };
  return {
    heard(j) { J = j; }, say(t) { const n = $('#setup .gnote'); if (n) n.textContent = t; },
    open() { const H = J.hub, { earn, ...c } = H?.cfg || FIRST; was = H ? { name: H.name, every: H.every, len: H.len, open: H.open, chat: H.chat, guests: H.guests, ...c } : null; d = was ? structuredClone(was) : { name: '', every: 43200, len: 14, open: false, chat: '', guests: [], ...c }; begun = !!J.games.find((g) => g.host === J.ship)?.n; look = out = back = ''; draw(); if (!box.open) box.showModal(); if (J.ship !== J.main) rooms(); if (!was) $('#setup .name').focus(); },
  };
}
