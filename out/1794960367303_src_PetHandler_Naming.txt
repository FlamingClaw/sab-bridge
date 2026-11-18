local v1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("TweenService")
local v_u_4 = v1.LocalPlayer
local v5 = v_u_4:WaitForChild("PlayerGui"):WaitForChild("MainGui")
local v6 = v2:WaitForChild("Modules")
local v_u_7 = require(v6:WaitForChild("PetInfo"))
local v_u_8 = require(v6:WaitForChild("PrettyNumber"))
local v_u_9 = require(v6:WaitForChild("ShopProducts"))
local v_u_10 = v2:WaitForChild("Remotes"):WaitForChild("PetRequest")
local v_u_11 = require(script.Parent.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_12 = require(script.Parent:WaitForChild("Fx"))
local v_u_13 = require(script.Parent:WaitForChild("Data"))
local v_u_14 = v5:WaitForChild("PetNameGui")
local v_u_15 = v_u_14:WaitForChild("UIScale")
local v_u_16 = v_u_14:WaitForChild("Viewport")
local v_u_17 = v_u_14:WaitForChild("Title")
local v_u_18 = v_u_14:WaitForChild("SubLabel")
local v_u_19 = v_u_14:WaitForChild("BoxFrame"):WaitForChild("NameBox")
local v_u_20 = v_u_14:WaitForChild("ErrorLabel")
local v_u_21 = v_u_14:WaitForChild("SaveButton")
local v_u_22 = v_u_14:WaitForChild("LaterButton")
local v_u_23 = v_u_14:WaitForChild("CashButton")
local v_u_24 = v_u_14:WaitForChild("RobuxButton")
local v_u_25 = v_u_14:WaitForChild("CancelButton")
local v_u_26 = {}
local v_u_27 = nil
local v_u_28 = false
function v_u_26.speciesLine(p29, p30) -- name: speciesLine
	-- upvalues: (copy) v_u_7
	local v31 = v_u_7.Pets[p29]
	if p30 then
		p30 = v_u_7.Genders[p30]
	end
	if v31 then
		p29 = v31.displayName
	end
	if p30 then
		return ("%* <font color=\"#%*\">%*</font>"):format(p29, p30.color:ToHex(), p30.symbol)
	else
		return p29
	end
end
local v_u_32 = nil
local v_u_33 = {}
local function v_u_38() -- name: refreshPayButtons
	-- upvalues: (ref) v_u_32, (copy) v_u_19, (copy) v_u_23, (copy) v_u_24, (copy) v_u_33
	local v34
	if v_u_32 == nil then
		v34 = false
	else
		v34 = (v_u_19.Text:gsub("[%c]", ""):gsub("%s+", " "):match("^%s*(.-)%s*$") or "") == v_u_32
	end
	local v35 = not v34
	for _, v36 in { v_u_23, v_u_24 } do
		if v_u_33[v36] == nil then
			v_u_33[v36] = v36.ImageTransparency
		end
		v36.Interactable = v35
		v36.ImageTransparency = not v35 and 0.55 or v_u_33[v36]
		local v37 = v36:FindFirstChild("TextLabel")
		if not v37 then
			continue
		end
		v37.TextTransparency = v35 and 0 or 0.5
	end
end
function v_u_26.close() -- name: close
	-- upvalues: (ref) v_u_27, (copy) v_u_19, (copy) v_u_3, (copy) v_u_15, (copy) v_u_14
	v_u_27 = nil
	v_u_19:ReleaseFocus()
	local v39 = v_u_3:Create(v_u_15, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		["Scale"] = 0.6
	})
	v39.Completed:Once(function()
		-- upvalues: (ref) v_u_27, (ref) v_u_14
		if not v_u_27 then
			v_u_14.Visible = false
		end
	end)
	v39:Play()
