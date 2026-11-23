local v_u_1 = game:GetService("Debris")
local v_u_2 = game:GetService("RunService")
local v_u_3 = game:GetService("TweenService")
local v_u_4 = require(script.Parent.Parent.CameraShaker)
local v5 = {}
local v_u_6 = Random.new()
local v_u_7 = nil
local v_u_8 = {
	["Count"] = nil,
	["RiseHeight"] = nil,
	["RiseSpeed"] = 10,
	["Spread"] = 7,
	["LaunchInterval"] = 0.1,
	["ParticleScale"] = 0.65,
	["SoundId"] = "rbxassetid://6958700030",
	["SoundVolume"] = 0.45,
	["SoundMaxDistance"] = 120,
	["SoundCleanupDelay"] = 8,
	["LightBrightness"] = 8,
	["LightRange"] = 20,
	["CameraShakeIntensity"] = 0.2,
	["CameraShakeDuration"] = 0.3,
	["CleanupDelay"] = 4,
	["Colors"] = nil,
	["Count"] = NumberRange.new(5, 7),
	["RiseHeight"] = NumberRange.new(10, 16),
	["Colors"] = {
		Color3.fromRGB(255, 49, 49),
		Color3.fromRGB(255, 179, 55),
		Color3.fromRGB(255, 255, 53),
		Color3.fromRGB(105, 255, 79),
		Color3.fromRGB(90, 112, 255),
		Color3.fromRGB(70, 252, 255),
		Color3.fromRGB(193, 85, 255),
		Color3.fromRGB(255, 169, 225),
		Color3.fromRGB(255, 215, 0),
		Color3.fromRGB(135, 206, 235)
	}
}
local function v_u_15(p9) -- name: shuffled
	-- upvalues: (copy) v_u_6
	local v10 = table.clone(p9)
	for v11 = #v10, 2, -1 do
		local v12 = v_u_6:NextInteger(1, v11)
		local v13 = v10[v12]
		local v14 = v10[v11]
		v10[v11] = v13
		v10[v12] = v14
	end
	return v10
end
local function v_u_23(p16, p17, p18, p19) -- name: cloneEmitters
	local v20 = {}
	for _, v21 in p16:GetDescendants() do
		if not v21:IsA("ParticleEmitter") then
			continue
		end
		local v22 = v21:Clone()
		if v21:GetAttribute("Tint") ~= false then
			v22.Color = ColorSequence.new(p18)
		end
		v22.Enabled = p19
		v22.Parent = p17
		table.insert(v20, v22)
	end
	return v20
end
local function v_u_31(p24, p25, p26) -- name: flash
	-- upvalues: (copy) v_u_3, (copy) v_u_1
	if p24.LightBrightness > 0 then
		local v27 = CFrame.new(p25)
		local v28 = p24.Parent
		local v29 = Instance.new("Part")
		v29.Name = "FireworkEffect"
		v29.Size = Vector3.new(0.5, 0.5, 0.5)
		v29.Anchored = true
		v29.CanCollide = false
		v29.CanQuery = false
		v29.CanTouch = false
		v29.Transparency = 1
		v29.CFrame = v27
		v29.Parent = v28
		local v30 = Instance.new("PointLight")
		v30.Color = p26
		v30.Range = p24.LightRange
		v30.Brightness = p24.LightBrightness
		v30.Parent = v29
		v_u_3:Create(v30, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			["Brightness"] = 0
		}):Play()
		v_u_1:AddItem(v29, 1)
	end
end
local function v_u_38(p32, p33) -- name: playSound
	-- upvalues: (copy) v_u_6, (copy) v_u_1
	if p32.SoundId and (p32.SoundId ~= "" and p32.SoundVolume > 0) then
		local v34 = CFrame.new(p33)
		local v35 = p32.Parent
		local v_u_36 = Instance.new("Part")
		v_u_36.Name = "FireworkEffect"
		v_u_36.Size = Vector3.new(0.5, 0.5, 0.5)
		v_u_36.Anchored = true
		v_u_36.CanCollide = false
		v_u_36.CanQuery = false
		v_u_36.CanTouch = false
		v_u_36.Transparency = 1
		v_u_36.CFrame = v34
		v_u_36.Parent = v35
		local v37 = Instance.new("Sound")
		v37.SoundId = p32.SoundId
		v37.Volume = p32.SoundVolume
		v37.RollOffMaxDistance = p32.SoundMaxDistance
		v37.PlaybackSpeed = v_u_6:NextNumber(0.96, 1.04)
		v37.Parent = v_u_36
		v37.Ended:Once(function()
			-- upvalues: (copy) v_u_36
			if v_u_36.Parent then
				v_u_36:Destroy()
			end
		end)
		v37:Play()
		v_u_1:AddItem(v_u_36, p32.SoundCleanupDelay)
	end
