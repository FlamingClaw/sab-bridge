local v_u_1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("RunService")
local v_u_4 = v_u_1.LocalPlayer
local v5 = v2:WaitForChild("Modules")
local v_u_6 = require(v5:WaitForChild("PetInfo"))
local v_u_7 = require(v5:WaitForChild("PrettyNumber"))
local v_u_8 = v2:WaitForChild("Assets")
local v_u_9 = v_u_8:WaitForChild("Pets")
local v_u_10 = v_u_8:WaitForChild("PetTemplates")
local v_u_11 = v2:WaitForChild("PetMeadowSpawns")
local v_u_12 = v2:WaitForChild("Remotes"):WaitForChild("PetRequest")
local v_u_13 = require(script.Parent:WaitForChild("Panel"))
local v_u_14 = require(script.Parent:WaitForChild("Walker"))
local v_u_15 = require(script.Parent:WaitForChild("Fx"))
local v_u_16 = require(script.Parent:WaitForChild("Data"))
local v_u_17 = require(script.Parent:WaitForChild("PlotPets"))
local v_u_18 = require(script.Parent:WaitForChild("Adopt"))
local v19 = workspace:WaitForChild("PetMeadow")
local v_u_20 = v19:WaitForChild("SpawnArea")
local v_u_21 = v19:WaitForChild("Stall"):WaitForChild("Label"):WaitForChild("Billboard"):WaitForChild("TimerText")
local v_u_22 = {}
local v_u_23 = {}
local v_u_24 = nil
local v_u_25 = false
local function v_u_30() -- name: randomPoint
	-- upvalues: (copy) v_u_20
	local v26 = v_u_20.Size
	local v27 = (math.random() - 0.5) * v26.X
	local v28 = (math.random() - 0.5) * v26.Z
	local v29 = Vector3.new(v27, 0, v28)
	return (v_u_20.CFrame * CFrame.new(v29)).Position
end
local function v_u_38(p31) -- name: openSpot
	-- upvalues: (copy) v_u_30, (copy) v_u_23
	local v32 = v_u_30()
	local v33 = -1
	for _ = 1, 12 do
		local v34 = v_u_30()
		local v35 = (1 / 0)
		for _, v36 in v_u_23 do
			if v36 == p31 or v36.adopted then
				continue
			end
			local v37 = (((v36.walker.target or v36.walker.position) - v34) * Vector3.new(1, 0, 1)).Magnitude
			v35 = math.min(v35, v37)
		end
		if v35 >= 4.5 then
			return v34
		end
		if v33 >= v35 then
			break
		end
		v32 = v34
		v33 = v35
	end
	return v32
end
function v_u_22.makeModel(p39, p40) -- name: makeModel
	-- upvalues: (copy) v_u_9, (copy) v_u_6, (ref) v_u_24
	local v41 = v_u_9[p39]:Clone()
	local v42 = v_u_6.Variants[p40]
	if v42 then
		v41:ScaleTo(v41:GetScale() * v42.scale)
	end
	v41.Parent = v_u_24
	return v41
end
local function v_u_49(p43) -- name: refreshCard
	-- upvalues: (ref) v_u_25, (copy) v_u_16, (copy) v_u_4, (copy) v_u_6
	local v44 = p43.near and not v_u_25
	if v44 then
		v44 = not p43.adopted
	end
	if v44 then
		local v45 = p43.spawn:GetAttribute("Pet")
		local v46 = p43.spawn:GetAttribute("Variant") or ""
		local v47 = v_u_16.get(v_u_4)
		local v48 = v_u_6.isMaxedFor(v47, v_u_6.maxedGroups(v47), v45, nil)
		p43.billboard:FindFirstChild("Card"):FindFirstChild("BoostLabel").Text = v_u_6.describe(v45, v46) .. (not v48 and "" or ("\n<font color=\"#FFB25A\">%*</font>"):format((v_u_6.capText(v_u_6.capGroup(v45), v47))))
	end
	p43.billboard.Enabled = v44
end
local function v_u_52(p50) -- name: markAdopted
	-- upvalues: (copy) v_u_49
	p50.adopted = true
	p50.prompt.Enabled = false
	v_u_49(p50)
	for _, v51 in p50.model:GetDescendants() do
		if v51:IsA("BasePart") then
			v51.LocalTransparencyModifier = 1
		else
			if not v51:IsA("ParticleEmitter") then
				continue
			end
			v51.Enabled = false
		end
	end
