"""Joins the translated modules into one file that the luau command can run, for testing outside Roblox."""
import json, pathlib, sys
here, out, test, target = pathlib.Path(__file__).parent, *map(pathlib.Path, sys.argv[1:4])
info = json.loads((out / "_list.json").read_text())
p = ["local JS = (function()\n" + (here / "JS.luau").read_text() + "\nend)()",
     "local DOM = (function()\n" + (here / "DOM.luau").read_text() + "\nend)()(JS, (function()\n" + (out / "_Page.luau").read_text() + "\nend)())",
     "local Css = (function()\n" + (out / "_Css.luau").read_text() + "\nend)()",
     "local Layout = (function()\n" + (here / "Layout.luau").read_text() + "\nend)()(JS, DOM, Css, function(s, size, font, weight) return #s:gsub('[\\128-\\191]', '') * size * (if font == 'display' then 0.5 else 0.56) end)",
     "local Game = { THREE = (function()\n" + (here / "THREE.luau").read_text() + "\nend)()(JS) }",
     "local function try(name, f) local ok, e = xpcall(f, function(m) return tostring(m) .. '\\n' .. debug.traceback() end) if not ok then print('ERROR in ' .. name .. ': ' .. e) end return ok end",
     "local starts = {}",
     "for _, n in " + "{" + ",".join(json.dumps(("S_" if s == "$" else s)) for s in info["stubs"]) + "} do Game[n] = JS.Stub end",
     "Game.Math = JS.Math Game.realReady = function() return false end Game.fetch = JS.Stub Game.devicePixelRatio = 1 Game.heard = {} Game.addEventListener = function(n, f) Game.heard[n] = Game.heard[n] or {} table.insert(Game.heard[n], f) end Game.Path2D = { new = function() return JS.stub() end }"]
for n in info["list"]:
    code = (out / f"{n}.luau").read_text().replace("local JS = require(script.Parent.Parent.JS)\n", "")
    p.append(f"starts[#starts + 1] = {{ '{n}', (function()\n{code}\nend)()(Game) }}")
p.append("for _, s in starts do try(s[1], s[2]) end")
p.append(test.read_text())
target.write_text("\n".join(p))