end
local function v_u_65(p39, p40) -- name: fireRocket
	-- upvalues: (copy) v_u_23, (copy) v_u_6, (copy) v_u_2, (copy) v_u_38, (copy) v_u_31, (ref) v_u_7, (copy) v_u_4, (copy) v_u_1
	local v41 = p39.Origin
	if typeof(v41) ~= "CFrame" then
		if v41:IsA("BasePart") then
			v41 = v41.CFrame
		elseif v41:IsA("Attachment") then
			v41 = v41.WorldCFrame
		else
			error("Fireworks Origin must be a CFrame, BasePart, or Attachment.")
			v41 = nil
		end
	end
	local v42 = p39.Parent
	local v43 = Instance.new("Part")
	v43.Name = "FireworkEffect"
	v43.Size = Vector3.new(0.5, 0.5, 0.5)
	v43.Anchored = true
	v43.CanCollide = false
	v43.CanQuery = false
	v43.CanTouch = false
	v43.Transparency = 1
	v43.CFrame = v41
	v43.Parent = v42
	local v44 = p39.Effects:FindFirstChild("Launch")
	local v45 = not v44 and {} or v_u_23(v44, v43, p40, true)
	local v46 = p39.RiseHeight
	if typeof(v46) == "NumberRange" then
		v46 = v_u_6:NextNumber(v46.Min, v46.Max)
	end
	local v47 = v46 / p39.RiseSpeed
	local v48 = v_u_6:NextNumber(-p39.Spread, p39.Spread)
	local v49 = v_u_6
	local v50 = -p39.Spread
	local v51 = p39.Spread
	local v52 = Vector3.new(v48, v46, v49:NextNumber(v50, v51))
	local v53 = 0
	while v53 < v47 and v43.Parent do
		v53 = v53 + v_u_2.Heartbeat:Wait()
		local v54 = v53 / v47
		local v55 = 1 - (1 - math.min(v54, 1)) ^ 2
		local v56 = p39.Origin
		if typeof(v56) ~= "CFrame" then
			if v56:IsA("BasePart") then
				v56 = v56.CFrame
			elseif v56:IsA("Attachment") then
				v56 = v56.WorldCFrame
			else
				error("Fireworks Origin must be a CFrame, BasePart, or Attachment.")
				v56 = nil
			end
		end
		v43.CFrame = v56 * CFrame.new(v52 * v55)
	end
	for _, v57 in v45 do
		v57.Enabled = false
	end
	local v58 = p39.Effects:FindFirstChild("Burst")
	if v58 then
		for _, v59 in v_u_23(v58, v43, p40, false) do
			local v60 = (v59:GetAttribute("EmitCount") or 50) * p39.ParticleScale
			local v61 = math.round(v60)
			v59:Emit((math.max(1, v61)))
		end
	end
	v_u_38(p39, v43.Position)
	v_u_31(p39, v43.Position, p40)
	if p39.CameraShakeIntensity > 0 and p39.CameraShakeDuration > 0 then
		local v62
		if v_u_7 then
			v62 = v_u_7
		else
			v_u_7 = v_u_4.new(Enum.RenderPriority.Camera.Value + 1, function(p63)
				local v64 = workspace.CurrentCamera
				if v64 then
					v64.CFrame = v64.CFrame * p63
				end
			end)
			v_u_7:Start()
			v62 = v_u_7
		end
		v62:ShakeOnce(p39.CameraShakeIntensity, 18, 0, p39.CameraShakeDuration, Vector3.new(1, 1, 1), Vector3.new(0, 0, 0))
	end
	v_u_1:AddItem(v43, p39.CleanupDelay)
end
function v5.Play(p66) -- name: Play
	-- upvalues: (copy) v_u_2, (copy) v_u_8, (copy) v_u_6, (copy) v_u_15, (copy) v_u_65
	local v67 = v_u_2:IsClient()
	assert(v67, "ClientEffects.Fireworks can only run on the client")
	local v68
	if p66 then
		v68 = p66.Origin
	else
		v68 = p66
	end
	assert(v68, "Fireworks requires an Origin.")
	local v_u_69 = table.clone(v_u_8)
	for v70, v71 in p66 do
		v_u_69[v70] = v71
	end
	v_u_69.Parent = v_u_69.Parent or workspace
	v_u_69.Effects = v_u_69.Effects or script:WaitForChild("Effects")
	local v72 = #v_u_69.Colors > 0
	assert(v72, "Fireworks requires at least one color.")
	local v73 = v_u_69.Count
	local v74
	if typeof(v73) == "NumberRange" then
		local v75 = v_u_6
		local v76 = v73.Min
		local v77 = math.round(v76)
		local v78 = v73.Max
		v74 = v75:NextInteger(v77, (math.round(v78)))
	else
		v74 = math.round(v73)
	end
	local v79 = v_u_15(v_u_69.Colors)
	for v80 = 1, v74 do
		local v_u_81 = v79[v80] or v_u_69.Colors[v_u_6:NextInteger(1, #v_u_69.Colors)]
		task.delay((v80 - 1) * v_u_69.LaunchInterval, function()
			-- upvalues: (ref) v_u_65, (copy) v_u_69, (copy) v_u_81
			v_u_65(v_u_69, v_u_81)
		end)
	end
end
return v5