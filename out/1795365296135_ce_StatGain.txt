local v_u_1 = require(script.AmountTween)
local v_u_2 = require(script.IconBurst)
local v_u_3 = {}
v_u_3.__index = v_u_3
local function v_u_9(p4) -- name: formatNumber
	local v5 = math.floor(p4 or 0)
	local v6 = math.max(0, v5)
	local v7 = tostring(v6)
	repeat
		local v8
		v7, v8 = string.gsub(v7, "^(-?%d+)(%d%d%d)", "%1,%2")
	until v8 == 0
	return v7
end
local function v_u_11(p10) -- name: formatGenericGain
	-- upvalues: (copy) v_u_9
	return "+" .. v_u_9(p10)
end
local v13 = {
	["Money"] = {
		["BurstImage"] = "rbxassetid://81015325830169",
		["BurstColor"] = nil,
		["PopupColor"] = nil,
		["PopupFormatter"] = nil,
		["BurstColor"] = Color3.new(1, 1, 1),
		["PopupColor"] = Color3.fromRGB(71, 255, 20),
		["PopupFormatter"] = function(p12) -- name: PopupFormatter
			-- upvalues: (copy) v_u_9
			return "+$" .. v_u_9(p12)
		end
	}
}
v_u_3.Presets = v13
function v_u_3.new(p14) -- name: new
	-- upvalues: (copy) v_u_3, (copy) v_u_11, (copy) v_u_1
	local v15 = typeof(p14) == "table"
	assert(v15, "StatGain.new expects a config table")
	local v16 = p14.Root
	if v16 then
		v16 = p14.Root:IsA("Instance")
	end
	assert(v16, "StatGain requires Root")
	local v17 = p14.AmountLabel
	if v17 then
		v17 = p14.AmountLabel:IsA("TextLabel")
	end
	assert(v17, "StatGain requires AmountLabel")
	local v18 = p14.TargetIcon
	if v18 then
		v18 = p14.TargetIcon:IsA("ImageLabel")
	end
	assert(v18, "StatGain requires TargetIcon")
	local v19 = p14.Preset or {}
	local v20 = v_u_3
	local v21 = setmetatable({}, v20)
	v21.Root = p14.Root
	v21.TargetIcon = p14.TargetIcon
	v21.Sound = p14.Sound
	v21.BurstImage = p14.BurstImage or v19.BurstImage
	v21.BurstColor = p14.BurstColor or v19.BurstColor
	v21.PopupColor = p14.PopupColor or (v19.PopupColor or Color3.new(1, 1, 1))
	v21.PopupFormatter = p14.PopupFormatter or (v19.PopupFormatter or v_u_11)
	v21.AmountTween = v_u_1.new(p14.AmountLabel, p14.Formatter, p14.InitialValue or 0)
	return v21
end
function v_u_3.Set(p22, p23) -- name: Set
	p22.AmountTween:Set(p23)
end
function v_u_3.TweenGain(p24, p25, p26) -- name: TweenGain
	-- upvalues: (copy) v_u_2
	if typeof(p25) == "number" and (typeof(p26) == "number" and p25 < p26) then
		v_u_2.Play({
			["Root"] = p24.Root,
			["TargetIcon"] = p24.TargetIcon,
			["Amount"] = p26 - p25,
			["Sound"] = p24.Sound,
			["BurstImage"] = p24.BurstImage,
			["BurstColor"] = p24.BurstColor,
			["PopupColor"] = p24.PopupColor,
			["PopupFormatter"] = p24.PopupFormatter
		})
	end
	p24.AmountTween:TweenGain(p25, p26)
end
function v_u_3.TweenTo(p27, p28) -- name: TweenTo
	p27.AmountTween:TweenTo(p28)
end
function v_u_3.Destroy(p29) -- name: Destroy
	p29.AmountTween:Destroy()
end
return v_u_3