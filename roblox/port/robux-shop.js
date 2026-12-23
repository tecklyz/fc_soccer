/* ---------- Robux shop (Roblox only; added to the end of modes/draft.js by build.mjs) ---------- */
// what each item gives. Prices and product ids are in fc/shared/Products.luau
const RB_SHARDS = 100000,
  RB_ELITE = 50;
const RB_ITEMS = () => [
  ['p130', '👑', '130 OVR player', 'Choose any of 17 legends. He joins your club at 130, the highest rating.'],
  ['bdo', '🏆', "Ballon d'Or player", `Choose the exact one you want out of ${BDO_PLAYERS.length}. He joins your club at 124.`],
  ['ticket', '🎟', "Ballon d'Or draft ticket", `One draft: a random Ballon d'Or player, 124 OVR. ${rbOdds()}`],
  ['shards', '💠', '100,000 Star Shards', 'Buy exactly the players you want in the Star Shard shop.'],
  ['elite', ELITE_STAR, '50 elite rank-up points', 'It takes 100 of them to take a player from 129 to 130.'],
];
const rbOdds = () => `Each of the ${BDO_PLAYERS.length} players has the same chance: ${(100 / BDO_PLAYERS.length).toFixed(1)}%.`;
// a player you paid for but haven't chosen yet stays here until you do
const rbOwed = (k) => (k === 'p130' ? draftInv.owe130 : k === 'bdo' ? draftInv.oweBdo : 0) || 0;
function rbButton(id) {
  if (rbOwed(id)) return `<button type="button" class="rbBuy pick" data-pick="${id}">Choose player${rbOwed(id) > 1 ? ` (${rbOwed(id)})` : ''}</button>`;
  const no = Robux.blocked(id);
  return `<button type="button" class="rbBuy" data-buy="${id}"${no ? ' disabled' : ''}>${no ? esc(no) : `${fmtShards(Robux.price(id))} Robux`}</button>`;
}
function robuxHTML() {
  return `<div class="drTop"><h2 class="drH">Robux shop</h2><span class="sub">Ready to use in My Club</span></div>
    <div class="rbList">${RB_ITEMS()
      .map(([id, ic, nm, tx]) => `<div class="rbItem"><span class="rbIc">${ic}</span><div class="rbTx"><b>${nm}</b><p>${tx}</p></div>${rbButton(id)}</div>`)
      .join('')}</div>`;
}
function robuxWire(el) {
  el.querySelectorAll('[data-buy]').forEach((b) => (b.onclick = () => Robux.buy(b.dataset.buy)));
  el.querySelectorAll('[data-pick]').forEach((b) => (b.onclick = () => rbPick(b.dataset.pick)));
}
// a paid item arrives (called once for each purchase)
function robuxGive(id) {
  if (id === 'shards') draftInv.shards = (draftInv.shards || 0) + RB_SHARDS;
  else if (id === 'elite') draftInv.erp = (draftInv.erp || 0) + RB_ELITE;
  else if (id === 'ticket') draftInv.bdoT = (draftInv.bdoT || 0) + 1;
  else if (id === 'p130') draftInv.owe130 = (draftInv.owe130 || 0) + 1;
  else if (id === 'bdo') draftInv.oweBdo = (draftInv.oweBdo || 0) + 1;
  else return;
  drSave();
}
// your screen after the server added something you bought
function robuxShow(id) {
  if ($('#draftOv').hidden) return;
  renderDraft();
  if (rbOwed(id) && $('#drRevealOv').hidden) rbPick(id);
}
// the server hands over the player you chose
function bankPick(k, a, n) {
  if ((k !== 'p130' && k !== 'bdo') || !rbOwed(k)) return null;
  const x = rbList(k).find((q) => q.a === a && q.n === n);
  if (!x) return null;
  if (k === 'p130') draftInv.owe130--;
  else draftInv.oweBdo--;
  const r = drAdd(x),
    c = draftInv.cards[r.i];
  c.free = true; // players bought with Robux can't be sold for shards
  if (k === 'p130') {
    upg[cardKey(c)] = { tr: 0, rk: 5, el: 1 }; // fully ranked up: 130
    upgSave();
    r.o = 130;
  }
  r.g = 'robux';
  r.dup = false; // never offered to be turned into points
  drSave();
  return r;
}
function rbList(k) {
  const L = [];
  if (k === 'p130') {
    for (let n = 1; n <= 16; n++) L.push(['TEC', n]);
    L.push(['GER', 1]);
  } else L.push(...BDO_PLAYERS.map((p) => [BDO.abbr, p.n]).reverse());
  return L.map(([a, n]) => ({ a, n, o: fullOvr(a, n), pos: posNat(a, n) }));
}
function rbPick(k) {
  const L = rbList(k),
    show130 = k === 'p130' ? 130 : 124,
    ov = $('#drRevealOv');
  ov.className = 'ov drRev pick';
  show('#drRevealOv', true);
  ov.innerHTML = `<h2 class="drH">Choose your player</h2><div class="revGrid">${L.map((x, i) => `<button type="button" class="pickC" data-i="${i}">${dCardHTML(x, '', show130)}</button>`).join('')}</div><button type="button" class="ibtn revCancel">Choose later</button>`;
  ov.querySelectorAll('.pickC').forEach(
    (b) =>
      (b.onclick = () => {
        if (!rbOwed(k)) return;
        const x = L[+b.dataset.i],
          r = Bank.pick(k, x.a, x.n);
        if (r) drReveal([r]);
      }),
  );
  ov.querySelector('.revCancel').onclick = () => {
    show('#drRevealOv', false);
    renderDraft();
  };
}

export { bankPick, robuxGive, robuxShow };