end
function v_u_26.open(p_u_40) -- name: open
	-- upvalues: (copy) v_u_13, (copy) v_u_4, (copy) v_u_7, (ref) v_u_27, (copy) v_u_12, (copy) v_u_16, (copy) v_u_17, (copy) v_u_26, (copy) v_u_18, (copy) v_u_19, (ref) v_u_32, (copy) v_u_20, (copy) v_u_38, (copy) v_u_23, (copy) v_u_8, (copy) v_u_21, (copy) v_u_22, (copy) v_u_24, (copy) v_u_25, (copy) v_u_15, (copy) v_u_14, (copy) v_u_3
	local v41 = v_u_13.find(v_u_13.get(v_u_4), p_u_40)
	if v41 and v_u_7.Pets[v41.name] then
		v_u_27 = p_u_40
		local v42 = v41.named == true
		v_u_12.showPet(v_u_16, v41.name)
		local v43 = v_u_17
		local v44
		if v42 then
			v44 = ("Rename %*"):format(v41.nickname or v_u_7.Pets[v41.name].displayName)
		else
			v44 = ("Name your %*"):format((v_u_26.speciesLine(v41.name, v41.gender)))
		end
		v43.Text = v44
		v_u_18.Text = v42 and "Name it something cute!" or "The first name is free!"
		v_u_19.Text = v42 and (v41.nickname or "") or ""
		v_u_32 = v42 and (v41.nickname or "") or nil
		v_u_20.Text = ""
		v_u_38()
		v_u_23:FindFirstChild("TextLabel").Text = ("$%*"):format((v_u_8(v_u_7.RenameCash)))
		v_u_21.Visible = not v42
		v_u_22.Visible = not v42
		v_u_23.Visible = v42
		v_u_24.Visible = v42
		v_u_25.Visible = v42
		v_u_15.Scale = 0.6
		v_u_14.Visible = true
		v_u_3:Create(v_u_15, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			["Scale"] = 1
		}):Play()
		task.defer(function()
			-- upvalues: (ref) v_u_27, (copy) p_u_40, (ref) v_u_19
			if v_u_27 == p_u_40 then
				v_u_19:CaptureFocus()
			end
		end)
	end
end
local function v_u_54(p45) -- name: submit
	-- upvalues: (ref) v_u_27, (ref) v_u_28, (copy) v_u_9, (copy) v_u_20, (ref) v_u_32, (copy) v_u_19, (copy) v_u_10, (copy) v_u_12, (copy) v_u_26
	local v46 = v_u_27
	if v_u_28 or not v46 then
		return
	elseif p45 == "robux" and v_u_9.PetRename == 0 then
		v_u_20.Text = "Robux renames aren\'t on sale yet!"
		return
	else
		if p45 then
			local v47
			if v_u_32 == nil then
				v47 = false
			else
				v47 = (v_u_19.Text:gsub("[%c]", ""):gsub("%s+", " "):match("^%s*(.-)%s*$") or "") == v_u_32
			end
			if v47 then
				v_u_20.Text = "That\'s already its name!"
				return
			end
		end
		v_u_28 = true
		v_u_20.Text = ""
		local v48 = v_u_10.InvokeServer
		local v49 = v_u_10
		local v50 = {
			["id"] = v46,
			["name"] = v_u_19.Text,
			["method"] = p45
		}
		local v51, v52 = pcall(v48, v49, "rename", v50)
		v_u_28 = false
		if not v51 then
			warn((("Pet rename failed: %*"):format(v52)))
			v52 = nil
		end
		if typeof(v52) == "table" and v52.ok then
			if v52.prompted then
				v_u_26.close()
			else
				local v53 = v52.name
				if typeof(v53) == "string" and v52.name ~= "" then
					v_u_12.play("SquishyPopSound", 1.2, 0.3)
					v_u_12.alert((("Say hi to %*! \240\159\146\149"):format(v52.name)))
				end
				v_u_26.close()
			end
		else
			v_u_12.play("FailedSound")
			v_u_20.Text = (typeof(v52) ~= "table" or not v52.reason) and "Couldn\'t save that name, try again!" or v52.reason
			return
		end
	end
end
function v_u_26.onRenamed(_, p55) -- name: onRenamed
	-- upvalues: (copy) v_u_12
	v_u_12.alert((("Say hi to %*! \240\159\146\149"):format(p55)))
end
function v_u_26.init() -- name: init
	-- upvalues: (copy) v_u_14, (copy) v_u_21, (copy) v_u_11, (copy) v_u_54, (copy) v_u_23, (copy) v_u_24, (copy) v_u_22, (copy) v_u_25, (copy) v_u_26, (copy) v_u_19, (copy) v_u_38, (ref) v_u_27
	v_u_14.Visible = false
	v_u_21.Activated:Connect(function()
		-- upvalues: (ref) v_u_11, (ref) v_u_54
		v_u_11.click()
		v_u_54(nil)
	end)
	v_u_23.Activated:Connect(function()
		-- upvalues: (ref) v_u_11, (ref) v_u_54
		v_u_11.click()
		v_u_54("cash")
	end)
	v_u_24.Activated:Connect(function()
		-- upvalues: (ref) v_u_11, (ref) v_u_54
		v_u_11.click()
		v_u_54("robux")
	end)
	for _, v56 in { v_u_22, v_u_25 } do
		v56.Activated:Connect(function()
			-- upvalues: (ref) v_u_11, (ref) v_u_26
			v_u_11.click()
			v_u_26.close()
		end)
	end
	v_u_19:GetPropertyChangedSignal("Text"):Connect(v_u_38)
	v_u_19.FocusLost:Connect(function(p57)
		-- upvalues: (ref) v_u_21, (ref) v_u_27, (ref) v_u_54
		if p57 and (v_u_21.Visible and v_u_27) then
			v_u_54(nil)
		end
	end)
end
return v_u_26