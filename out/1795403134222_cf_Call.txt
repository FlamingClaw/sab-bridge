local v_u_1 = game:GetService("Players")
local v_u_2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("SocialService")
local v_u_4 = v_u_1.LocalPlayer
local v5 = v_u_2:WaitForChild("Modules")
local v_u_6 = require(v5:WaitForChild("CampfireCall"))
local v_u_7 = require(v5:WaitForChild("Unseat"))
local v_u_8 = require(v5:WaitForChild("AdminShowConfig")).Show
local v9 = require(v5:WaitForChild("WeatherConfig"):WaitForChild("Nighttime"):WaitForChild("Layout"))
local v_u_10 = v_u_2:WaitForChild("Remotes"):WaitForChild("CampfireCall")
local v_u_11 = Font.new("rbxasset://fonts/families/ComicNeueAngular.json", Enum.FontWeight.Bold)
local v_u_12 = ColorSequence.new(Color3.fromRGB(255, 210, 110), Color3.fromRGB(255, 120, 40))
local v_u_13 = ColorSequence.new(Color3.fromRGB(222, 216, 208), Color3.fromRGB(176, 168, 158))
local v_u_14 = Color3.fromRGB(122, 114, 106)
local v15 = {}
local v_u_16 = v9.Campfires[1]
local v_u_17 = 0
local v_u_18 = 0
local v_u_19 = 0
local v_u_20 = 0
local v_u_21 = nil
local function v_u_32() -- name: inviteFriends
	-- upvalues: (copy) v_u_3, (copy) v_u_4, (copy) v_u_6, (copy) v_u_1
	local v22 = v_u_3.CanSendGameInviteAsync
	local v23 = v_u_3
	local v24 = v_u_4
	local v25, v26 = pcall(v22, v23, v24)
	if v25 then
		if v26 and not v_u_6.serverFull(v_u_1:GetPlayers(), v_u_1.MaxPlayers) then
			local v27 = v_u_3.PromptGameInvite
			local v28 = v_u_3
			local v29 = v_u_4
			local v30, v31 = pcall(v27, v28, v29)
			if not v30 then
				warn((("[CampfireCall] Couldn\'t open the invite prompt: %*"):format(v31)))
			end
		end
	else
		warn((("[CampfireCall] Invite check failed: %*"):format(v26)))
		return
	end
end
local function v_u_39() -- name: startGuide
	-- upvalues: (ref) v_u_20, (ref) v_u_21, (copy) v_u_16, (copy) v_u_11, (copy) v_u_12, (copy) v_u_6
	v_u_20 = 0
	if v_u_21 then
		v_u_21.anchor:Destroy()
		if v_u_21.from then
			v_u_21.from:Destroy()
		end
		v_u_21 = nil
	end
	local v33 = Instance.new("Part")
	v33.Name = "CampfireCallMarker"
	v33.Anchored = true
	v33.CanCollide = false
	v33.CanQuery = false
	v33.CanTouch = false
	v33.Transparency = 1
	v33.Size = Vector3.new(1, 1, 1)
	v33.CFrame = CFrame.new(v_u_16 + Vector3.new(0, 2, 0))
	local v34 = Instance.new("Attachment")
	v34.Parent = v33
	local v35 = Instance.new("BillboardGui")
	v35.Name = "Marker"
	v35.Size = UDim2.fromOffset(150, 40)
	v35.StudsOffset = Vector3.new(0, 10, 0)
	v35.AlwaysOnTop = true
	v35.LightInfluence = 0
	local v36 = Instance.new("TextLabel")
	v36.Size = UDim2.fromScale(1, 1)
	v36.BackgroundTransparency = 1
	v36.FontFace = v_u_11
	v36.TextScaled = true
	v36.TextColor3 = Color3.fromRGB(255, 226, 160)
	v36.Text = "\240\159\148\165 Campfire"
	local v37 = Instance.new("UIStroke")
	v37.Color = Color3.fromRGB(96, 44, 14)
	v37.Thickness = 2
	v37.Parent = v36
	v36.Parent = v35
	v35.Parent = v33
	local v38 = Instance.new("Beam")
	v38.Attachment1 = v34
	v38.FaceCamera = true
	v38.Width0 = 0.4
	v38.Width1 = 0.8
	v38.Color = v_u_12
	v38.LightEmission = 1
	v38.LightInfluence = 0
	v38.Transparency = NumberSequence.new(0.3)
	v38.Parent = v33
	v33.Parent = workspace
	v_u_21 = {
		["anchor"] = v33,
		["beam"] = v38
	}
	v_u_20 = os.clock() + v_u_6.GuideSeconds
end
local function v_u_43() -- name: goToFire
	-- upvalues: (copy) v_u_4, (copy) v_u_7, (copy) v_u_6, (copy) v_u_16, (ref) v_u_20, (ref) v_u_21
	local v40 = v_u_4.Character
	if v40 then
		local v41 = v_u_4.Character
		local v42
		if v41 then
			v42 = v41:FindFirstChild("HumanoidRootPart")
		else
			v42 = nil
		end
		if v42 then
			v_u_7.release(v40)
			v40:PivotTo(v_u_6.arrival(v_u_16))
			v_u_20 = 0
			if v_u_21 then
				v_u_21.anchor:Destroy()
				if v_u_21.from then
					v_u_21.from:Destroy()
				end
				v_u_21 = nil
			end
			return
		end
	end
