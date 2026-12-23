import { $, ELITE_WIN, show, toMenu } from '../game.js';

/* ---------- Winning a tournament on Roblox: the prize, without the website's trophy scene (used instead of modes/trophy.js) ---------- */
let troph = null;
const endTrophy = () => {},
  trophyPlace = () => {},
  trophyStep = () => {};
function startTrophy(kind, code, idx, reopen) {
  toMenu();
  reopen();
  const p = document.createElement('p');
  p.className = 'clubMsg';
  p.textContent = 'Champions!';
  Bank.cup((won) => {
    p.textContent = won
      ? `Champions! +25 draft tokens and +${ELITE_WIN} elite rank-up points.`
      : 'Champions! There is no prize this time: you have to play at least 5 matches yourself for each trophy.';
  });
  const el = $({ league: '#lgBody', ucl: '#uclBody', wc: '#wcBody' }[kind]);
  el.prepend(p);
}

export { endTrophy, startTrophy, troph, trophyPlace, trophyStep };
