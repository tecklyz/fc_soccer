-- The buying side of the Robux shop: prices, Roblox's purchase window, and showing what was bought.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Products = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Products"))
local studio = RunService:IsStudio()
local Robux = {}
local waiting = {}
local noRandom = not studio -- some countries don't allow paid random items; blocked until Roblox says it's fine

function Robux.start(canSave, redraw)
	local remote = ReplicatedStorage:WaitForChild("FCShop")
	Robux.price = function(item) return Products[item].robux end
	-- why this can't be bought right now, or ""
	Robux.blocked = function(item)
		if Products[item].id == 0 then return if studio then "" else "Coming soon" end
		if not canSave then return "Not available" end
		if item == "ticket" and noRandom then return "Not in your region" end
		return ""
	end
	Robux.buy = function(item)
		if Robux.blocked(item) ~= "" then return end
		if Products[item].id == 0 then
			remote:FireServer("test", item)
		else
			MarketplaceService:PromptProductPurchase(Players.LocalPlayer, Products[item].id)
		end
	end
	remote.OnClientEvent:Connect(function(item, state) table.insert(waiting, { item = item, state = state }) end)
	task.spawn(function()
		local ok, policy = pcall(function() return PolicyService:GetPolicyInfoForPlayerAsync(Players.LocalPlayer) end)
		if ok and policy then noRandom = policy.ArePaidRandomItemsRestricted ~= false end
		for _, p in Products do
			if p.id ~= 0 then
				local good, info = pcall(function() return MarketplaceService:GetProductInfo(p.id, Enum.InfoType.Product) end)
				if good and info and info.PriceInRobux then p.robux = info.PriceInRobux end
			end
		end
		redraw()
	end)
end
-- once a frame: shows what the server added to your club
function Robux.tick(Game, Bank)
	if #waiting == 0 then return end
	local list = waiting
	waiting = {}
	for _, p in list do
		Bank.apply(p.state)
		Game.robuxShow(p.item)
	end
end

return Robux
