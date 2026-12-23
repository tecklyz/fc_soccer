-- Made from src/match/ai-player.js by roblox/tools/build.mjs. Change it there, or here if you no longer rebuild from the website's code.
local JS = require(script.Parent.Parent.JS)
local NaN = 0 / 0
return function(Game)
	Game.aiPlayer = function(p, dt)
		local T = p.T
		local dir = T.dir
		local sp = p.speed * (if p.team == 1 then Game.D.spd else 0.97)
		if (p.slide or NaN) > 0 or JS.t(p.off) or JS.t(p.celeb) then
			return
		end
		-- teammates run over to join the scorer
		if (Game.state.goalTimer or NaN) > 0 then
			local h = Game.all:find(function(q) return q.celeb end)
			if JS.t(h) and p.team == h.team and p.role ~= "GK" then
				if Game.dxz(p.pos, h.pos) > 2.2 then
					Game.steer(p, h.pos.x, h.pos.z, p.speed * 0.95, dt)
				else
					Game.accel(p, 0, 0, dt)
				end
				return
			end
		end
		if p.role == "GK" then
			p.square = false
			if JS.t(p.save) then
				Game.saveStep(p, dt)
				return
			end
			p.gkP = nil
			-- with the ball in his hands he turns up the pitch
			if Game.ball.owner == p and JS.t(Game.inHands(p)) then
				p.facing = Game.lerpAngle(p.facing, (if (dir or NaN) > 0 then 0 else math.pi), 1 - math.exp(-5 * dt))
			end
		end
		if (p.stun or NaN) > 0 then
			Game.accel(p, 0, 0, dt)
			return
		end
		if Game.ball.owner == p then
			Game.aiOwner(p, sp, dt)
			return
		end
		if p.role == "GK" then
			Game.aiGK(p, sp, dt)
			return
		end
		local own = Game.ball.owner
		local ours = (if JS.t(own) then own.team == p.team else own)
		local theirs = (if JS.t(own) then own.team ~= p.team else own)
		if (p.expect or NaN) > 0 and not JS.t(own) then
			Game.chaseBall(p, sp, dt)
			return
		end
		if not JS.t(own) and (Game.state.goalTimer or NaN) <= 0 then
			if Game.ranks[JS.key(p.team)][0] == p or JS.t(Game.human[JS.key(p.team)]) and Game.ranks[JS.key(p.team)][0] == Game.ctrls[JS.key(p.team)] and Game.ranks[JS.key(p.team)][1] == p and Game.dxz(p.pos, Game.ball.pos) < 8 then
				Game.chaseBall(p, sp, dt)
				return
			end
		end
		if JS.t(theirs) and (Game.state.freeze or NaN) <= 0 then
			local Mp = Game.ment[JS.key(p.team)]
			-- ultra defensive sits off until the ball crosses halfway; attacking sends a second man to press
			if Game.ranks[JS.key(p.team)][0] == p and not (Mp == 0 and Game.ball.pos.x * dir > 2) then
				-- AI slide tackle: lunge at where the ball carrier is heading
				local sd = Game.dxz(p.pos, own.pos)
				local rate = (if p.team == 1 and not JS.t(Game.human[1]) then JS.or_(({ easy = 0.35, normal = 0.55, hard = 0.8 })[JS.key(Game.state.diff)], 0.55) else 0.3)
				if sd > 1.4 and sd < 3.6 and math.random() < dt * rate then
					local tx = own.pos.x + own.vel.x * 0.22 - p.pos.x
					local tz = own.pos.z + own.vel.z * 0.22 - p.pos.z
					if JS.t(Game.slideTackle(p, { x = tx, z = tz })) then
						return
					end
				end
				Game.steer(p, own.pos.x - dir * 0.8, own.pos.z, sp, dt)
				return
			end
			if Game.ranks[JS.key(p.team)][1] == p and (Mp or NaN) >= 3 and Game.ball.pos.x * dir > -25 then
				Game.steer(p, own.pos.x - dir * 1.4, own.pos.z + (if (p.pos.z or NaN) > (own.pos.z or NaN) then 1.6 else -1.6), sp * 0.95, dt)
				return
			end
			if Game.ranks[JS.key(p.team)][1] == p then
				local gx = -dir * Game.FL
				local vx = gx - Game.ball.pos.x
				local vz = -Game.ball.pos.z
				local m = JS.or_(JS.hypot(vx, vz), 1)
				Game.steer(p, Game.ball.pos.x + vx / m * 7, Game.ball.pos.z + vz / m * 7, sp * 0.9, dt)
				return
			end
		end
		local s = Game.shapeSpot(p, ours)
		Game.steer(p, s.x, s.z, sp * (if JS.t(ours) and p.role == "FWD" then 1 else 0.8), dt)
	end
	
	-- where he belongs when he has nothing else to do
	Game.shapeSpot = function(p, ours)
		local dir = p.T.dir
		-- keep the shape: defenders shift less with the ball than midfielders and forwards
		local ba = Game.ball.pos.x * dir
		local sh = JS.orf(({
			DEF = JS.arr({ [0] = 0.42, 0.4 }, 2),
			MID = JS.arr({ [0] = 0.55, 0.5 }, 2),
			FWD = JS.arr({ [0] = 0.6, 0.55 }, 2),
		})[JS.key(p.role)], function() return JS.arr({ [0] = 0.55, 0.5 }, 2) end)
		local a
		local z
		local M = Game.ment[JS.key(p.team)]
		local mp = Game.MENT_PUSH[JS.key(M)] * Game.mentWeight(p.team, p.role, p.f.z)
		if JS.t(ours) then
			a = p.f.a + 10 + ba * sh[0] + (if p.role == "FWD" then 8 else 0) + mp * 1.1
			z = Game.slotZ(p.f, dir) * (1.15 + (if (M or NaN) >= 3 then 0.12 else 0)) + Game.ball.pos.z * 0.25
			-- the back line steps up behind the attack, the centre backs as far as the halfway line
			if p.role == "DEF" then
				a = math.max(a, Game.lerp(a, -1.5 + math.min(0, mp), Game.smooth(-15, 18, ba)))
			end
			if JS.t(Game.offsideOn) and not JS.t(Game.state.pensOnly) then
				-- forwards wait on the last man's shoulder and now and then set off too early
				local early = (if p.role == "FWD" then math.max(0, math.sin(Game.state.time * 1.2 + p.phase * 2.3) - 0.3) * 3.6 else 0)
				local line = math.max(Game.offLineA(p.team), ba, 0) - 0.7
				if p.role == "FWD" then
					a = math.max(a, math.min(line, ba + 26 + math.min(0, mp)))
				end
				a = (if (a or NaN) > line - 1 then line + early else a)
			end
		else
			a = p.f.a + ba * sh[1] - 3 + mp * 0.8
			-- the back line stays a little behind the ball: high while it's far away, dropping off as it comes closer
			-- and the others stay in front of it: midfield just ahead, forwards ready for the counter-attack
			local back = Game.clamp(ba - 14, -41, -5) + math.min(0, mp)
			a = math.max(a, back + JS.or_(({ MID = 8, FWD = 20 })[JS.key(p.role)], 0))
			z = Game.slotZ(p.f, dir) * (0.8 - (if (M or NaN) <= 1 then 0.1 else 0)) + Game.ball.pos.z * 0.35
		end
		z += math.sin(Game.state.time * 0.6 + p.phase) * 1.6
		return { x = Game.clamp(a, -Game.FL + 6, Game.FL - 5) * dir, z = Game.clamp(z, -Game.FW + 3, Game.FW - 3) }
	end
	
	-- runs once, after every module has its functions
	return function()
	end
end
