import {
  $,
  FL,
  FW,
  GOAL_T,
  GW,
  assignCtrl,
  ball,
  camera,
  clamp,
  ctrls,
  doPass,
  dxz,
  heightOf,
  kick,
  nearestTo,
  shootAt,
  state,
  striker,
  tagOf,
  teams,
} from '../game.js';

/* ---------- First Person (Roblox only; put after match/human-actions.js by build.mjs) ----------
   You are one player for the whole match and see through his eyes. Teammates play by themselves. */
// yaw: which way you look (0 is towards +x, like a player's facing), pitch: up and down, both in radians.
// on: this match is first person, now: the camera is in his eyes at this moment, last: the last match was first person
const FP_PITCH = -0.32;
const fp = { on: false, now: false, last: false, me: null, yaw: 0, pitch: FP_PITCH, ko: null };
function fpSet(v) {
  fp.on = fp.last = v;
  fp.now = false;
}
function fpTake(p) {
  fp.me = p;
  ctrls[0] = p;
  assignCtrl(p);
  $('#ctrlNum').textContent = tagOf(p);
}
function fpBegin() {
  if (!fp.on) return;
  const role = state.fpRole || 'FWD',
    L = teams[0].players.filter((p) => p.role === role).sort((a, b) => Math.abs(a.f.z) - Math.abs(b.f.z));
  fpTake(role === 'FWD' || !L.length ? striker(teams[0]) : L[0]);
  fp.ko = null;
}
// may the game give you another player? Not in first person, unless yours was sent off
const fpKeep = (p) => fp.on && p.team === 0 && p !== fp.me && !fp.me.off;
function fpInput(sx, sy) {
  const x = Math.cos(fp.yaw),
    z = Math.sin(fp.yaw);
  return { x: x * sy - z * sx, z: z * sy + x * sx };
}
// passes and lobs go where you look
const fpAim = (iw) => (fp.now ? fpInput(0, 1) : iw);
function fpCam(camPos, camLook) {
  fp.now = false;
  if (!fp.on || !['play', 'sp', 'pause'].includes(state.mode) || state.subC) return;
  if (fp.me.off) {
    const n = nearestTo(0, fp.me.pos, true);
    if (n) fpTake(n);
  }
  // a kick-off: face the other goal
  if (state.koLock && state.koLock !== fp.ko) {
    fp.yaw = teams[0].dir > 0 ? 0 : Math.PI;
    fp.pitch = FP_PITCH;
  }
  fp.ko = state.koLock;
  if (state.goalTimer > 0 && state.goalTimer < (state.goalT0 || GOAL_T) - 0.3) return; // the celebration has its own camera
  const p = fp.me,
    x = Math.cos(fp.yaw),
    z = Math.sin(fp.yaw),
    low = p.slide > 0 || p.fallT > 0 || p.dive ? 0.9 : 0;
  const c = Math.cos(fp.pitch);
  camPos.set(p.pos.x + x * 0.12, 1.7 * heightOf(p) - low, p.pos.z + z * 0.12);
  camLook.set(camPos.x + x * c * 10, camPos.y + Math.sin(fp.pitch) * 10, camPos.z + z * c * 10);
  camera.fov = 78;
  fp.now = true;
}
// the shot goes where you look: look up for a high one
function fpShoot(power) {
  const c = fp.me;
  if (!(ball.owner === c || (!ball.owner && dxz(c.pos, ball.pos) < 2.4 && ball.pos.y < 1.6 && c.kickCD <= 0))) return;
  power = Math.max(0.15, power);
  const x = Math.cos(fp.yaw),
    z = Math.sin(fp.yaw),
    gx = c.T.dir * FL - c.pos.x,
    d = x * c.T.dir > 0.05 ? gx / x : -1, // how far along your look the goal line is
    at = c.pos.z + z * d;
  if (d > 0 && d < 60 && Math.abs(at) < GW * 2.5) {
    const high = 1.7 + Math.tan(fp.pitch) * d;
    shootAt(
      c,
      at,
      power,
      (Math.random() - 0.5) * (0.5 + d * 0.05),
      clamp(high - (0.25 + power * 1.5), -1, 3) + (power > 0.92 ? (power - 0.92) * 14 : 0),
    );
  } else {
    const v = 11 + 19 * power;
    kick(c, x * v, clamp(1.5 + power * 4 + fp.pitch * 6, 0.4, 9), z * v, power);
  }
}
// a teammate has the ball: ask him to pass it to you
function fpCall(c) {
  const o = ball.owner;
  if (!o || o.team !== 0 || o === c || o.trick || state.koLock || state.freeze > 0 || state.goalTimer > 0 || o.hold < 0.35) return;
  doPass(o, c);
}

export { fp, fpAim, fpBegin, fpCall, fpCam, fpInput, fpKeep, fpSet, fpShoot };
