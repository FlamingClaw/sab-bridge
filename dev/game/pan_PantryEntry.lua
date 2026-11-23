local v_u_1 = game:GetService("ContextActionService")
local v2 = game:GetService("Players")
local v3 = game:GetService("ReplicatedStorage")
local v_u_4 = v2.LocalPlayer
local v5 = v_u_4.PlayerGui:WaitForChild("MainGui")
local v_u_6 = require(v3:WaitForChild("Modules"):WaitForChild("PantryShapes"))
local v_u_7 = v5:WaitForChild("PantryHandButton")
local v_u_8 = v_u_7:WaitForChild("Label")
local v9 = {}
local v_u_10 = nil
local v_u_11 = false
local function v_u_17() -- name: refreshLabel
	-- upvalues: (copy) v_u_4, (copy) v_u_8, (copy) v_u_7
	local v12 = v_u_4:GetAttribute("PantryCount") or 0
	local v13 = v_u_4:GetAttribute("PantrySize") or 6
	local v14 = v13 <= v12
	local v15 = v_u_8
	local v16
	if v14 then
		v16 = ("Pantry full %*/%*"):format(v12, v13)
	else
		v16 = ("+ Pantry %*/%*"):format(v12, v13)
	end
	v15.Text = v16
	v_u_7.Active = not v14
	v_u_7.AutoButtonColor = not v14
	v_u_7.BackgroundTransparency = v14 and 0.45 or 0
end
local function v_u_25(p18) -- name: setHandShown
	-- upvalues: (ref) v_u_11, (copy) v_u_7, (copy) v_u_4, (copy) v_u_8, (copy) v_u_1, (ref) v_u_10
	if p18 == v_u_11 then
		return
	else
		v_u_11 = p18
		v_u_7.Visible = p18
		if p18 then
			local v19 = v_u_4:GetAttribute("PantryCount") or 0
			local v20 = v_u_4:GetAttribute("PantrySize") or 6
			local v21 = v20 <= v19
			local v22 = v_u_8
			local v23
			if v21 then
				v23 = ("Pantry full %*/%*"):format(v19, v20)
			else
				v23 = ("+ Pantry %*/%*"):format(v19, v20)
			end
			v22.Text = v23
			v_u_7.Active = not v21
			v_u_7.AutoButtonColor = not v21
			v_u_7.BackgroundTransparency = v21 and 0.45 or 0
			v_u_1:BindAction("PantryHandButton", function(_, p24)
				-- upvalues: (ref) v_u_7, (ref) v_u_10
				if p24 ~= Enum.UserInputState.Begin then
					return Enum.ContextActionResult.Pass
				end
				if v_u_7.Active then
					v_u_10.pantryAdd(v_u_7)
				end
				return Enum.ContextActionResult.Sink
			end, false, Enum.KeyCode.DPadDown)
		else
			v_u_1:UnbindAction("PantryHandButton")
		end
	end
end
local function v_u_28() -- name: setupHandButton
	-- upvalues: (copy) v_u_7, (ref) v_u_10, (copy) v_u_4, (copy) v_u_17, (copy) v_u_25
	v_u_7.Activated:Connect(function()
		-- upvalues: (ref) v_u_7, (ref) v_u_10
		if v_u_7.Active then
			v_u_10.pantryAdd(v_u_7)
		end
	end)
	v_u_4:GetAttributeChangedSignal("PantryCount"):Connect(v_u_17)
	v_u_4:GetAttributeChangedSignal("PantrySize"):Connect(v_u_17)
	task.spawn(function()
		-- upvalues: (ref) v_u_25, (ref) v_u_4, (ref) v_u_10
		while true do
			task.wait(0.3)
			local v26 = v_u_25
			local v27 = v_u_4:GetAttribute("SquishyEquipped") ~= nil and not v_u_4:GetAttribute("InTutorial")
			if v27 then
				v27 = v_u_10.freeCount() == 0
			end
			v26(v27)
		end
	end)
end
local function v_u_34(p_u_29) -- name: setupPrompt
	-- upvalues: (copy) v_u_4
	local v30 = workspace:FindFirstChild("Plots")
	if v30 then
		local v31 = v_u_4
		v30 = v30:FindFirstChild((tostring(v31:GetAttribute("PlotNumber"))))
	end
	local v32
	if v30 == nil then
		v32 = false
	else
		v32 = p_u_29:IsDescendantOf(v30)
	end
	if v32 then
		local function v33() -- name: refresh
			-- upvalues: (copy) p_u_29, (ref) v_u_4
			p_u_29.ActionText = "Put in Pantry"
			p_u_29.Enabled = v_u_4:GetAttribute("SquishyEquipped") ~= nil
		end
		p_u_29.ActionText = "Put in Pantry"
		p_u_29.Enabled = v_u_4:GetAttribute("SquishyEquipped") ~= nil
		v_u_4:GetAttributeChangedSignal("SquishyEquipped"):Connect(v33)
	else
		p_u_29.MaxActivationDistance = 0
	end
end
local function v_u_38() -- name: setupShelf
	-- upvalues: (copy) v_u_34
	local v35 = workspace:WaitForChild("Plots")
	v35.DescendantAdded:Connect(function(p36)
		-- upvalues: (ref) v_u_34
		if p36:IsA("ProximityPrompt") and p36.Name == "PantryPrompt" then
			task.defer(v_u_34, p36)
		end
	end)
	for _, v37 in v35:GetDescendants() do
		if not v37:IsA("ProximityPrompt") or v37.Name ~= "PantryPrompt" then
			continue
		end
		v_u_34(v37)
	end
end
function v9.init(p39) -- name: init
	-- upvalues: (ref) v_u_10, (copy) v_u_7, (copy) v_u_6, (copy) v_u_28, (copy) v_u_38
	v_u_10 = p39
	v_u_7.Visible = false
	if v_u_6.HandButton then
		v_u_28()
	end
	if v_u_6.Shelf then
		task.spawn(v_u_38)
	end
end
return v9