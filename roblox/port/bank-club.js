/* ---------- Rank-ups and training as the server does them (added to modes/my-club.js) ---------- */
const bankHas = (num) => !!draftInv.myClub && Number.isInteger(num) && (num >= 100 ? isCard(num - 100) : num >= 1 && num <= 16);
function bankRank(num) {
  if (!bankHas(num)) return false;
  clubAb = draftInv.myClub;
  clubMsg = '';
  upgDo('rk', num);
  return clubMsg;
}
// sel: [card, how many, card, how many, …]
function bankTrain(num, sel) {
  if (!bankHas(num)) return false;
  clubAb = draftInv.myClub;
  const S = {};
  for (let i = 0; i + 1 < sel.length; i += 2) {
    const c = sel[i],
      v = sel[i + 1];
    if (!isCard(c) || c === num - 100 || isBusy(c) || S[c]) return false;
    if (!Number.isInteger(v) || v < 1 || v > (draftInv.cards[c].cnt || 1)) return false;
    S[c] = v;
  }
  clubMsg = '';
  trPick = { k: upgKey(clubAb, num), num, sel: S };
  trConfirm();
  trPick = null;
  return clubMsg;
}

export { bankRank, bankTrain };
