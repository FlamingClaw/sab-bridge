local v1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("TweenService")
local v_u_4 = game:GetService("HttpService")
local v_u_5 = game:GetService("Debris")
local v_u_6 = v1.LocalPlayer
local v_u_7 = v2:WaitForChild("Assets"):WaitForChild("PetTemplates"):WaitForChild("PetLoveMeter")
local v_u_8 = v2:WaitForChild("Remotes"):WaitForChild("PetRequest")
local v_u_9 = require(script:WaitForChild("Burst"))
local v_u_10 = require(script:WaitForChild("Status"))
local v_u_11 = {
	["ENABLED"] = require(v2:WaitForChild("Modules"):WaitForChild("PetInfo")).LoveEnabled == true,
	["Status"] = v_u_10,
	["walkers"] = setmetatable({}, {
		["__mode"] = "k"
	})
}
local v_u_12 = setmetatable({}, {
	["__mode"] = "k"
})
local v_u_13 = setmetatable({}, {
	["__mode"] = "k"
})
local v_u_14 = {
	["raw"] = nil,
	["map"] = nil,
	["map"] = {}
}
local v_u_15 = {
	["frame"] = nil,
	["petId"] = nil
}
function v_u_11.get(p16) -- name: get
	-- upvalues: (copy) v_u_6, (copy) v_u_14, (copy) v_u_4
	local v17 = v_u_6:GetAttribute("PetLove")
	if typeof(v17) ~= "string" then
		return 0
	end
	if v17 ~= v_u_14.raw then
		local v18 = v_u_4.JSONDecode
		local v19 = v_u_4
		local v20, v21 = pcall(v18, v19, v17)
		if not v20 or typeof(v21) ~= "table" then
			warn((("[PetHandler.Petting.Love] couldn\'t read PetLove: %*"):format(v21)))
			v21 = {}
		end
		v_u_14.raw = v17
		v_u_14.map = v21
	end
	local v22 = v_u_14.map[p16]
	return tonumber(v22) or 0
end
function v_u_11.ownId(p23) -- name: ownId
	-- upvalues: (copy) v_u_6
	local v24 = p23.model
	local v25 = v24:GetAttribute("PetId")
	if v24:GetAttribute("OwnerId") == v_u_6.UserId and typeof(v25) == "string" then
		return v25
	else
		return nil
	end
end
local function v_u_34(p26, p27, p28) -- name: setMeter
	-- upvalues: (copy) v_u_3
	local v29 = p26:FindFirstChild("Track")
	local v30 = v29:FindFirstChild("Fill")
	local v31 = UDim2.fromScale
	local v32 = p27 / 100
	local v33 = v31(math.clamp(v32, 0, 1), 1)
	v29:FindFirstChild("PercentLabel").Text = ("%*%%"):format((math.floor(p27)))
	if p28 then
		v_u_3:Create(v30, TweenInfo.new(p28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			["Size"] = v33
		}):Play()
	else
		v30.Size = v33
	end
end
local function v_u_40(p35, p36) -- name: showStatus
	-- upvalues: (copy) v_u_10
	local v37, _, v38 = v_u_10.get(p36)
	if not v37 then
		return false
	end
	local v39 = p35:FindFirstChild("Track")
	v39:FindFirstChild("Fill").Size = UDim2.fromScale(v38, 1)
	v39:FindFirstChild("PercentLabel").Text = v_u_10.text(p36)
	return true
end
local function v_u_44(p41) -- name: popHeart
	-- upvalues: (copy) v_u_3
	local v42 = p41:FindFirstChild("Heart")
	local v43 = v42:GetAttribute("BaseSize") or v42.Size
	v42:SetAttribute("BaseSize", v43)
	v42.Size = UDim2.fromScale(v43.X.Scale * 1.35, v43.Y.Scale * 1.35)
	v_u_3:Create(v42, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		["Size"] = v43
	}):Play()
