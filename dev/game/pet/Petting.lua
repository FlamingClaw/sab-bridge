local v_u_1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("TweenService")
local v_u_4 = game:GetService("Debris")
local v_u_5 = v_u_1.LocalPlayer
local v_u_6 = v2:WaitForChild("SFX")
local v_u_7 = require(v2:WaitForChild("Modules"):WaitForChild("PetInfo"))
local v_u_8 = require(v2.Modules:WaitForChild("PointerUI"))
local v_u_9 = v2:WaitForChild("Remotes"):WaitForChild("PetRequest")
local v_u_10 = require(script.Parent:WaitForChild("Pat"))
local v_u_11 = require(script.Parent.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_12 = v2:WaitForChild("Assets"):WaitForChild("PetTemplates"):WaitForChild("PetHeart")
local v_u_13 = v2:WaitForChild("Assets"):WaitForChild("FinishWaxPrompt")
local v_u_14 = require(script:WaitForChild("Notes"))
local v_u_15 = require(script:WaitForChild("Love"))
local v_u_16 = require(script:WaitForChild("PromptGate"))
local v_u_17 = {}
local v_u_18 = math.random(2, 4)
local v_u_19 = setmetatable({}, {
	["__mode"] = "k"
})
local v_u_20 = {}
local v_u_21 = nil
local function v_u_32(p22) -- name: drawLine
	-- upvalues: (copy) v_u_20, (ref) v_u_21
	local v23 = v_u_20[p22]
	if not v23 or #v23 == 0 then
		v23 = table.clone(p22)
		for v24 = #v23, 2, -1 do
			local v25 = math.random(v24)
			local v26 = v23[v25]
			local v27 = v23[v24]
			v23[v24] = v26
			v23[v25] = v27
		end
		if #v23 > 1 and v23[#v23] == v_u_21 then
			local v28 = #v23
			local v29 = v23[1]
			local v30 = v23[#v23]
			v23[v28] = v29
			v23[1] = v30
		end
		v_u_20[p22] = v23
	end
	local v31 = table.remove(v23)
	v_u_21 = v31
	return v31
end
local function v_u_40(p33) -- name: faceTarget
	-- upvalues: (copy) v_u_5
	local v34 = v_u_5.Character
	local v35
	if v34 then
		v35 = v34:FindFirstChild("HumanoidRootPart")
	else
		v35 = v34
	end
	if v34 then
		v34 = v34:FindFirstChildOfClass("Humanoid")
	end
	if v35 and (v34 and v34.MoveDirection.Magnitude <= 0.1) then
		local v36 = p33.X
		local v37 = v35.Position.Y
		local v38 = p33.Z
		local v39 = Vector3.new(v36, v37, v38)
		if (v39 - v35.Position).Magnitude > 0.2 then
			v35.CFrame = CFrame.lookAt(v35.Position, v39)
		end
	end
end
local function v_u_50(p41) -- name: lovingNote
	-- upvalues: (copy) v_u_5, (copy) v_u_7, (copy) v_u_14, (copy) v_u_32, (copy) v_u_11
	if p41:GetAttribute("OwnerId") == v_u_5.UserId then
		local v42 = p41:GetAttribute("Nickname")
		local v43 = p41:GetAttribute("Pet")
		local v44
		if typeof(v43) == "string" then
			v44 = v_u_7.Pets[v43]
		else
			v44 = false
		end
		if typeof(v42) ~= "string" or v42 == "" then
			v42 = not v44 and "Your pet" or ("Your %*"):format(v44.displayName)
		end
		local v45 = v_u_7.Genders[p41:GetAttribute("Gender")]
		local v_u_46 = {
			["name"] = v42,
			["they"] = not v45 and "they" or v45.they,
			["them"] = not v45 and "them" or v45.them,
			["their"] = not v45 and "their" or v45.their
		}
		local v47
		if typeof(v43) == "string" then
			v47 = v_u_14.BySpecies[v43]
		else
			v47 = false
		end
		if not v47 or math.random() >= v_u_14.SPECIES_CHANCE then
			v47 = v_u_14.General
		end
		local v49 = v_u_32(v47):gsub("{(%a+)}", function(p48)
			-- upvalues: (copy) v_u_46
			return v_u_46[p48] or ""
		end)
		v_u_11.softAlert(v49)
	end
end
function v_u_17.showPat(p51) -- name: showPat
	-- upvalues: (copy) v_u_1, (copy) v_u_5, (copy) v_u_10
	local v52 = v_u_1:GetPlayerByUserId(p51)
	if v52 and (v52 ~= v_u_5 and v52.Character) then
		v_u_10.play(v52.Character)
	end
end
local function v_u_59(p53, p54, p55, p56) -- name: playSound
	-- upvalues: (copy) v_u_6, (copy) v_u_4
	local v57 = v_u_6:FindFirstChild(p53)
	if v57 then
		local v58 = v57:Clone()
		v58.PlaybackSpeed = (p56 or v57.PlaybackSpeed) * (0.94 + math.random() * 0.12)
		if p55 then
			v58.Volume = p55
		end
		v58.Parent = p54
		v58:Play()
		v_u_4:AddItem(v58, 4)
	end
end
local function v_u_66(p60, p61) -- name: floatHeart
	-- upvalues: (copy) v_u_12, (copy) v_u_3, (copy) v_u_4
	local v62 = v_u_12:Clone()
	v62.Adornee = p60
	local v63 = (math.random() - 0.5) * 0.6
	v62.StudsOffsetWorldSpace = Vector3.new(v63, p61, 0)
	v62.Parent = p60
	local v_u_64 = v62:FindFirstChild("Heart")
	local v_u_65 = v_u_64:FindFirstChildOfClass("UIStroke")
	v_u_3:Create(v62, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		["StudsOffsetWorldSpace"] = v62.StudsOffsetWorldSpace + Vector3.new(0, 1.6, 0)
	}):Play()
	task.delay(0.6, function()
		-- upvalues: (ref) v_u_3, (copy) v_u_64, (copy) v_u_65
		v_u_3:Create(v_u_64, TweenInfo.new(0.8), {
			["TextTransparency"] = 1
		}):Play()
		if v_u_65 then
			v_u_3:Create(v_u_65, TweenInfo.new(0.8), {
				["Transparency"] = 1
			}):Play()
		end
	end)
	v_u_4:AddItem(v62, 1.5)
end
local function v_u_72(p67, p68) -- name: wiggle
	local v69 = os.clock()
	while os.clock() - v69 < 0.9 and (p67.model.Parent and not p67.spinning) do
		local v70 = (os.clock() - v69) / 0.9
		local v71 = v70 * 3.141592653589793 * 4
		p67.yaw = p68 + math.sin(v71) * 0.22 * (1 - v70)
		task.wait()
	end
	if not p67.spinning then
		p67.yaw = p68
	end
end
function v_u_17.pet(p73) -- name: pet
	-- upvalues: (copy) v_u_19, (copy) v_u_5, (copy) v_u_40, (copy) v_u_10, (copy) v_u_9, (copy) v_u_7, (copy) v_u_15, (copy) v_u_50, (ref) v_u_18, (copy) v_u_66, (copy) v_u_59, (copy) v_u_72
	local v74 = os.clock()
	if v74 < (v_u_19[p73] or 0) then
		return
	else
		v_u_19[p73] = v74 + 1.2
		local v75 = v_u_5.Character
		local v76
		if v75 then
			v76 = v75:FindFirstChild("HumanoidRootPart")
		else
			v76 = v75
		end
		local v77 = p73.model:FindFirstChild("Body")
		if v77 then
			if not p73.busy then
				p73:stop()
			end
			if v76 then
				p73:face(v76.Position)
			end
			p73:jump(0.5, 0.35)
			p73.pausedUntil = v74 + 2.5
			v_u_40(v77.Position)
			if v75 then
				v_u_10.play(v75)
			end
			task.spawn(function()
				-- upvalues: (ref) v_u_9
				local v78 = v_u_9.InvokeServer
				local v79 = v_u_9
				local v80, v81 = pcall(v78, v79, "pat")
				if not v80 then
					warn((("[PetHandler.Petting] couldn\'t share the pat: %*"):format(v81)))
				end
			end)
			if v_u_7.LoveEnabled then
				if v_u_15.claim(p73) then
					v_u_50(p73.model)
					task.spawn(v_u_15.pat, p73, v77)
				end
			elseif p73.model:GetAttribute("OwnerId") == v_u_5.UserId then
				v_u_18 = v_u_18 - 1
				if v_u_18 <= 0 then
					v_u_18 = math.random(2, 4)
					v_u_50(p73.model)
				end
			end
			v_u_66(v77, p73.model:GetExtentsSize().Y * 0.6 + 0.4)
			v_u_59("PetPurr", v77)
			v_u_59("SquishyPopSound", v77, 0.15, 1.4)
			task.spawn(v_u_72, p73, p73.yaw)
		end
	end
end
function v_u_17.attach(p_u_82) -- name: attach
	-- upvalues: (copy) v_u_15, (copy) v_u_8, (copy) v_u_17, (copy) v_u_13, (copy) v_u_16
	v_u_15.track(p_u_82)
	local v83 = p_u_82.model:FindFirstChild("Body")
	if v83 and not v83:FindFirstChild("PetPrompt") then
		v83.CanQuery = true
		local v84 = Instance.new("ClickDetector")
		v84.Name = "PetClick"
		v84.MaxActivationDistance = 14
		v84.Parent = v83
		v84.MouseClick:Connect(function()
			-- upvalues: (ref) v_u_8, (ref) v_u_17, (copy) p_u_82
			if not v_u_8.isMouseOver() then
				v_u_17.pet(p_u_82)
			end
		end)
		local v85 = v_u_13:Clone()
		v85.Name = "PetPrompt"
		v85.ActionText = "Pet"
		v85.ObjectText = ""
		v85.HoldDuration = 0
		v85.MaxActivationDistance = 7
		v85.KeyboardKeyCode = Enum.KeyCode.Q
		v85.GamepadKeyCode = Enum.KeyCode.ButtonX
		v85.RequiresLineOfSight = false
		v85.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
		v85.Enabled = true
		v85.Parent = v83
		v85.Triggered:Connect(function()
			-- upvalues: (ref) v_u_17, (copy) p_u_82
			v_u_17.pet(p_u_82)
		end)
		v_u_16.add(v85, v84)
	end
end
return v_u_17