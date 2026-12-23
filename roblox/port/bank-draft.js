/* ---------- What the server is asked to do with your cards (added to modes/draft.js). Everything a player sends is checked ---------- */
const isCard = (i) => Number.isInteger(i) && i >= 0 && i < draftInv.cards.length && !draftInv.cards[i].gone;
const isBusy = (i) => Object.values(lineups).some((L) => Object.values(L).includes(100 + i));
function bankDraft(pg, n) {
  if (!Number.isInteger(pg) || pg < 0 || pg >= DR_PAGES.length || (n !== 1 && n !== 10)) return null;
  drPage = pg;
  return drDo(n) || null;
}
function bankBuy(pg, a, n) {
  if (!Number.isInteger(pg) || pg < 0 || pg >= DR_PAGES.length || DR_PAGES[pg].only) return null;
  const x = drPool(pg).find((q) => q.a === a && q.n === n);
  return (x && shopBuy(x)) || null;
}
const bankSell = (i) => (isCard(i) ? sellCard(i) : 0);
// extra copies from a draft become rank-up points. There must still be another copy of the same player
function dupPoints(list) {
  let got = 0;
  for (const i of list) {
    if (!isCard(i) || isBusy(i)) continue;
    const c = draftInv.cards[i];
    if (c.free || !draftInv.cards.some((q, k) => k !== i && !q.gone && q.a === c.a && q.n === c.n)) continue;
    got += RP_VAL[cardBase(c)] || 20;
    c.gone = true;
  }
  draftInv.rp = (draftInv.rp || 0) + got;
  drSave();
  return got;
}
function feedCard(n) {
  if (!isCard(n - 100) || isBusy(n - 100)) return 0;
  const c = draftInv.cards[n - 100],
    v = RP_VAL[cardBase(c)] || 20;
  if ((c.cnt || 1) > 1) c.cnt--;
  else c.gone = true;
  draftInv.rp = (draftInv.rp || 0) + v;
  drSave();
  return v;
}
function bankClub(a) {
  if (a && !CLUBS.slice(0, CLUB_N).some((c) => c.abbr === a)) return false;
  draftInv.myClub = a || null;
  drSave();
  return true;
}

export { bankBuy, bankClub, bankDraft, bankSell, dupPoints, feedCard, isBusy, isCard };
