// Translates the website game's modules into Luau. Run: node build.mjs <folder with node_modules/acorn> [output folder]
import fs from 'fs';
import path from 'path';
import { createRequire } from 'module';
import { pathToFileURL } from 'url';
const deps = path.resolve(process.argv[2]), out = path.resolve(process.argv[3] || 'out');
const acorn = await import(pathToFileURL(createRequire(deps + '/x.js').resolve('acorn')));
const { translate } = await import(pathToFileURL(deps + '/js2luau.mjs'));
const src = new URL('../../src/', import.meta.url), read = (f) => fs.readFileSync(f === FIRST || f === 'modes/trophy.js' ? new URL('./' + f.split('/')[1], import.meta.url) : new URL(f, src), 'utf8');
// Roblox has its own version of these: music, logins, 3D heads, stadium models and page menus
export const SKIP = new Set('audio/sound.js audio/music.js audio/commentary.js scene/stands.js scene/stadiums.js players/real-head.js players/real-body.js names/github-publish.js ui/names-editor.js core/login.js loop.js'.split(' '));
// First Person mode only exists here, not on the website
const FIRST = 'match/first-person.js';
const order = [...read('game.js').matchAll(/from '\.\/(.+?)'/g)].map((m) => m[1]);
order.splice(order.indexOf('match/human-actions.js') + 1, 0, FIRST);
const exportsOf = (s) => {
  const l = [];
  for (const n of acorn.parse(s, { ecmaVersion: 2023, sourceType: 'module' }).body)
    if (n.type === 'ExportNamedDeclaration') {
      n.specifiers.forEach((x) => l.push(x.exported.name));
      if (n.declaration) n.declaration.id ? l.push(n.declaration.id.name) : n.declaration.declarations.forEach((d) => l.push(d.id.name));
    }
  return l;
};
const all = new Set(), stubs = [], code = {};
for (const f of order) {
  const names = exportsOf(read(f));
  names.forEach((x) => all.add(x));
  if (SKIP.has(f)) stubs.push(...names);
}
fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out, { recursive: true });
const list = [];
// text read one letter at a time: Luau can't do text[i]
const PATCH = { 'players/looks.js': [['plays[a][i]', 'plays[a].charAt(i)'], ["c[0] === '='", "c.charAt(0) === '='"], ['blue: sk < 3', 'blue: +sk < 3']],
  'scene/ball.js': [['const W = 1024,\n    H = 512,', 'const W = 2,\n    H = 1,']], // the drawn ball texture isn't used
  // shirts are drawn by the Roblox side from the kit's colours
  'ui/club-picker.js': [['function drawShirt(cv, k, num) {', 'function drawShirt(cv, k, num) {\n  cv.num = num;\n  cv.kit = k;\n  if (cv.kit) return;'], ["seg('#lenSeg', 'matchLen', Number);", "seg('#lenSeg', 'matchLen', Number);\nseg('#fpSeg', 'fpRole', (v) => v);"]],
  // painted textures aren't used: Roblox colours its own parts
  'scene/renderer.js': [["draw(c.getContext('2d'), w, h);", '']],
  'players/hair.js': [['const W = 256,\n    H = 128', 'const W = 2,\n    H = 1']], // the painted hair isn't used
  'scene/pitch.js': [['i < 14000', 'i < 0']],
  // The Tecklyz club is gone. Its players stay, as the Legends you can choose a 130 player from
  'data/clubs.js': [["name: 'Tecklyz',", "name: 'Legends',"], ["short: 'Tecklyz',", "short: 'Legend',"],
    ['const CLUB_N = CLUBS.length;', 'const LEGENDS = CLUBS.pop();\nconst CLUB_N = CLUBS.length;'],
    ['CLUBS.push(...UCL_EXTRA);', 'CLUBS.push(...UCL_EXTRA, LEGENDS);']],
  'teams/squad.js': [['const drSave = () => {', "if (draftInv.myClub === 'TEC') draftInv.myClub = null;\nconst drSave = () => {"]],
  // there are no 3D pictures here: every card gets a face drawn by client/Face, in the club's shirt
  'modes/my-club.js': [
    [`<span class="ph">\${url ? \`<img alt="" src="\${url}">\` : '<i class="spin"></i>'}</span>`, `<span class="ph"><img alt="" data-who="\${srcA(clubAb, num)}#\${srcN(num)}" src="\${clubShirt(num)}"></span>`],
    ['want = [...used, ...clubReserves(used)].filter(', 'want = [].filter('],
    ['let clubFillT = null;\n', `let clubFillT = null;
const clubShirts = {};
function clubShirt(num) {
  const C = clubOf(clubAb),
    gk = natPos(clubAb, num) === 'GK',
    k = clubAb + (gk ? '-' : '#') + shirtN(num);
  if (!clubShirts[k]) {
    const cv = document.createElement('canvas');
    drawShirt(cv, gk ? { body: C.gk || 0x2a2f38, shorts: C.gk || 0x2a2f38, num: '#14161c' } : C.home, String(shirtN(num)));
    clubShirts[k] = cv.toDataURL();
  }
  return clubShirts[k];
}
`],
  ],
  // 12 clubs: nobody rests
  'modes/league.js': [['  T.push(null);', '  if (T.length % 2) T.push(null);'],
    ['Array.isArray(sv.fixtures)) lg = sv;', "Array.isArray(sv.fixtures) && !sv.fixtures.some((f) => f.a === 'TEC' || f.b === 'TEC')) lg = sv;"],
    ['${2 * CLUB_N} matchdays (one club rests each matchday)', '${2 * (CLUB_N - 1)} matchdays']],
  // First Person mode: one player for the whole match, moving and aiming by where you look
  'match/state.js': [['  if (p && human[p.team] &&', '  if (p && fpKeep(p)) return;\n  if (p && human[p.team] &&']],
  'match/human-actions.js': [
    ["  // the other side's set piece: the camera", "  if (fp.now) return fpInput(sx, sy);\n  // the other side's set piece: the camera"],
    ['    const iw = teamInput(ti);\n    let ax', '    const iw = fpAim(teamInput(ti));\n    let ax'],
    ['c.kickCD <= 0))) return;\n  const iw = teamInput(ti);', 'c.kickCD <= 0))) return;\n  const iw = fpAim(teamInput(ti));'],
    ['  } else if (ball.owner && ball.owner.team !== ti) tryTackle(c);\n}', '  } else if (ball.owner && ball.owner.team !== ti) tryTackle(c);\n  else if (fp.on) fpCall(c);\n}'],
    ['  const iw = inputWorld();\n  if (guest()) {', '  if (fp.now) {\n    if (!koMine(0)) fpShoot(power);\n    return;\n  }\n  const iw = inputWorld();\n  if (guest()) {'],
  ],
  'match/simulation.js': [['    if (s > 0.6 && !p.square) p.facing', '    if (fp.now && p === fp.me && !p.trick && !(p.slide > 0) && !(p.stepAnim > 0)) p.facing = lerpAngle(p.facing, fp.yaw, 1 - Math.exp(-18 * dt));\n    else if (s > 0.6 && !p.square) p.facing']],
  // teammates and your keeper decide for themselves
  'match/ai.js': [['    if (human[p.team]) {\n      if (p.hold > 7)', '    if (human[p.team] && !fp.on) {\n      if (p.hold > 7)']],
  'match/goalkeeper.js': [['inHands(o) && o.team === ti && human[ti] ? o', 'inHands(o) && o.team === ti && human[ti] && !fp.on ? o']],
  'match/ball-actions.js': [['offA = offsideOn && !human[p.team] ?', 'offA = offsideOn && (!human[p.team] || fp.on) ?']],
  'match/dives-tricks.js': [['  const c = ctrls[ti];\n  if (ball.owner === c) return;\n  const n = nearestTo', '  const c = ctrls[ti];\n  if (fp.on) {\n    fpCall(c);\n    return;\n  }\n  if (ball.owner === c) return;\n  const n = nearestTo']],
  'match/set-pieces.js': [['if (!human[sp.tm] && sp.t >', 'if ((!human[sp.tm] || fp.on) && sp.t >'], ['  if (aimPh && mine)', '  if (aimPh && mine && !fp.on)']],
  'ui/draw-shot.js': [["sp.ph === 'aim' && sp.tm === net.me", "!fp.on && sp.ph === 'aim' && sp.tm === net.me"]],
  'render/frame.js': [['  camera.position.copy(camPos);', '  fpCam(camPos, camLook);\n  if (fp.now) ring.visible = cone.visible = false;\n  camera.position.copy(camPos);']],
  'ui/input.js': [["(homeMode === 'ai' || homeMode === 'pens')", "(homeMode === 'ai' || homeMode === 'pens' || homeMode === 'fp')"], ["    startMatch(homeMode === 'pens');", "    fpSet(homeMode === 'fp');\n    startMatch(homeMode === 'pens');"]],
  'ui/menu.js': [["  else startMatch(homeMode === 'pens');", "  else {\n    fpSet(homeMode === 'fp');\n    startMatch(homeMode === 'pens');\n  }"], ["setHomeView(state.pensOnly ? 'pens' : 'ai');", "setHomeView(state.pensOnly ? 'pens' : fp.last ? 'fp' : 'ai');"]],
  'ui/flow.js': [
    ['  ctrls[1] = striker(teams[1]);\n', '  ctrls[1] = striker(teams[1]);\n  fpBegin();\n'],
    ['function toMenu() {\n', 'function toMenu() {\n  fp.on = fp.now = false;\n'],
    ["    show('#roomRow', pvp);", "    show('#roomRow', pvp);\n    show('#fpRow', mode === 'fp');"],
    ["        : 'Pick your club and the opponent. You attack left to right.';", "        : mode === 'fp'\n          ? 'You are one player and see through his eyes. Look around with the mouse, move with WASD, hold click to shoot where you look, right-click to pass or call for the ball.'\n          : 'Pick your club and the opponent. You attack left to right.';"],
  ],
  // the old lobby, which no button opens any more
  'online/matchmaking.js': [['await getRoom()', 'null'], ['await net.room.join(name)', 'net.room.join(name)']],
  // there is no invite link on Roblox, and both players have to be in the same Roblox server
  'online/rooms.js': [["show('#copyCode', kind === 'host')", "show('#copyCode', false)"],
    ['Send this code to your friend. The match starts as soon as they join.', 'Tell your friend this code. They need to be in the same Roblox server as you. The match starts as soon as they join.'],
    ['Check the code with your friend and try again.', 'Check the code, and that you are both in the same Roblox server.']],
  'online/sync.js': [['now - net.sendT < 33', 'now - net.sendT < 48']], // 20 times a second: Roblox slows down anything that sends much more
  'players/body.js': [["n + col + (stroke || '')", "'' + n + col + (stroke || '')"]],
};
// the Robux shop. It is switched on and off in fc/shared/Products.luau
const ROBUX_SHOP = {
  'modes/draft.js': [
    ['    cost: 10,\n', ''],
    ["if ((draftInv.tokens || 0) < pay) return;\n  draftInv.tokens -= pay;\n  draftInv.shards = (draftInv.shards || 0) + pay * SHARDS_PER_DRAFT;",
      "if ((only ? draftInv.bdoT || 0 : draftInv.tokens || 0) < pay) return;\n  if (only) draftInv.bdoT -= pay;\n  else {\n    draftInv.tokens -= pay;\n    draftInv.shards = (draftInv.shards || 0) + pay * SHARDS_PER_DRAFT;\n  }"],
    ["} else if (drView === 'shop') main = shopHTML();", "} else if (drView === 'shop') main = shopHTML();\n  else if (drView === 'robux') main = robuxHTML();"],
    ['tk = draftInv.tokens || 0;', 'tk = (P.only ? draftInv.bdoT : draftInv.tokens) || 0;'],
    ['<div class="drBtns"><button type="button" class="drBuy" id="dr1"', '<div class="drBtns">${P.only ? rbButton(\'ticket\').replace(\' Robux<\', \' Robux · buy a ticket<\') : \'\'}<button type="button" class="drBuy" id="dr1"'],
    ['<span>🎟 ${cost}</span>', "<span>${P.only ? '1 ticket' : '🎟 ' + cost}</span>"],
    ['<span>🎟 ${10 * cost}</span>', "<span>${P.only ? '10 tickets' : '🎟 ' + 10 * cost}</span>"],
    ["<b>124 guaranteed</b> every draft, same chance for everyone</span>", "<b>124 guaranteed</b> · you have ${tk} ticket${tk === 1 ? '' : 's'}</span><span class=\"pB\">${rbOdds()}</span>"],
    ['title="Draft tokens">🎟 <b>${tk}</b>', 'title="Draft tokens">🎟 <b>${draftInv.tokens || 0}</b>'],
    ['<button type="button" class="drTab shop${drView', '<button type="button" class="drTab shop${drView === \'robux\' ? \' on\' : \'\'}" id="drRobux"><b>Robux shop</b><em>👑</em></button><button type="button" class="drTab shop${drView'],
    [', the only way to take a player from 129 to 130', ', which take a player from 129 to 130'],
    ["  if (drView === 'shop') shopWire();", "  $('#drRobux').onclick = () => {\n    drView = 'robux';\n    renderDraft();\n  };\n  robuxWire(el);\n  if (drView === 'shop') shopWire();"],
    ["x.g === 'code' ?", "x.g === 'robux' ? '<em class=\"gTag\">Robux shop</em>' : x.g === 'code' ?"],
  ],
  'modes/shard-shop.js': [["The Ballon d'Or cards aren't sold here.", "Ballon d'Or players are in the Robux shop."], ["'Free card'", "'Can’t be sold'"]],
  'modes/my-club.js': [['Champions League or League to get 100.', 'Champions League or League to get 100, or get 50 in the Robux shop (in Draft).']],
};
// without the shop: the Ballon d'Or draft is there to look at, but not open yet
const NO_SHOP = {
  'modes/draft.js': [
    ["    tag: '124',", "    tag: 'SOON',"],
    ["if ((draftInv.tokens || 0) < pay) return;", "if (only || (draftInv.tokens || 0) < pay) return;"],
    ["<b>124 guaranteed</b> every draft, same chance for everyone</span>", "<b>Not open yet</b> · everyone in this draft will be 124</span>"],
    ['id="dr1"${tk < cost ?', 'id="dr1"${P.only || tk < cost ?'],
    ['id="dr10"${tk < 10 * cost ?', 'id="dr10"${P.only || tk < 10 * cost ?'],
    ['<span>🎟 ${cost}</span>', "<span>${P.only ? 'Not open yet' : '🎟 ' + cost}</span>"],
    ['<span>🎟 ${10 * cost}</span>', "<span>${P.only ? 'Not open yet' : '🎟 ' + 10 * cost}</span>"],
  ],
};
for (const [f, l] of Object.entries(/^local ON = true/m.test(fs.readFileSync(new URL('../fc/shared/Products.luau', import.meta.url), 'utf8')) ? ROBUX_SHOP : NO_SHOP)) PATCH[f] = [...(PATCH[f] || []), ...l];
// secret codes are checked by the server (port/codes.js); the scrambled codes go into a server script, not into the game
PATCH['modes/draft.js'].push(['// secret codes (they work', '', 'function drDo(n) {']);
PATCH['modes/draft.js'].push(['<span class="ph shirt">', '<span class="ph">']);
const codes = [...read('modes/draft.js').matchAll(/^  '([0-9a-f]{64})': '(\w+)',$/gm)];
if (!codes.length) throw new Error('no secret codes found');
fs.writeFileSync(new URL('../fc/server/Codes.luau', import.meta.url), `-- Made by port/build.mjs from the website's code. The scrambled secret codes and what each one gives\nreturn {\n${codes.map(([, h, k]) => `\t["${h}"] = "${k}",\n`).join('')}}\n`);
// Cards, tokens, shards and ranks belong to the server, which runs this same code. In a player's game (Bank.on) these places ask it instead
const BANK = {
  'teams/squad.js': [
    ['const drSave = () => {\n', 'const drSave = () => {\n  if (Bank.on) return;\n'],
    ['const upgSave = () => {\n', 'const upgSave = () => {\n  if (Bank.on) return;\n'],
  ],
  'ui/flow.js': [["    drTokens(g);", "    drTokens(g, 'match');"], ['  fpBegin();\n', '  fpBegin();\n  if (!pensOnly) Bank.start();\n']],
  'online/matchmaking.js': [['function startGuest() {\n', 'function startGuest() {\n  Bank.start();\n']],
  'modes/head-to-head.js': [
    ['        drTokens(b);', "        drTokens(b, 'division');"],
    ["  if (res === 'W') drTokens(3);", "  if (res === 'W') drTokens(3, 'win');"],
    ['    drTokens(g);', "    drTokens(g, 'match');"],
  ],
  'modes/draft.js': [
    ['  draftInv.tokens = Math.max(0, (draftInv.tokens || 0) + n);\n', '  draftInv.tokens = Math.max(0, (draftInv.tokens || 0) + n);\n  if (Bank.on) Bank.claim(why, n);\n'],
    ['function drDo(n) {\n', `function drDo(n) {
  if (Bank.on) {
    const got = Bank.draft(drPage, n);
    if (got && !$('#draftOv').hidden) drReveal(got);
    return;
  }
`],
    ['  drSave();\n  drReveal(got);\n}', '  drSave();\n  return got;\n}'],
    ["      for (const x of dups) draftInv.cards[x.i].gone = true;\n      draftInv.rp = (draftInv.rp || 0) + dupRp;\n      drSave();\n      e.target.disabled = true;\n      e.target.textContent = `+${dupRp} ⭐", "      e.target.disabled = true;\n      const rp = Bank.dups(dups.map((x) => x.i));\n      e.target.textContent = `+${rp || 0} ⭐"],
    ['25 for winning a League, World Cup or Champions League. Each', '25 for winning a League, World Cup or Champions League (play at least 5 matches yourself for each trophy). Each'],
  ],
  'modes/shard-shop.js': [
    ['function sellCard(i) {\n', 'function sellCard(i) {\n  if (Bank.on) return Bank.sell(i) || 0;\n'],
    ["  shopSure = '';\n  if (!p ||", "  shopSure = '';\n  if (Bank.on) {\n    const r = Bank.buy(shopPool, x.a, x.n);\n    if (!r) renderDraft();\n    else if (!$('#draftOv').hidden) drReveal([r]);\n    return;\n  }\n  if (!p ||"],
    ['  draftInv.cards[r.i].paid = p;\n  drSave();\n  drReveal([r]);', '  draftInv.cards[r.i].paid = p;\n  drSave();\n  return r;'],
    ['export {\n', 'export {\n  shopBuy,\n'],
  ],
  'modes/my-club.js': [
    ['        draftInv.myClub = b.dataset.a;\n        drSave();', '        draftInv.myClub = b.dataset.a;\n        Bank.club(b.dataset.a);'],
    ['    draftInv.myClub = null;\n    drSave();', "    draftInv.myClub = null;\n    Bank.club('');"],
    ['      const v = RP_VAL[cardBase(c)] || 20;\n      if ((c.cnt || 1) > 1) c.cnt--;\n      else c.gone = true;\n      draftInv.rp = (draftInv.rp || 0) + v;\n      drSave();', '      const v = Bank.feed(n);\n      if (!v) return;'],
    ['function upgDo(kind, num) {\n', 'function upgDo(kind, num) {\n  if (Bank.on) {\n    const m = Bank.rank(num);\n    if (!m) return;\n    clubMsg = m;\n    sfx.kick(0.4);\n    renderClub();\n    return;\n  }\n'],
    ['  const P = trPick;\n  if (!P) return;\n', '  const P = trPick;\n  if (!P) return;\n  if (Bank.on) {\n    const m = Bank.train(P.num, Object.entries(P.sel).filter(([, v]) => v > 0).flatMap(([i, v]) => [+i, v]));\n    if (!m) return;\n    trPick = null;\n    clubMsg = m;\n    sfx.kick(0.4);\n    renderClub();\n    return;\n  }\n'],
  ],
};
const source = (f) => {
  // only the photo-sculpted heads use this, and they aren't used here. It is too long for one Studio script
  if (f === 'data/star-sculpts.js') return 'const SCULPTS = {};\nconst HAIRDOS = {};\nexport { HAIRDOS, SCULPTS };\n';
  let s = read(f).replaceAll('import.meta.env.BASE_URL', "''").replaceAll(".normalize('NFD')", '.normalizeText()');
  for (const [a, b, end] of PATCH[f] || []) {
    if (!s.includes(a)) throw new Error(`${f}: nothing to patch for ${a}`);
    if (end) {
      // everything from a up to end
      const i = s.indexOf(a),
        j = s.indexOf(end, i);
      if (j < 0) throw new Error(`${f}: no end ${end}`);
      s = s.slice(0, i) + b + s.slice(j);
    } else s = s.replaceAll(a, b);
  }
  // everything can use First Person's names
  if (/\bfp(\.|[A-Z])/.test(s) && f !== FIRST) s = "import { fp, fpAim, fpBegin, fpCall, fpCam, fpInput, fpKeep, fpSet, fpShoot } from '../game.js';\n" + s;
  const add = (n) => fs.readFileSync(new URL(n, import.meta.url), 'utf8');
  for (const [a, b] of BANK[f] || []) {
    if (s.split(a).length !== 2) throw new Error(`${f}: expected once: ${a}`);
    s = s.replace(a, () => b);
  }
  if (f === 'modes/draft.js') s = "import { CLUB_N, Robux, cardBase, lineups, sellCard, shopBuy } from 'roblox';\n" + s + add('./robux-shop.js') + add('./codes.js') + add('./bank-draft.js');
  if (f === 'modes/my-club.js') s = "import { bankClub, drawShirt, feedCard, isBusy, isCard } from 'roblox';\n" + s + add('./bank-club.js');
  if (/\bBank\./.test(s)) s = "import { Bank } from 'roblox';\n" + s;
  return s;
};
for (const f of order) {
  if (SKIP.has(f)) continue;
  const name = f.replace(/\.js$/, '').replace(/[/-]/g, '_');
  const r = translate(source(f), f, all, { mixed: process.env.CHECK || /^(modes|ui|teams|names|online|core|data)\//.test(f) });
  fs.writeFileSync(`${out}/${name}.luau`, r.code);
  list.push(name);
}
const lua = (l) => '{ ' + l.map((x) => JSON.stringify(x === '$' ? 'S_' : x)).join(', ') + ' }';
fs.writeFileSync(`${out}/_List.luau`, `return {\n\tmodules = ${lua(list)},\n\tstubs = ${lua(stubs)},\n}\n`);
const { css } = await import('./css.mjs');
fs.writeFileSync(`${out}/_Css.luau`, css());
// the page itself: everything in <body>, without scripts
let page = fs.readFileSync(new URL('../../index.html', import.meta.url), 'utf8').match(/<body[^>]*>([\s\S]*)<\/body>/)[1].replace(/<script[\s\S]*?<\/script>/g, '');
for (const [a, b] of [
  ['      <button class="mode" type="button" data-mode="pvp">', '      <button class="mode" type="button" data-mode="fp"><b>First Person</b><span>Be one player and see the match through his eyes. Look around with the mouse, call for the ball and shoot where you look.</span></button>\n      <button class="mode" type="button" data-mode="pvp">'],
  ['      <div class="row" id="diffRow">', '      <div class="row" id="fpRow" hidden><span class="lbl">Your position</span><div class="seg" id="fpSeg"><button type="button" data-v="FWD" aria-pressed="true">Striker</button><button type="button" data-v="MID" aria-pressed="false">Midfielder</button><button type="button" data-v="DEF" aria-pressed="false">Defender</button></div></div>\n      <div class="row" id="diffRow">'],
  ['the other 12 clubs', 'the other 11 clubs'],
  [", or a sure 124 in the Ballon d'Or draft) and", "; the Ballon d'Or draft isn't open yet) and"],
]) {
  if (!page.includes(a)) throw new Error('page: nothing to patch for ' + a);
  page = page.replace(a, b);
}
if (page.includes(']==]')) throw new Error('page text clashes with the Luau quotes');
fs.writeFileSync(`${out}/_Page.luau`, `return [==[${page}]==]\n`);
fs.writeFileSync(`${out}/_list.json`, JSON.stringify({ list, stubs }));
console.log(list.length, 'modules translated,', stubs.length, 'names left for Roblox to provide');