end
local function v_u_59(p45, p46, p47) -- name: meterFor
	-- upvalues: (copy) v_u_13, (copy) v_u_7, (copy) v_u_9, (copy) v_u_3
	local v_u_48 = v_u_13[p45]
	if not (v_u_48 and v_u_48.gui.Parent) then
		local v49 = v_u_7:Clone()
		v49.Adornee = p46
		local v50 = v_u_9.height(p45) + 1.3
		v49.StudsOffsetWorldSpace = Vector3.new(0, v50, 0)
		v49.StudsOffset = Vector3.new(0, 1, 0)
		v49.Parent = p46
		local v51 = v49:FindFirstChild("Holder"):FindFirstChild("Track")
		local v52 = v51:FindFirstChild("Fill")
		local v53 = UDim2.fromScale
		local v54 = p47 / 100
		local v55 = v53(math.clamp(v54, 0, 1), 1)
		v51:FindFirstChild("PercentLabel").Text = ("%*%%"):format((math.floor(p47)))
		v52.Size = v55
		v_u_48 = {
			["gui"] = nil,
			["token"] = 0,
			["gui"] = v49
		}
		v_u_13[p45] = v_u_48
	end
	v_u_48.token = v_u_48.token + 1
	local v_u_56 = v_u_48.token
	local v_u_57 = v_u_48.gui:FindFirstChild("Holder")
	v_u_57.GroupTransparency = 0
	task.delay(2.2, function()
		-- upvalues: (copy) v_u_48, (copy) v_u_56, (ref) v_u_3, (copy) v_u_57
		if v_u_48.token == v_u_56 and v_u_48.gui.Parent then
			local v58 = v_u_3:Create(v_u_57, TweenInfo.new(0.4), {
				["GroupTransparency"] = 1
			})
			v58:Play()
			v58.Completed:Once(function()
				-- upvalues: (ref) v_u_48, (ref) v_u_56
				if v_u_48.token == v_u_56 then
					v_u_48.gui:Destroy()
				end
			end)
		end
	end)
	return v_u_57
end
local function v_u_63(p60) -- name: hideMeter
	-- upvalues: (copy) v_u_13, (copy) v_u_3, (copy) v_u_5
	local v61 = v_u_13[p60]
	if v61 and v61.gui.Parent then
		v_u_13[p60] = nil
		local v62 = v61.gui
		v_u_3:Create(v62:FindFirstChild("Holder"), TweenInfo.new(0.2), {
			["GroupTransparency"] = 1
		}):Play()
		v_u_5:AddItem(v62, 0.25)
	end
end
local function v_u_79(p64, p65, p_u_66, p_u_67) -- name: flyIn
	-- upvalues: (copy) v_u_9, (copy) v_u_3, (copy) v_u_5, (copy) v_u_44, (copy) v_u_34
	local v68 = workspace.CurrentCamera
	local v69 = not v68 and Vector3.new(1, 0, 0) or v68.CFrame.RightVector * Vector3.new(1, 0, 1)
	local v70 = v69.Magnitude <= 0.01 and Vector3.new(1, 0, 0) or v69.Unit
	local v71 = v_u_9.height(p64)
	local v72 = v_u_9.heartAt
	local v73 = v71 * 0.5
	local v74 = v72(p65, Vector3.new(0, v73, 0), 1.1)
	local v75 = v_u_3
	local v76 = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	local v77 = {
		["StudsOffsetWorldSpace"] = nil,
		["StudsOffset"] = Vector3.new(0, 1, 0),
		["Size"] = nil
	}
	local v78 = v71 + 1.3
	v77.StudsOffsetWorldSpace = Vector3.new(0, v78, 0) - v70 * 2
	v77.Size = UDim2.fromScale(0.6, 0.6)
	v75:Create(v74, v76, v77):Play()
	v_u_5:AddItem(v74, 0.47)
	task.delay(0.45, function()
		-- upvalues: (copy) p_u_66, (ref) v_u_44, (ref) v_u_34, (copy) p_u_67
		if p_u_66.Parent then
			v_u_44(p_u_66)
			v_u_34(p_u_66, p_u_67, 0.35)
		end
	end)
