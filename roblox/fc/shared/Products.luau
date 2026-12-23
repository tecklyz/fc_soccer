-- The things players can buy with Robux. The whole shop is off: change false to true here and build again to bring it back.
-- While it is off, the Ballon d'Or draft can be seen but isn't open.
local ON = false

-- 1. Publish the game. 2. On create.roblox.com open it, then Monetization > Developer Products, and make these five products
--    with the prices below. 3. Copy each product's id over the 0 here.
-- The price people really pay is the one set on the website; `robux` is only shown until the real price has loaded.
-- While an id is 0, the button gives the item for free in Studio (for testing) and says "Coming soon" in the real game.
local items = {
	p130 = { id = 0, robux = 1000 }, -- 130 OVR player of your choice
	bdo = { id = 0, robux = 500 }, -- Ballon d'Or player of your choice
	ticket = { id = 0, robux = 450 }, -- Ballon d'Or draft ticket (one random Ballon d'Or player)
	shards = { id = 0, robux = 20 }, -- 100,000 Star Shards
	elite = { id = 0, robux = 100 }, -- 50 elite rank-up points
}
return if ON then items else {}
