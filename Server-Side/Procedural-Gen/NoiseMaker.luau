
local floor = math.floor
local sqrt = math.sqrt
local buffer_create = buffer.create
local buffer_readu8 = buffer.readu8
local buffer_writeu8 = buffer.writeu8

local F2 = 0.5 * (math.sqrt(3) - 1)
local G2 = (3 - math.sqrt(3)) / 6
local F3 = 1 / 3
local G3 = 1 / 6

local GRAD_BUFFER = buffer_create(36) 

local gradients = {
	1,1,0, -1,1,0, 1,-1,0, -1,-1,0,
	1,0,1, -1,0,1, 1,0,-1, -1,0,-1,
	0,1,1, 0,-1,1, 0,1,-1, 0,-1,-1
}
for i = 0, 35 do
	buffer.writei8(GRAD_BUFFER, i, gradients[i + 1])
end

local function dot2(gi, x, y)
	local offset = gi * 3
	return buffer.readi8(GRAD_BUFFER, offset) * x + buffer.readi8(GRAD_BUFFER, offset + 1) * y
end

local function dot3(gi, x, y, z)
	local offset = gi * 3
	return buffer.readi8(GRAD_BUFFER, offset) * x + 
		buffer.readi8(GRAD_BUFFER, offset + 1) * y + 
		buffer.readi8(GRAD_BUFFER, offset + 2) * z
end

local Handler = {}
Handler.__index = Handler



function Handler.New(seed)
	local obj = setmetatable({}, Handler)

	local permBuffer = buffer_create(512)      
	local perm12Buffer = buffer_create(512)    

	local rng = Random.new(seed or Random.new(tick()):NextInteger(-2147483648, 2147483647))

	for i = 0, 511 do
		buffer_writeu8(permBuffer, i, i % 256)
	end

	for i = 511, 1, -1 do
		local j = rng:NextInteger(0, i)
		local temp = buffer_readu8(permBuffer, i)
		buffer_writeu8(permBuffer, i, buffer_readu8(permBuffer, j))
		buffer_writeu8(permBuffer, j, temp)
	end

	for i = 0, 511 do
		local val = buffer_readu8(permBuffer, i % 256)
		buffer_writeu8(permBuffer, i, val)
		buffer_writeu8(perm12Buffer, i, val % 12)
	end

	obj._permBuffer = permBuffer
	obj._perm12Buffer = perm12Buffer

	return obj
end

function Handler:Get2DValue(x, y)
	local permBuffer = self._permBuffer
	local perm12Buffer = self._perm12Buffer

	local s = (x + y) * F2
	local i = floor(x + s)
	local j = floor(y + s)

	local t = (i + j) * G2
	local x0 = x - (i - t)
	local y0 = y - (j - t)

	local i1, j1 = x0 > y0 and 1 or 0, x0 > y0 and 0 or 1

	local x1 = x0 - i1 + G2
	local y1 = y0 - j1 + G2
	local x2 = x0 - 1 + 2 * G2
	local y2 = y0 - 1 + 2 * G2

	local ii = i % 256
	local jj = j % 256

	local gi0 = buffer_readu8(perm12Buffer, ii + buffer_readu8(permBuffer, jj))
	local gi1 = buffer_readu8(perm12Buffer, ii + i1 + buffer_readu8(permBuffer, jj + j1))
	local gi2 = buffer_readu8(perm12Buffer, ii + 1 + buffer_readu8(permBuffer, jj + 1))

	local n0, n1, n2 = 0, 0, 0

	local t0 = 0.5 - x0*x0 - y0*y0
	if t0 > 0 then
		t0 = t0 * t0
		n0 = t0 * t0 * dot2(gi0, x0, y0)
	end

	local t1 = 0.5 - x1*x1 - y1*y1
	if t1 > 0 then
		t1 = t1 * t1
		n1 = t1 * t1 * dot2(gi1, x1, y1)
	end

	local t2 = 0.5 - x2*x2 - y2*y2
	if t2 > 0 then
		t2 = t2 * t2
		n2 = t2 * t2 * dot2(gi2, x2, y2)
	end

	return 70 * (n0 + n1 + n2)
end