end
function v_u_11.claim(p80) -- name: claim
	-- upvalues: (copy) v_u_11, (copy) v_u_12
	if not (v_u_11.ENABLED and v_u_11.ownId(p80)) then
		return false
	end
	local v81 = os.clock()
	if v81 < (v_u_12[p80] or 0) then
		return false
	end
	v_u_12[p80] = v81 + 3
	return true
end
function v_u_11.pat(p82, p83) -- name: pat
	-- upvalues: (copy) v_u_11, (copy) v_u_8, (copy) v_u_63, (copy) v_u_9, (copy) v_u_59, (copy) v_u_40, (copy) v_u_44, (copy) v_u_79
	local v84 = v_u_11.ownId(p82)
	if v84 then
		local v85 = v_u_11.get(v84)
		local v86 = v_u_8.InvokeServer
		local v87 = v_u_8
		local v88, v89 = pcall(v86, v87, "love", v84)
		if v88 then
			if typeof(v89) == "table" and (v89.ok and p83.Parent) then
				if v89.burst then
					v_u_63(p82)
					v_u_9.play(p82, p83)
					return
				elseif v89.loved or v89.resting then
					local v90 = v_u_59(p82, p83, v85)
					v_u_40(v90, v84)
					v_u_44(v90)
				else
					local v91 = v_u_79
					local v92 = v_u_59(p82, p83, v85)
					local v93 = v89.love
					v91(p82, p83, v92, tonumber(v93) or v85)
				end
			else
				return
			end
		else
			warn((("[PetHandler.Petting.Love] love pat failed: %*"):format(v89)))
			return
		end
	else
		return
	end
end
function v_u_11.track(p94) -- name: track
	-- upvalues: (copy) v_u_11
	v_u_11.walkers[p94] = true
end
local function v97() -- name: paintBar
	-- upvalues: (copy) v_u_15, (copy) v_u_40, (copy) v_u_34, (copy) v_u_11
	local v95 = v_u_15.frame
	local v96 = v_u_15.petId
	if v95 and (v96 and (v95.Visible and not v_u_40(v95, v96))) then
		v_u_34(v95, v_u_11.get(v96))
	end
end
function v_u_11.renderBar(p98, p99) -- name: renderBar
	-- upvalues: (copy) v_u_15, (copy) v_u_11, (copy) v_u_40, (copy) v_u_34
	v_u_15.frame = p98
	v_u_15.petId = p99
	local v100 = v_u_11.ENABLED
	if v100 then
		v100 = p99 ~= nil
	end
	p98.Visible = v100
	local v101 = v_u_15.frame
	local v102 = v_u_15.petId
	if v101 and (v102 and (v101.Visible and not v_u_40(v101, v102))) then
		v_u_34(v101, v_u_11.get(v102))
	end
end
v_u_6:GetAttributeChangedSignal("PetLove"):Connect(v97)
v_u_6:GetAttributeChangedSignal("PetLoveTimers"):Connect(v97)
task.spawn(function()
	-- upvalues: (copy) v_u_13, (copy) v_u_11, (copy) v_u_10, (copy) v_u_40, (copy) v_u_15, (copy) v_u_34
	while true do
		repeat
			task.wait(0.5)
			local function v108()
				-- upvalues: (ref) v_u_13, (ref) v_u_11, (ref) v_u_10, (ref) v_u_40, (ref) v_u_15, (ref) v_u_34
				for v103, v104 in v_u_13 do
					local v105 = v_u_11.ownId(v103)
					if not (v104.gui.Parent and v_u_10.get(v105)) then
						continue
					end
					v_u_40(v104.gui:FindFirstChild("Holder"), v105)
				end
				local v106 = v_u_15.frame
				local v107 = v_u_15.petId
				if v106 and (v107 and (v106.Visible and not v_u_40(v106, v107))) then
					v_u_34(v106, v_u_11.get(v107))
				end
			end
			local v109, v110 = pcall(v108)
		until not v109
		warn((("[PetHandler.Petting.Love] status tick failed: %*"):format(v110)))
	end
end)
if v_u_11.ENABLED then
	require(script:WaitForChild("Glow")).init(v_u_11)
end
return v_u_11