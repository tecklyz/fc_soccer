-- The standard SHA-256 scramble, as text. The secret codes are stored like this, so they can be checked but not read.
local rotate, shift, xor, band = bit32.rrotate, bit32.rshift, bit32.bxor, bit32.band
local FIRST, K = {}, {}
do
	local n = 2
	while #K < 64 do
		local prime = true
		for d = 2, math.floor(math.sqrt(n)) do
			if n % d == 0 then prime = false break end
		end
		if prime then
			if #FIRST < 8 then table.insert(FIRST, math.floor(math.sqrt(n) % 1 * 2 ^ 32)) end
			table.insert(K, math.floor(n ^ (1 / 3) % 1 * 2 ^ 32))
		end
		n += 1
	end
end

return function(text: string): string
	local data = text .. "\128" .. string.rep("\0", (55 - #text) % 64) .. string.pack(">I8", #text * 8)
	local h, w = table.clone(FIRST), {}
	for at = 1, #data, 64 do
		for i = 1, 16 do w[i] = string.unpack(">I4", data, at + (i - 1) * 4) end
		for i = 17, 64 do
			local a, b = w[i - 15], w[i - 2]
			w[i] = (w[i - 16] + xor(rotate(a, 7), rotate(a, 18), shift(a, 3)) + w[i - 7] + xor(rotate(b, 17), rotate(b, 19), shift(b, 10))) % 2 ^ 32
		end
		local s = table.clone(h)
		for i = 1, 64 do
			local a, e = s[1], s[5]
			local x = s[8] + xor(rotate(e, 6), rotate(e, 11), rotate(e, 25)) + xor(band(e, s[6]), band(bit32.bnot(e), s[7])) + K[i] + w[i]
			local y = xor(rotate(a, 2), rotate(a, 13), rotate(a, 22)) + xor(band(a, s[2]), band(a, s[3]), band(s[2], s[3]))
			table.remove(s)
			table.insert(s, 1, (x + y) % 2 ^ 32)
			s[5] = (s[5] + x) % 2 ^ 32
		end
		for i = 1, 8 do h[i] = (h[i] + s[i]) % 2 ^ 32 end
	end
	return string.format(string.rep("%08x", 8), unpack(h))
end
