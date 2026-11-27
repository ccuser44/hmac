local ffi = require("ffi")
local bit = bit32 or bit or require("bit")

local PAD_SIZE = 64

local function xor(data, n, size)
	n = bit.bor(n, bit.lshift(n, 8))
	local buff = ffi.new("unsigned short[?]", size / 2)
	ffi.copy(buff, data, math.min(#data, size))

	for i = 0, size / 2 - 1 do
		buff[i] = bit.bxor(buff[i], n)
	end

	return ffi.string(buff, size)
end

return function(f, data, salt, size)
	size = size or PAD_SIZE

	if #salt > size then
		salt = f(salt)
	end

	return f(xor(salt, 0x5C) .. f(xor(salt, 0x36) .. data))
end