end
local function v_u_59(p53) -- name: adopt
	-- upvalues: (copy) v_u_23, (copy) v_u_15, (copy) v_u_12, (copy) v_u_13
	local v54 = v_u_23[p53]
	if v54 and not v54.adopted then
		v54.prompt.Enabled = false
		local v55 = v_u_12.InvokeServer
		local v56 = v_u_12
		local v57, v58 = pcall(v55, v56, "adopt", p53)
		if not v57 then
			warn((("Pet adopt failed: %*"):format(v58)))
			v58 = nil
		end
		if typeof(v58) ~= "table" or not v58.ok then
			if v_u_23[p53] and not v_u_23[p53].adopted then
				v54.prompt.Enabled = true
			end
			v_u_15.play("FailedSound")
			v_u_15.alert((typeof(v58) ~= "table" or not v58.reason) and "Couldn\'t adopt, try again!" or v58.reason)
			if typeof(v58) == "table" and v58.bagFull then
				v_u_13.promptSpace("owned")
			end
		end
	else
		v_u_15.alert("You already adopted this one!")
	end
end
local function v_u_64(p60) -- name: wander
	-- upvalues: (copy) v_u_4, (copy) v_u_38
	task.wait(math.random() * 7)
	while p60.model.Parent do
		if not (p60.walker:isPaused() or p60.walker:isWalking()) then
			local v61 = p60.walker.position
			local v62 = v_u_4.Character
			if v62 then
				v62 = v62:FindFirstChild("HumanoidRootPart")
			end
			local v63
			if v62 == nil then
				v63 = false
			else
				v63 = ((v62.Position - v61) * Vector3.new(1, 0, 1)).Magnitude <= 8
			end
			if not v63 then
				p60.walker:walkTo(v_u_38(p60), 2 + math.random() * 0.7999999999999998)
			end
		end
		task.wait(7 + math.random() * 5)
	end
end
local function v_u_80(p_u_65) -- name: addSpawn
	-- upvalues: (copy) v_u_6, (copy) v_u_23, (copy) v_u_22, (copy) v_u_14, (copy) v_u_38, (copy) v_u_10, (copy) v_u_15, (copy) v_u_7, (copy) v_u_8, (copy) v_u_59, (copy) v_u_49, (copy) v_u_4, (copy) v_u_52, (copy) v_u_64
	if p_u_65:IsA("Configuration") then
		local v66 = p_u_65:GetAttribute("Pet")
		local v67 = p_u_65:GetAttribute("Variant") or ""
		local v68 = v_u_6.Pets[v66]
		if v68 and not v_u_23[p_u_65.Name] then
			local v69 = v_u_22.makeModel(v66, v67)
			local v70 = v69:WaitForChild("Body")
			local v71 = v_u_14.new(v69, (v_u_38()))
			local v72 = v_u_10.PetPenCard:Clone()
			local v73 = v72:WaitForChild("Card")
			v73:WaitForChild("BoostLabel").Text = v_u_6.describe(v66, v67)
			local v74 = v73:WaitForChild("RarityLabel")
			local v75
			if v67 == "" then
				v75 = v68.rarity
			else
				v75 = ("%* %*"):format(v67, v68.rarity)
			end
			v74.Text = v75
			v_u_15.applyRarity(v74, v68.rarity)
			v73:WaitForChild("PriceLabel").Text = ("$%*"):format((v_u_7(v68.price)))
			local v76 = v69:GetExtentsSize().Y * 0.5 + 3.4
			v72.StudsOffsetWorldSpace = Vector3.new(0, v76, 0)
			v72.Adornee = v70
			v72.Enabled = false
			v72.Parent = v70
			local v77 = v_u_8:WaitForChild("FinishWaxPrompt"):Clone()
			v77.Name = "AdoptPrompt"
			v77.ActionText = ("Adopt  $%*"):format((v_u_7(v68.price)))
			v77.ObjectText = (v67 == "" and "" or ("%* "):format(v67)) .. v68.displayName
			v77.HoldDuration = 0
			v77.MaxActivationDistance = 9
			v77.Enabled = true
			v77.KeyboardKeyCode = Enum.KeyCode.F
			v77.GamepadKeyCode = Enum.KeyCode.ButtonY
			v77.Parent = v70
			local v78 = v70:FindFirstChild("PetPrompt")
			if v78 then
				v78:Destroy()
			end
			local v_u_79 = {
				["spawn"] = nil,
				["model"] = nil,
				["walker"] = nil,
				["billboard"] = nil,
				["prompt"] = nil,
				["adopted"] = false,
				["near"] = false,
				["spawn"] = p_u_65,
				["model"] = v69,
				["walker"] = v71,
				["billboard"] = v72,
				["prompt"] = v77
			}
			v_u_23[p_u_65.Name] = v_u_79
			v77.Triggered:Connect(function()
				-- upvalues: (ref) v_u_59, (copy) p_u_65
				v_u_59(p_u_65.Name)
			end)
			v77.PromptShown:Connect(function()
				-- upvalues: (copy) v_u_79, (ref) v_u_49
				v_u_79.near = true
				v_u_49(v_u_79)
			end)
			v77.PromptHidden:Connect(function()
				-- upvalues: (copy) v_u_79, (ref) v_u_49
				v_u_79.near = false
				v_u_49(v_u_79)
			end)
			if p_u_65:GetAttribute((("A_%*"):format(v_u_4.UserId))) then
				v_u_52(v_u_79)
			else
				v_u_15.sparkle(v71.position + Vector3.new(0, 1, 0), v_u_15.rarityColor(v68.rarity), 18)
				v71:jump(1.4, 0.4)
			end
			task.spawn(v_u_64, v_u_79)
		end
	else
		return
	end