end
local function v_u_56(p44, p45, p46) -- name: paint
	-- upvalues: (copy) v_u_13, (copy) v_u_14
	local v47 = p44:FindFirstChild("Face")
	local v48 = p44:FindFirstChild("TextLabel")
	p44.Active = p45
	p44.AutoButtonColor = p45
	local v49 = v47:FindFirstChildOfClass("UIGradient")
	local v50
	if p45 then
		v50 = p46.face
	else
		v50 = v_u_13
	end
	v49.Color = v50
	local v51 = p44:FindFirstChildOfClass("UIStroke")
	local v52
	if p45 then
		v52 = p46.stroke
	else
		v52 = v_u_14
	end
	v51.Color = v52
	local v53 = v48:FindFirstChildOfClass("UIStroke")
	local v54
	if p45 then
		v54 = p46.stroke
	else
		v54 = v_u_14
	end
	v53.Color = v54
	local v55
	if p45 then
		v55 = p46.color
	else
		v55 = v_u_14
	end
	p44.BackgroundColor3 = v55
end
function v15.start() -- name: start
	-- upvalues: (copy) v_u_4, (ref) v_u_17, (ref) v_u_19, (copy) v_u_6, (copy) v_u_1, (copy) v_u_10, (copy) v_u_43, (ref) v_u_18, (copy) v_u_32, (copy) v_u_2, (copy) v_u_8, (copy) v_u_39, (copy) v_u_56, (ref) v_u_21, (copy) v_u_16, (ref) v_u_20
	local v57 = v_u_4:WaitForChild("PlayerGui"):WaitForChild("CampfireScreen"):WaitForChild("Content")
	local v58 = v57:WaitForChild("CallButton")
	local v59 = v57:WaitForChild("GoButton")
	local v60 = v58:WaitForChild("TextLabel")
	local v61 = v59:WaitForChild("TextLabel")
	local v62 = {
		["face"] = v58:WaitForChild("Face"):FindFirstChildOfClass("UIGradient").Color,
		["stroke"] = v58:FindFirstChildOfClass("UIStroke").Color,
		["color"] = v58.BackgroundColor3
	}
	v58.Activated:Connect(function()
		-- upvalues: (ref) v_u_17, (ref) v_u_19, (ref) v_u_4, (ref) v_u_6, (ref) v_u_1, (ref) v_u_10
		local v63 = os.clock()
		if v63 >= v_u_17 and v63 >= v_u_19 and (v_u_4:GetAttribute("CampfireBoost") ~= nil and not v_u_6.seatsFull(v_u_1:GetPlayers())) then
			v_u_19 = v63 + 1
			v_u_10:FireServer()
		end
	end)
	v59.Activated:Connect(v_u_43)
	v_u_10.OnClientEvent:Connect(function(p64, p65)
		-- upvalues: (ref) v_u_17, (ref) v_u_18, (ref) v_u_32, (ref) v_u_2, (ref) v_u_8, (ref) v_u_4, (ref) v_u_6, (ref) v_u_1, (ref) v_u_39
		if p64 == "sent" and type(p65) == "number" then
			v_u_17 = os.clock() + p65
			v_u_18 = os.clock() + 1.5
			task.spawn(v_u_32)
			return
		elseif p64 == "wait" and type(p65) == "number" then
			v_u_17 = os.clock() + p65
		elseif p64 == "guide" and ((v_u_2:GetAttribute(v_u_8.WeatherAttribute) or "") ~= "" and (v_u_4:GetAttribute("CampfireBoost") == nil and not v_u_6.seatsFull(v_u_1:GetPlayers()))) then
			v_u_39()
		end
	end)
	while true do
		local v66 = (v_u_2:GetAttribute(v_u_8.WeatherAttribute) or "") ~= ""
		local v67 = os.clock()
		local v68 = v_u_1:GetPlayers()
		local v69 = v_u_6.seatsFull(v68)
		local v70
		if v66 then
			v70 = v_u_4:GetAttribute("CampfireBoost") ~= nil
			if v70 then
				v70 = not v69
			end
		else
			v70 = v66
		end
		v58.Visible = v70
		if v58.Visible then
			local v71 = v_u_17 - v67
			local v72 = math.ceil(v71)
			local v73 = v_u_56
			local v74
			if v72 <= 0 then
				v74 = v_u_19 <= v67
			else
				v74 = false
			end
			v73(v58, v74, v62)
			local v75
			if v67 < v_u_18 then
				v75 = "Sent! \226\156\147"
			elseif v72 > 0 then
				v75 = string.format("Wait %d:%02d", v72 // 60, v72 % 60)
			else
				v75 = v67 < v_u_19 and "Calling..." or "\240\159\147\163 Call campers"
			end
			v60.Text = v75
		end
		local v76 = v_u_21
		if v76 then
			local v77 = v_u_4.Character
			local v78
			if v77 then
				v78 = v77:FindFirstChild("HumanoidRootPart")
			else
				v78 = nil
			end
			local v79
			if v78 == nil then
				v79 = false
			else
				v79 = (v78.Position - v_u_16).Magnitude <= v_u_6.CloseEnough
			end
			if v66 and (v_u_4:GetAttribute("CampfireBoost") == nil and (not v69 and (v_u_20 > v67 and not v79))) then
				if v78 and (not v76.from or v76.from.Parent ~= v78) then
					if v76.from then
						v76.from:Destroy()
					end
					local v80 = Instance.new("Attachment")
					v80.Name = "CampfireCallFrom"
					v80.Parent = v78
					v76.beam.Attachment0 = v80
					v76.from = v80
				end
			else
				v_u_20 = 0
				if v_u_21 then
					v_u_21.anchor:Destroy()
					if v_u_21.from then
						v_u_21.from:Destroy()
					end
					v_u_21 = nil
				end
			end
		end
		v59.Visible = v_u_21 ~= nil
		if v_u_21 then
			local v81 = v_u_20 - v67
			local v82 = math.ceil(v81)
			v61.Text = ("\240\159\148\165 Go to fire (%*s)"):format((math.max(0, v82)))
		end
		task.wait(0.2)
	end
end
return v15