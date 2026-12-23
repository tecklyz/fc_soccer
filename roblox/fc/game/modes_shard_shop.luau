-- Made from src/modes/shard-shop.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	local LOW_VALUE, SELL_PART, SHOP_PAGE, shopPool, shopOvr, shopQ, shopShown, shopSure, inTeam, sellSure, owned, shopList
	local renderShopList
	-- ----- Star Shard shop: buy exactly the player you want -----
	-- lowest and highest price for each OVR
	-- drafted players below 118 aren't in the shop; this is what they count as when you sell them
	-- every player keeps the same price inside his OVR's range
	Game.shardPrice = function(x)
		local R = JS.at(Game.SHARD_PRICE, x.o)
		if not JS.t(R) then
			return 0
		end
		local h = 2166136261
		for _, ch in JS.each("shard#" .. JS.s(x.a) .. "#" .. JS.s(x.n)) do
			h = JS.imul(JS.bxor(h, JS.m.charCodeAt(ch, 0)), 16777619)
		end
		h = JS.bxor(h, JS.ushr(h, 15))
		local step = (if (x.o or NaN) >= 122 then 500 else (if (x.o or NaN) >= 120 then 100 else 50))
		return JS.add(JS.at(R, 0), math.fmod(JS.ushr(h, 0), (JS.at(R, 1) - JS.at(R, 0)) / step + 1) * step)
	end
	
	-- selling gives back 30% of what he cost (drafted players: 30% of his shop price). Ranking him up doesn't change it
	Game.sellPrice = function(c)
		if not JS.t(c) or JS.t(c.gone) or JS.t(c.free) then
			return 0
		end
		local o = Game.cardBase(c)
		return math.floor(JS.or_(JS.orf((if JS.t(c.paid) then c.paid else Game.shardPrice({ a = c.a, n = c.n, o = o })), function() return JS.at(LOW_VALUE, o) end), 0) * SELL_PART)
	end
	
	-- sells one copy of draft card number i. Returns the shards you get, or 0 if he can't be sold
	Game.sellCard = function(i)
		if JS.t(Game.Bank.on) then
			return JS.or_(Game.Bank.sell(i), 0)
		end
		local c = JS.at(Game.draftInv.cards, i)
		local v = Game.sellPrice(c)
		if not JS.t(v) or JS.t(inTeam(i)) then
			return 0
		end
		if (JS.or_(c.cnt, 1) or NaN) > 1 then
			c.cnt -= 1
		else
			c.gone = true
		end
		Game.draftInv.shards = JS.add(JS.or_(Game.draftInv.shards, 0), v)
		Game.drSave()
		return v
	end
	
	-- the first tap asks, the second one sells. done(shards, name) runs after a sale, redraw after the first tap
	Game.sellWire = function(el, redraw, done)
		el.querySelectorAll(".sell"):forEach(function(b)
			b.onclick = function()
				local i = JS.num(b.dataset.i)
				local c = JS.at(Game.draftInv.cards, i)
				if sellSure ~= i then
					sellSure = i
					redraw()
					return
				end
				sellSure = -1
				local v = Game.sellCard(i)
				if JS.t(v) then
					done(v, JS.orf(Game.nmOf(c.a, c.n), function() return "Number " .. JS.s(c.n) end))
				else
					redraw()
				end
			end
			return b.onclick
		end)
	end
	
	shopList = function()
		local q = JS.m.toLowerCase(JS.m.trim(shopQ))
		return Game.drPool(shopPool):filter(function(x)
			return (if JS.t(JS.at(Game.SHARD_PRICE, x.o)) then not JS.t(shopOvr) or x.o == shopOvr else JS.at(Game.SHARD_PRICE, x.o))
		end):filter(function(x)
			return not JS.t(q) or JS.m.includes(JS.m.toLowerCase(JS.s(Game.nmOf(x.a, x.n)) .. " " .. JS.s(Game.clubOf(x.a).name)), q)
		end):sort(function(x, y) return (if JS.t(y.o - x.o) then y.o - x.o else Game.shardPrice(y) - Game.shardPrice(x)) end)
	end
	
	Game.shopHTML = function()
		return "<div class=\"drTop\"><h2 class=\"drH\">Star Shard shop</h2><span class=\"sub\">Buy exactly the player you want</span></div>\n    <div class=\"shopBar\"><select id=\"shopPool\" aria-label=\"Player pool\">" .. Game.DR_PAGES:map(function(p, i)
			return (if JS.t(p.only) then "" else "<option value=\"" .. JS.s(i) .. "\"" .. (if i == shopPool then " selected" else "") .. ">" .. JS.s(Game.esc(p.name)) .. "</option>")
		end):join("") .. "</select>\n      <select id=\"shopOvr\" aria-label=\"OVR\"><option value=\"0\">All OVRs</option>" .. JS.Object.keys(Game.SHARD_PRICE):reverse():map(function(o)
			return "<option value=\"" .. JS.s(o) .. "\"" .. (if JS.num(o) == shopOvr then " selected" else "") .. ">" .. JS.s(o) .. " OVR</option>"
		end):join("") .. "</select>\n      <input id=\"shopQ\" maxlength=\"30\" placeholder=\"Search player or team\" aria-label=\"Search player or team\" autocomplete=\"off\" spellcheck=\"false\" value=\"" .. JS.s(Game.esc(shopQ)) .. "\"></div>\n    <div id=\"shopList\"></div>\n    <p class=\"sub\">You get " .. JS.s(Game.SHARDS_PER_DRAFT) .. " 💠 for every draft token you spend. The Ballon d'Or cards aren't sold here. The best cards are 124; rank them up in My Club.</p>"
	end
	
	renderShopList = function()
		local L = shopList()
		local have = JS.or_(Game.draftInv.shards, 0)
		Game.S_("#shopList").innerHTML = "<div class=\"drGrid shopGrid\">" .. JS.or_(JS.m.slice(L, 0, shopShown):map(function(x)
			local k = JS.s(x.a) .. "#" .. JS.s(x.n)
			local p = Game.shardPrice(x)
			local own = owned(x)
			return "<div class=\"drCell\">" .. JS.s(Game.dCardHTML(x)) .. "<button type=\"button\" class=\"shopBuy" .. (if shopSure == k then " sure" else "") .. "\" data-k=\"" .. k .. "\"" .. (if JS.t(own) or (have or NaN) < (p or NaN) then " disabled" else "") .. ">" .. (if JS.t(own) then "Owned" else (if shopSure == k then "Tap to confirm" else "💠 " .. JS.s(Game.fmtShards(p)))) .. "</button></div>"
		end):join(""), "<p class=\"sub\">No players found.</p>") .. "</div>" .. (if (JS.len(L) or NaN) > (shopShown or NaN) then "<button type=\"button\" class=\"ibtn shopMore\" id=\"shopMore\">Show more (" .. JS.s(JS.len(L) - shopShown) .. " left)</button>" else "")
		Game.S_("#shopList").querySelectorAll(".shopBuy"):forEach(function(b)
			b.onclick = function()
				local x = L:find(function(q) return JS.s(q.a) .. "#" .. JS.s(q.n) == b.dataset.k end)
				if shopSure == b.dataset.k then
					Game.shopBuy(x)
				else
					shopSure = b.dataset.k
					renderShopList()
				end
			end
			return b.onclick
		end)
		if JS.t(Game.S_("#shopMore")) then
			Game.S_("#shopMore").onclick = function()
				shopShown = JS.add(shopShown, SHOP_PAGE)
				renderShopList()
			end
		end
	end
	
	Game.shopBuy = function(x)
		local p = Game.shardPrice(x)
		shopSure = ""
		if JS.t(Game.Bank.on) then
			local r = Game.Bank.buy(shopPool, x.a, x.n)
			if not JS.t(r) then
				Game.renderDraft()
			elseif not JS.t(Game.S_("#draftOv").hidden) then
				Game.drReveal(JS.arr({ [0] = r }, 1))
			end
			return
		end
		if not JS.t(p) or JS.t(owned(x)) or (JS.or_(Game.draftInv.shards, 0) or NaN) < (p or NaN) then
			Game.renderDraft()
			return
		end
		Game.draftInv.shards -= p
		local r = Game.drAdd(x)
		r.g = "shop"
		JS.at(Game.draftInv.cards, r.i).paid = p
		Game.drSave()
		return r
	end
	
	Game.shopWire = function()
		local change
		change = function(f)
			return function(e)
				f(e.target.value)
				shopShown = SHOP_PAGE
				shopSure = ""
				renderShopList()
			end
		end
		Game.S_("#shopPool").onchange = change(function(v)
			shopPool = JS.num(v)
			return shopPool
		end)
		Game.S_("#shopOvr").onchange = change(function(v)
			shopOvr = JS.num(v)
			return shopOvr
		end)
		Game.S_("#shopQ").oninput = change(function(v)
			shopQ = v
			return shopQ
		end)
		shopSure = ""
		renderShopList()
	end
	
	-- runs once, after every module has its functions
	return function()
		Game.SHARD_PRICE = JS.ordered({
			[118] = JS.arr({ [0] = 150, 600 }, 2),
			[119] = JS.arr({ [0] = 600, 1500 }, 2),
			[120] = JS.arr({ [0] = 1500, 4000 }, 2),
			[121] = JS.arr({ [0] = 4000, 9000 }, 2),
			[122] = JS.arr({ [0] = 9000, 20000 }, 2),
			[123] = JS.arr({ [0] = 20000, 50000 }, 2),
			[124] = JS.arr({ [0] = 50000, 70000 }, 2),
		}, { 118, 119, 120, 121, 122, 123, 124 })
		LOW_VALUE = JS.ordered({ [113] = 50, [114] = 60, [115] = 75, [116] = 90, [117] = 120 }, { 113, 114, 115, 116, 117 })
		SELL_PART = 0.3
		Game.SHARDS_PER_DRAFT = 100
		SHOP_PAGE = 24
		shopPool = 0
		shopOvr = 0
		shopQ = ""
		shopShown = SHOP_PAGE
		shopSure = ""
		inTeam = function(i)
			return JS.Object.values(Game.lineups):some(function(L) return JS.m.includes(JS.Object.values(L), JS.add(100, i)) end)
		end
		sellSure = -1
		Game.sellBtn = function(i)
			local v = Game.sellPrice(JS.at(Game.draftInv.cards, i))
			local team = inTeam(i)
			return "<button type=\"button\" class=\"shopBuy sell" .. (if sellSure == i then " sure" else "") .. "\" data-i=\"" .. JS.s(i) .. "\"" .. (if not JS.t(v) or JS.t(team) then " disabled" else "") .. ">" .. (if not JS.t(v) then "Can’t be sold" else (if JS.t(team) then "In your team" else (if sellSure == i then "Tap to sell · 💠 " .. JS.s(Game.fmtShards(v)) else "Sell · 💠 " .. JS.s(Game.fmtShards(v))))) .. "</button>"
		end
		Game.sellReset = function()
			sellSure = -1
			return sellSure
		end
		Game.fmtShards = function(n) return JS.m.toLocaleString(JS.or_(n, 0), "en-US") end
		owned = function(x)
			return Game.draftInv.cards:some(function(c)
				return not JS.t(c.gone) and c.a == x.a and c.n == x.n and (Game.cardBase(c) or NaN) >= (x.o or NaN)
			end)
		end
	end
end