end
local function v_u_83(p81) -- name: removeSpawn
	-- upvalues: (copy) v_u_23, (copy) v_u_15
	local v82 = v_u_23[p81.Name]
	if v82 then
		v_u_23[p81.Name] = nil
		if not v82.adopted then
			v_u_15.sparkle(v82.walker.position + Vector3.new(0, 1, 0), Color3.new(1, 1, 1), 12)
		end
		v82.walker:destroy()
		v82.model:Destroy()
	end
end
function v_u_22.onAdopted(p_u_84, p85, p_u_86, p_u_87, p_u_88) -- name: onAdopted
	-- upvalues: (copy) v_u_23, (copy) v_u_20, (copy) v_u_1, (copy) v_u_4, (copy) v_u_52, (copy) v_u_18, (copy) v_u_16, (copy) v_u_17, (copy) v_u_22, (copy) v_u_14, (copy) v_u_15, (copy) v_u_6, (copy) v_u_10
	local v89 = v_u_23[p85]
	local v90
	if v89 then
		v90 = v89.walker.position
	else
		v90 = v_u_20.Position
	end
	local v91 = v_u_1:GetPlayerByUserId(p_u_84)
	if p_u_84 == v_u_4.UserId then
		if v89 then
			v_u_52(v89)
		end
		v_u_18.show(p_u_87, p_u_88, p_u_86)
	end
	local v92
	if v91 then
		v92 = v_u_16.plot(v91)
	else
		v92 = v91
	end
	if v92 then
		v92 = v92:FindFirstChild("Plate")
	end
	if v91 and v92 then
		local v_u_93 = v_u_17.homeSpot(v91) or v92.Position
		v_u_17.expect(p_u_84, p_u_86)
		local v_u_94 = v_u_22.makeModel(p_u_87, p_u_88)
		local v_u_95 = v_u_14.new(v_u_94, v90)
		v_u_95:jump(2, 0.5)
		v_u_15.sparkle(v90 + Vector3.new(0, 1.5, 0), v_u_15.rarityColor(v_u_6.Pets[p_u_87].rarity), 30)
		local v_u_96 = v_u_10.PetBillboard:Clone()
		v_u_96:WaitForChild("NameLabel").Text = v_u_6.Pets[p_u_87].displayName
		v_u_96:WaitForChild("RarityLabel").Visible = false
		v_u_96:WaitForChild("TimerLabel").Text = ("to %*\'s plot!"):format(v91.DisplayName)
		v_u_96:WaitForChild("TimerLabel").TextColor3 = Color3.new(1, 1, 1)
		v_u_96:WaitForChild("PriceLabel").Visible = false
		local v97 = v_u_94:GetExtentsSize().Y * 0.5 + 2.1
		v_u_96.StudsOffsetWorldSpace = Vector3.new(0, v97, 0)
		v_u_96.MaxDistance = 120
		v_u_96.Parent = v_u_94:WaitForChild("Body")
		local v98 = (v_u_93 - v90).Magnitude / v_u_6.WalkSeconds
		local v_u_99 = math.max(6, v98)
		task.spawn(function()
			-- upvalues: (copy) v_u_94, (copy) v_u_95, (ref) v_u_15
			while v_u_94.Parent and v_u_95:isWalking() do
				v_u_15.sparkle(v_u_95.position + Vector3.new(0, 0.6, 0), Color3.fromRGB(255, 240, 180), 4)
				task.wait(0.35)
			end
		end)
		task.delay(0.5, function()
			-- upvalues: (copy) v_u_95, (copy) v_u_93, (copy) v_u_99, (copy) v_u_96, (ref) v_u_15, (ref) v_u_6, (copy) p_u_87, (copy) v_u_94, (copy) p_u_84, (ref) v_u_4, (copy) p_u_88, (ref) v_u_17, (copy) p_u_86
			v_u_95:walkTo(v_u_93, v_u_99, function()
				-- upvalues: (ref) v_u_96, (ref) v_u_15, (ref) v_u_95, (ref) v_u_6, (ref) p_u_87, (ref) v_u_94, (ref) p_u_84, (ref) v_u_4, (ref) p_u_88, (ref) v_u_17, (ref) p_u_86
				v_u_96:Destroy()
				v_u_15.sparkle(v_u_95.position + Vector3.new(0, 1.5, 0), v_u_15.rarityColor(v_u_6.Pets[p_u_87].rarity), 26)
				v_u_15.play("SquishyPopSound", 1.2, 0.6, v_u_94:FindFirstChild("Body"))
				v_u_95:jump(1.8, 0.45)
				if p_u_84 == v_u_4.UserId then
					v_u_15.alert((("Your %* made it home! %*"):format(v_u_6.Pets[p_u_87].displayName, (v_u_6.describe(p_u_87, p_u_88)))))
				end
				v_u_17.receive(p_u_84, p_u_86, v_u_94, v_u_95)
			end)
		end)
	end
