/* ---------- Secret codes (takes the place of drCode in modes/draft.js). They work every time, like on the website.
   The server checks the code; the scrambled codes are only in fc/server/Codes, where players can't get at them ---------- */
// what a code lets you choose from
function codeList(k) {
  const L = [];
  if (k === 'p130') {
    for (let n = 1; n <= 16; n++) L.push(['TEC', n]);
    L.push(['GER', 1]);
  } else if (k === 'bdo') L.push(...BDO_PLAYERS.map((p) => [BDO.abbr, p.n]).reverse());
  else L.push(...Object.entries(OVR_STAR), ['BAY', 1]);
  const got = L.map(([a, n]) => ({ a, n, o: fullOvr(a, n), pos: posNat(a, n) }));
  if (k !== 'bdo') got.sort((x, y) => (x.pos === 'GK') - (y.pos === 'GK') || (x.a < y.a ? -1 : 1));
  return got;
}
// on the server: tokens, points and shards
function bankCode() {
  draftInv.tokens = (draftInv.tokens || 0) + 100;
  draftInv.rp = (draftInv.rp || 0) + 1000;
  draftInv.shards = (draftInv.shards || 0) + 100000;
  draftInv.erp = (draftInv.erp || 0) + 500;
  drSave();
}
// on the server: the player you chose with a code
function bankCodePick(k, a, n) {
  const x = codeList(k).find((q) => q.a === a && q.n === n);
  if (!x) return null;
  const r = drAdd(x);
  r.g = 'code';
  r.dup = false; // never offered to be turned into points
  draftInv.cards[r.i].free = true; // free players can't be sold
  drSave();
  return r;
}
let codeWait = false;
function drCode() {
  const code = ($('#drCodeIn').value || '').trim().toLowerCase();
  if (!code || codeWait) return;
  codeWait = true;
  const k = Bank.code(code);
  codeWait = false;
  if ($('#draftOv').hidden) return;
  if (k && k !== 'no') {
    $('#drCodeIn').value = '';
    renderDraft();
  }
  const msg = $('#drCodeMsg');
  if (!k || k === 'no') {
    msg.textContent = k ? "That code doesn't work." : 'Could not check the code. Try again in a moment.';
    msg.className = 'bad';
  } else if (k === 'cur') {
    msg.textContent = 'Code worked: +100,000 💠 Star Shards, +100 🎟 draft tokens, +1,000 ⭐ rank-up points and +500 red elite rank-up points.';
    msg.className = 'ok';
  } else codePick(k);
}
function codePick(k) {
  const L = codeList(k),
    ov = $('#drRevealOv');
  ov.className = 'ov drRev pick';
  show('#drRevealOv', true);
  ov.innerHTML = `<h2 class="drH">Choose your player</h2><div class="revGrid">${L.map((x, i) => `<button type="button" class="pickC" data-i="${i}">${dCardHTML(x)}</button>`).join('')}</div><button type="button" class="ibtn revCancel">Cancel</button>`;
  ov.querySelectorAll('.pickC').forEach(
    (b) =>
      (b.onclick = () => {
        const x = L[+b.dataset.i],
          r = Bank.codePick(x.a, x.n);
        if (r) drReveal([r]);
      }),
  );
  ov.querySelector('.revCancel').onclick = () => show('#drRevealOv', false);
}

export { bankCode, bankCodePick };