function Handler:Get3DValue(x, y, z)
	local permBuffer = self._permBuffer
	local perm12Buffer = self._perm12Buffer

	local s = (x + y + z) * F3
	local i = floor(x + s)
	local j = floor(y + s)
	local k = floor(z + s)

	local t = (i + j + k) * G3
	local x0 = x - (i - t)
	local y0 = y - (j - t)
	local z0 = z - (k - t)

	local i1, j1, k1, i2, j2, k2

	if x0 >= y0 then
		if y0 >= z0 then
			i1,j1,k1,i2,j2,k2 = 1,0,0,1,1,0 -- X Y Z order
		elseif x0 >= z0 then
			i1,j1,k1,i2,j2,k2 = 1,0,0,1,0,1 -- X Z Y order
		else
			i1,j1,k1,i2,j2,k2 = 0,0,1,1,0,1 -- Z X Y order
		end
	else -- x0 < y0
		if y0 < z0 then
			i1,j1,k1,i2,j2,k2 = 0,0,1,0,1,1 -- Z Y X order
		elseif x0 < z0 then
			i1,j1,k1,i2,j2,k2 = 0,1,0,0,1,1 -- Y Z X order
		else
			i1,j1,k1,i2,j2,k2 = 0,1,0,1,1,0 -- Y X Z order
		end
	end

	local x1 = x0 - i1 + G3
	local y1 = y0 - j1 + G3
	local z1 = z0 - k1 + G3
	local x2 = x0 - i2 + 2*G3
	local y2 = y0 - j2 + 2*G3
	local z2 = z0 - k2 + 2*G3
	local x3 = x0 - 1 + 3*G3
	local y3 = y0 - 1 + 3*G3
	local z3 = z0 - 1 + 3*G3

	local ii = i % 256
	local jj = j % 256
	local kk = k % 256

	local gi0 = buffer_readu8(perm12Buffer, ii + buffer_readu8(permBuffer, jj + buffer_readu8(permBuffer, kk)))
	local gi1 = buffer_readu8(perm12Buffer, ii + i1 + buffer_readu8(permBuffer, jj + j1 + buffer_readu8(permBuffer, kk + k1)))
	local gi2 = buffer_readu8(perm12Buffer, ii + i2 + buffer_readu8(permBuffer, jj + j2 + buffer_readu8(permBuffer, kk + k2)))
	local gi3 = buffer_readu8(perm12Buffer, ii + 1 + buffer_readu8(permBuffer, jj + 1 + buffer_readu8(permBuffer, kk + 1)))

	local n0, n1, n2, n3 = 0, 0, 0, 0

	local t0 = 0.6 - x0*x0 - y0*y0 - z0*z0
	if t0 > 0 then
		t0 = t0 * t0
		n0 = t0 * t0 * dot3(gi0, x0, y0, z0)
	end

	local t1 = 0.6 - x1*x1 - y1*y1 - z1*z1
	if t1 > 0 then
		t1 = t1 * t1
		n1 = t1 * t1 * dot3(gi1, x1, y1, z1)
	end

	local t2 = 0.6 - x2*x2 - y2*y2 - z2*z2
	if t2 > 0 then
		t2 = t2 * t2
		n2 = t2 * t2 * dot3(gi2, x2, y2, z2)
	end

	local t3 = 0.6 - x3*x3 - y3*y3 - z3*z3
	if t3 > 0 then
		t3 = t3 * t3
		n3 = t3 * t3 * dot3(gi3, x3, y3, z3)
	end

	return 32 * (n0 + n1 + n2 + n3)
end

function Handler:Get2DFBM(x, y, amplitude, frequency, octaveCount, persistence, lacunarity)
	local value = 0
	local maxAmplitude = 0
	local currentAmplitude = amplitude
	local currentFrequency = frequency

	for i = 1, octaveCount do
		if currentAmplitude < 0.001 then break end

		value = value + currentAmplitude * self:Get2DValue(x * currentFrequency, y * currentFrequency)
		maxAmplitude = maxAmplitude + currentAmplitude
		currentAmplitude = currentAmplitude * persistence
		currentFrequency = currentFrequency * lacunarity
	end

	return maxAmplitude > 0 and value / maxAmplitude or 0
end

