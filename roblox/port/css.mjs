// Turns the website's CSS into a Luau table of rules, with shorthand properties split up.
import fs from 'fs';
const dir = new URL('../../src/styles/', import.meta.url), read = (f) => fs.readFileSync(new URL(f, dir), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '');
const split = (s, by = /\s/) => { const o = []; let d = 0, c = ''; for (const ch of s) { if (ch === '(') d++; if (ch === ')') d--; if (!d && by.test(ch)) { if (c) o.push(c); c = ''; } else c += ch; } if (c.trim()) o.push(c.trim()); return o; };
const LEN = /^(-?[\d.]+(px|em|rem|%|vw|vh|vmin|ch)?|0|auto|(calc|min|max|clamp|env|var)\(.*\))$/;
const SIDES = ['top', 'right', 'bottom', 'left'];
const four = (v) => { const p = split(v); return [p[0], p[1] ?? p[0], p[2] ?? p[0], p[3] ?? p[1] ?? p[0]]; };
const COLOR = /^(#|rgb|hsl|transparent|currentcolor|white|black|red|none$|var\(--(?!f-|w|cw|d))/i;
function expand(k, v, o) {
  const put = (a, b) => (o[a] = b);
  if (k === 'margin' || k === 'padding') four(v).forEach((x, i) => put(`${k}-${SIDES[i]}`, x));
  else if (k === 'inset') four(v).forEach((x, i) => put(SIDES[i], x));
  else if (k === 'margin-block' || k === 'margin-inline') { const [a, b = a] = split(v), n = k === 'margin-block' ? ['top', 'bottom'] : ['left', 'right']; put('margin-' + n[0], a); put('margin-' + n[1], b); }
  else if (/^border(-(top|right|bottom|left))?$/.test(k)) {
    const p = split(v), w = p.find((x) => LEN.test(x) && !COLOR.test(x)) ?? (v === 'none' ? '0' : '1px'), c = p.find((x) => COLOR.test(x) && x !== 'none') ?? 'currentcolor';
    for (const s of k === 'border' ? SIDES : [k.slice(7)]) { put(`border-${s}-width`, w); put(`border-${s}-color`, c); }
  } else if (k === 'border-color') four(v).forEach((x, i) => put(`border-${SIDES[i]}-color`, x));
  else if (k === 'border-width') four(v).forEach((x, i) => put(`border-${SIDES[i]}-width`, x));
  else if (k === 'font') {
    if (v === 'inherit') { for (const p of ['font-size', 'font-weight', 'font-family', 'line-height', 'font-style']) put(p, 'inherit'); return; }
    const p = split(v); let i = 0; put('font-weight', '400'); put('font-style', 'normal'); put('line-height', 'normal');
    for (; i < p.length; i++) { if (/^\d00$|^bold$/.test(p[i])) put('font-weight', p[i]); else if (p[i] === 'italic') put('font-style', 'italic'); else break; }
    let d = 0, cut = -1; [...p[i]].forEach((c, n) => { if (c === '(') d++; if (c === ')') d--; if (c === '/' && !d) cut = n; });
    put('font-size', cut < 0 ? p[i] : p[i].slice(0, cut)); if (cut >= 0) put('line-height', p[i].slice(cut + 1));
    put('font-family', p.slice(i + 1).join(' '));
  } else if (k === 'background') {
    const layers = split(v, /,/); put('background-color', 'transparent'); put('background-image', 'none');
    const imgs = [];
    for (const l of layers) for (const t of split(l)) { if (/gradient\(/.test(t)) imgs.push(l.trim()); else if (COLOR.test(t) && t !== 'none' && layers.indexOf(l) === layers.length - 1) put('background-color', t); }
    if (imgs.length) put('background-image', imgs.join(' ;; '));
  } else if (k === 'flex') {
    const p = split(v); if (v === 'none') { put('flex-grow', '0'); put('flex-shrink', '0'); put('flex-basis', 'auto'); return; }
    put('flex-grow', p[0]); put('flex-shrink', p[1] ?? '1'); put('flex-basis', p[2] ?? '0');
  } else if (k === 'gap') { const [a, b = a] = split(v); put('row-gap', a); put('column-gap', b); }
  else if (k === 'place-items') { const [a, b = a] = split(v); put('align-items', a); put('justify-items', b); }
  else if (k === 'overflow') { put('overflow-x', v); put('overflow-y', v); }
  else if (k === 'clip-path' && v.includes('evenodd')) put('--frame', '1');
  else put(k, v);
}
const rules = [], frames = {}; let n = 0;
const SKIP = /:(hover|focus|focus-visible|active)|::-|until-found|^\d|^from|^to$/;
function parse(s, media) {
  let i = 0;
  while (i < s.length) {
    const a = s.indexOf('{', i); if (a < 0) break;
    let head = s.slice(i, a).trim(); while (/^@import[^;]*;/.test(head)) head = head.replace(/^@import[^;]*;\s*/, '');
    let d = 1, j = a + 1; while (d) { if (s[j] === '{') d++; if (s[j] === '}') d--; j++; }
    const body = s.slice(a + 1, j - 1); i = j;
    if (head.startsWith('@media')) { parse(body, head.slice(6).trim()); continue; }
    if (head.startsWith('@')) continue;
    const o = {}, imp = {};
    for (const line of split(body.replace(/\n/g, ' '), /;/)) {
      const c = line.indexOf(':'); if (c < 0) continue;
      const k = line.slice(0, c).trim(); let v = line.slice(c + 1).trim().replace(/\s+/g, ' ');
      const im = /!important$/.test(v); v = v.replace(/\s*!important$/, '');
      if (/^(-webkit|transition|cursor|user-select|touch-action|outline|will-change|accent|mask|perspective|backface)/.test(k)) continue;
      expand(k, v, im ? imp : o);
    }
    for (const sel of split(head.replace(/\n/g, ' '), /,/)) {
      if (SKIP.test(sel)) continue;
      const bare = sel.replace(/:not\(([^)]*)\)/g, ' $1'), sp = (bare.match(/#[\w-]+/g) || []).length * 10000 + (bare.match(/\.[\w-]+|\[[^\]]*\]|:(?!:)[\w-]+/g) || []).length * 100 + (bare.match(/(^|[\s>])[a-z][\w-]*/g) || []).length;
      if (Object.keys(o).length) rules.push([sel.replace(/\s+/g, ' ').trim(), sp * 1000 + n++, media, o]);
      if (Object.keys(imp).length) rules.push([sel.replace(/\s+/g, ' ').trim(), 1e9 + n++, media, imp]);
    }
  }
}
for (const m of read('main.css').matchAll(/@import '\.\/(.+?)'/g)) parse(read(m[1]));
parse(fs.readFileSync(new URL('./roblox.css', import.meta.url), 'utf8').replace(/\/\*[\s\S]*?\*\//g, ''));
const q = JSON.stringify;
export const css = () => 'return {\n' + rules.map(([s, p, m, o]) => `\t{ ${q(s)}, ${p}, ${m ? q(m) : 'nil'}, { ${Object.entries(o).map(([k, v]) => `[${q(k)}] = ${q(v)}`).join(', ')} } },`).join('\n') + '\n}\n';