end
function v_u_22.setLabelsHidden(p100) -- name: setLabelsHidden
	-- upvalues: (ref) v_u_25, (copy) v_u_23, (copy) v_u_49
	v_u_25 = p100
	for _, v101 in v_u_23 do
		v_u_49(v101)
	end
end
function v_u_22.current() -- name: current
	-- upvalues: (copy) v_u_23
	local v102 = {}
	for _, v103 in v_u_23 do
		local v104 = {
			["name"] = v103.spawn:GetAttribute("Pet"),
			["variant"] = v103.spawn:GetAttribute("Variant") or "",
			["adopted"] = v103.adopted
		}
		table.insert(v102, v104)
	end
	return v102
end
function v_u_22.secondsToNext() -- name: secondsToNext
	-- upvalues: (copy) v_u_11
	local v105 = v_u_11:GetAttribute("NextSpawnAt")
	if typeof(v105) ~= "number" then
		return 0
	end
	local v106 = v105 - workspace:GetServerTimeNow()
	return math.max(0, v106)
end
function v_u_22.init() -- name: init
	-- upvalues: (ref) v_u_24, (copy) v_u_17, (copy) v_u_22, (copy) v_u_11, (copy) v_u_80, (copy) v_u_83, (copy) v_u_3, (copy) v_u_23, (copy) v_u_21
	v_u_24 = Instance.new("Folder")
	v_u_24.Name = "PetModels"
	v_u_24.Parent = workspace
	v_u_17.setModelMaker(v_u_22.makeModel)
	for _, v107 in v_u_11:GetChildren() do
		task.spawn(v_u_80, v107)
	end
	v_u_11.ChildAdded:Connect(v_u_80)
	v_u_11.ChildRemoved:Connect(v_u_83)
	local v_u_108 = 0
	v_u_3.Heartbeat:Connect(function()
		-- upvalues: (ref) v_u_108, (ref) v_u_23, (ref) v_u_22, (ref) v_u_21
		local v109 = os.clock()
		if v109 >= v_u_108 then
			v_u_108 = v109 + 0.25
			local v110 = workspace:GetServerTimeNow()
			for _, v111 in v_u_23 do
				local v112 = v111.spawn:GetAttribute("ExpiresAt")
				local v113 = v111.billboard:FindFirstChild("TimerLabel", true)
				if not v113 or typeof(v112) ~= "number" then
					continue
				end
				local v114 = v112 - v110
				local v115 = math.floor(v114)
				local v116 = math.max(0, v115)
				v113.Text = ("\226\143\176 %*"):format((string.format("%dm %02ds", v116 // 60, v116 % 60)))
			end
			local v117 = v_u_22.secondsToNext()
			local v118 = math.floor(v117)
			local v119 = math.max(0, v118)
			v_u_21.Text = string.format("New pet in %d:%02d", v119 // 60, v119 % 60)
		end
	end)
end
return v_u_22