function Handler:Get2DFBMBatch(offsetX, offsetY, width, height, results, amplitude, frequency, octaveCount, persistence, lacunarity)
	local permBuffer = self._permBuffer
	local perm12Buffer = self._perm12Buffer

	offsetX = offsetX or 0
	offsetY = offsetY or 0

	local octaveParams = {}
	local currentAmplitude = amplitude
	local currentFrequency = frequency
	local maxAmplitude = 0

	for i = 1, octaveCount do
		if currentAmplitude < 0.001 then break end
		octaveParams[i] = {
			amplitude = currentAmplitude,
			frequency = currentFrequency
		}
		maxAmplitude = maxAmplitude + currentAmplitude
		currentAmplitude = currentAmplitude * persistence
		currentFrequency = currentFrequency * lacunarity
	end

	for y = 0, height - 1 do
		for x = 0, width - 1 do
			local value = 0

			for _, params in ipairs(octaveParams) do
				local freqX = (x + offsetX) * params.frequency
				local freqY = (y + offsetY) * params.frequency

				local s = (freqX + freqY) * F2
				local ix = floor(freqX + s)
				local jy = floor(freqY + s)

				local t = (ix + jy) * G2
				local x0 = freqX - (ix - t)
				local y0 = freqY - (jy - t)

				local i1, j1 = x0 > y0 and 1 or 0, x0 > y0 and 0 or 1

				local x1 = x0 - i1 + G2
				local y1 = y0 - j1 + G2
				local x2 = x0 - 1 + 2 * G2
				local y2 = y0 - 1 + 2 * G2

				local ii = ix % 256
				local jj = jy % 256

				local gi0 = buffer_readu8(perm12Buffer, ii + buffer_readu8(permBuffer, jj))
				local gi1 = buffer_readu8(perm12Buffer, ii + i1 + buffer_readu8(permBuffer, jj + j1))
				local gi2 = buffer_readu8(perm12Buffer, ii + 1 + buffer_readu8(permBuffer, jj + 1))

				local n0, n1, n2 = 0, 0, 0

				local t0 = 0.5 - x0*x0 - y0*y0
				if t0 > 0 then
					t0 = t0 * t0
					n0 = t0 * t0 * dot2(gi0, x0, y0)
				end

				local t1 = 0.5 - x1*x1 - y1*y1
				if t1 > 0 then
					t1 = t1 * t1
					n1 = t1 * t1 * dot2(gi1, x1, y1)
				end

				local t2 = 0.5 - x2*x2 - y2*y2
				if t2 > 0 then
					t2 = t2 * t2
					n2 = t2 * t2 * dot2(gi2, x2, y2)
				end

				value = value + params.amplitude * 70 * (n0 + n1 + n2)
			end

			results[y * width + x + 1] = maxAmplitude > 0 and value / maxAmplitude or 0
		end
	end

	return results
end

function Handler:Get2DBatch(offsetX, offsetY, width, height, results, frequency)
	local permBuffer = self._permBuffer
	local perm12Buffer = self._perm12Buffer
	frequency = frequency or 1
	offsetX = offsetX or 0
	offsetY = offsetY or 0

	for y = 0, height - 1 do
		for x = 0, width - 1 do
			local posX = (x + offsetX) * frequency
			local posY = (y + offsetY) * frequency

			local s = (posX + posY) * F2
			local ix = floor(posX + s)
			local jy = floor(posY + s)

			local t = (ix + jy) * G2
			local x0 = posX - (ix - t)
			local y0 = posY - (jy - t)

			local i1, j1 = x0 > y0 and 1 or 0, x0 > y0 and 0 or 1

			local x1 = x0 - i1 + G2
			local y1 = y0 - j1 + G2
			local x2 = x0 - 1 + 2 * G2
			local y2 = y0 - 1 + 2 * G2

			local ii = ix % 256
			local jj = jy % 256

			local gi0 = buffer_readu8(perm12Buffer, ii + buffer_readu8(permBuffer, jj))
			local gi1 = buffer_readu8(perm12Buffer, ii + i1 + buffer_readu8(permBuffer, jj + j1))
			local gi2 = buffer_readu8(perm12Buffer, ii + 1 + buffer_readu8(permBuffer, jj + 1))

			local n0, n1, n2 = 0, 0, 0

			local t0 = 0.5 - x0*x0 - y0*y0
			if t0 > 0 then
				t0 = t0 * t0
				n0 = t0 * t0 * dot2(gi0, x0, y0)
			end

			local t1 = 0.5 - x1*x1 - y1*y1
			if t1 > 0 then
				t1 = t1 * t1
				n1 = t1 * t1 * dot2(gi1, x1, y1)
			end

			local t2 = 0.5 - x2*x2 - y2*y2
			if t2 > 0 then
				t2 = t2 * t2
				n2 = t2 * t2 * dot2(gi2, x2, y2)
			end

			results[y * width + x + 1] = 70 * (n0 + n1 + n2)
		end
	end

	return results
end


return Handler.New()
