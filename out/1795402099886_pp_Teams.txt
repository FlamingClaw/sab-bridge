local v_u_1 = game:GetService("Players").LocalPlayer
local v2 = script.Parent.Parent
local v_u_3 = require(v2.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_4 = require(v2:WaitForChild("Fx"))
local v_u_5 = require(v2:WaitForChild("Data"))
local v_u_6 = ColorSequence.new(Color3.fromRGB(205, 200, 195), Color3.fromRGB(150, 145, 140))
local v_u_7 = Color3.fromRGB(95, 90, 85)
local v_u_8 = {}
local v_u_9 = nil
local v_u_10 = nil
local v_u_11 = nil
local v_u_12 = nil
local v_u_13 = nil
local v_u_14 = nil
local v_u_15 = nil
local v_u_16 = nil
local v_u_17 = nil
local v_u_18 = {}
local v_u_19 = nil
local function v_u_23(p20, p21) -- name: sameSet
	if #p20 ~= #p21 then
		return false
	end
	for _, v22 in p20 do
		if table.find(p21, v22) then
			continue
		end
		return false
	end
	return true
end
function v_u_8.current(p24) -- name: current
	-- upvalues: (ref) v_u_19, (copy) v_u_23
	local v25 = v_u_19
	if v25 then
		v25 = p24.teams[v_u_19]
	end
	if v25 and (#v25.pets > 0 and v_u_23(v25.pets, p24.equipped)) then
		return v_u_19, v25.name
	end
	for v26, v27 in p24.teams do
		if #v27.pets <= 0 or not v_u_23(v27.pets, p24.equipped) then
			continue
		end
		return v26, v27.name
	end
	return nil, nil
end
local function v_u_33(p28, p29) -- name: owned
	-- upvalues: (copy) v_u_5
	local v30 = {}
	for _, v31 in p29.pets do
		local v32 = v_u_5.find(p28, v31)
		if not v32 then
			continue
		end
		table.insert(v30, v32)
	end
	return v30
end
local function v_u_55(p_u_34) -- name: newRow
	-- upvalues: (ref) v_u_13, (copy) v_u_3, (copy) v_u_5, (copy) v_u_1, (copy) v_u_8, (copy) v_u_4, (ref) v_u_15, (ref) v_u_19, (copy) v_u_23, (ref) v_u_10
	local v35 = v_u_13:Clone()
	v35.Name = ("Team%*"):format(p_u_34)
	v35.LayoutOrder = p_u_34
	v35.Visible = true
	local v36 = v35:WaitForChild("EquipButton")
	local v37 = v35:WaitForChild("UpdateButton")
	local v38 = v35:WaitForChild("DeleteButton")
	local v_u_39 = v35:WaitForChild("NameFrame"):WaitForChild("NameBox")
	local v40 = v37:WaitForChild("TextLabel")
	local v_u_41 = {
		["frame"] = nil,
		["box"] = nil,
		["pets"] = nil,
		["noPets"] = nil,
		["equip"] = nil,
		["equipLabel"] = nil,
		["equipGradient"] = nil,
		["equipStroke"] = nil,
		["deleteLabel"] = nil,
		["updateLabel"] = nil,
		["updateText"] = nil,
		["updateArmedAt"] = 0,
		["shown"] = "",
		["armedAt"] = 0,
		["frame"] = v35,
		["box"] = v_u_39,
		["pets"] = v35:WaitForChild("Pets"),
		["noPets"] = v35:WaitForChild("NoPets"),
		["equip"] = v36,
		["equipLabel"] = v36:WaitForChild("TextLabel"),
		["equipGradient"] = v36:FindFirstChildOfClass("UIGradient"),
		["equipStroke"] = v36:FindFirstChildOfClass("UIStroke"),
		["deleteLabel"] = v38:WaitForChild("TextLabel"),
		["updateLabel"] = v40,
		["updateText"] = v40.Text
	}
	v36.Activated:Connect(function()
		-- upvalues: (ref) v_u_3, (ref) v_u_5, (ref) v_u_1, (ref) v_u_8, (copy) p_u_34, (ref) v_u_4, (ref) v_u_15, (ref) v_u_19
		v_u_3.click()
		local v42 = v_u_5.get(v_u_1)
		if v_u_8.current(v42) == p_u_34 then
			v_u_4.alert((("%* is already on!"):format(v42.teams[p_u_34].name)))
		else
			local v43 = v_u_15.request("teamEquip", p_u_34)
			if v43 and v43.ok then
				v_u_19 = p_u_34
				v_u_8.close()
				v_u_15.changed()
			end
		end
	end)
	v37.Activated:Connect(function()
		-- upvalues: (ref) v_u_3, (ref) v_u_5, (ref) v_u_1, (copy) p_u_34, (ref) v_u_23, (copy) v_u_41, (ref) v_u_15, (ref) v_u_19
		v_u_3.click()
		local v44 = v_u_5.get(v_u_1)
		local v45 = v44.teams[p_u_34]
		if v45 and (not v_u_23(v45.pets, v44.equipped) and os.clock() - v_u_41.updateArmedAt > 3) then
			v_u_41.updateArmedAt = os.clock()
			v_u_41.updateLabel.Text = "Sure?"
			task.delay(3, function()
				-- upvalues: (ref) v_u_41
				if v_u_41.updateArmedAt ~= 0 and os.clock() - v_u_41.updateArmedAt >= 3 then
					local v46 = v_u_41
					v46.updateArmedAt = 0
					v46.updateLabel.Text = v46.updateText
				end
			end)
		else
			local v47 = v_u_41
			v47.updateArmedAt = 0
			v47.updateLabel.Text = v47.updateText
			local v48 = v_u_15.request("teamSave", p_u_34)
			if v48 and v48.ok then
				v_u_19 = p_u_34
				v_u_15.changed()
			end
		end
	end)
	v38.Activated:Connect(function()
		-- upvalues: (ref) v_u_3, (copy) v_u_41, (ref) v_u_15, (copy) p_u_34, (ref) v_u_19
		v_u_3.click()
		if os.clock() - v_u_41.armedAt > 3 then
			v_u_41.armedAt = os.clock()
			v_u_41.deleteLabel.Text = "Sure?"
			task.delay(3, function()
				-- upvalues: (ref) v_u_41
				if v_u_41.armedAt ~= 0 and os.clock() - v_u_41.armedAt >= 3 then
					local v49 = v_u_41
					v49.armedAt = 0
					v49.deleteLabel.Text = "Delete"
				end
			end)
		else
			local v50 = v_u_41
			v50.armedAt = 0
			v50.deleteLabel.Text = "Delete"
			local v51 = v_u_15.request("teamDelete", p_u_34)
			if v51 and (v51.ok and v_u_19) then
				local v52
				if v_u_19 == p_u_34 then
					v52 = nil
				elseif p_u_34 < v_u_19 then
					v52 = v_u_19 - 1
				else
					v52 = v_u_19
				end
				v_u_19 = v52
			end
		end
	end)
	v_u_39.FocusLost:Connect(function()
		-- upvalues: (ref) v_u_5, (ref) v_u_1, (copy) p_u_34, (copy) v_u_39, (ref) v_u_15
		local v53 = v_u_5.get(v_u_1).teams[p_u_34]
		if v53 and v_u_39.Text ~= v53.name then
			local v54 = v_u_15.request("teamRename", {
				["index"] = p_u_34,
				["name"] = v_u_39.Text
			})
			if not (v54 and v54.ok) then
				v_u_39.Text = v53.name
			end
		end
	end)
	v35.Parent = v_u_10
	return v_u_41
end
local function v_u_66(p56, p57) -- name: renderPets
	-- upvalues: (ref) v_u_14, (copy) v_u_4
	local v58 = {}
	for _, v59 in p57 do
		local v60 = v59.name
		table.insert(v58, v60)
	end
	local v61 = table.concat(v58, ",")
	p56.noPets.Visible = #p57 == 0
	if v61 ~= p56.shown then
		p56.shown = v61
		for _, v62 in p56.pets:GetChildren() do
			if not v62:IsA("GuiObject") then
				continue
			end
			v62:Destroy()
		end
		local v63 = #p57
		for v64 = 1, math.min(v63, 6) do
			local v65 = v_u_14:Clone()
			v65.LayoutOrder = v64
			v65.Visible = true
			v65.Parent = p56.pets
			v_u_4.showPet(v65:WaitForChild("Viewport"), p57[v64].name)
		end
	end
end
function v_u_8.render(p67) -- name: render
	-- upvalues: (ref) v_u_9, (copy) v_u_8, (copy) v_u_18, (copy) v_u_55, (copy) v_u_66, (copy) v_u_33, (copy) v_u_6, (ref) v_u_16, (copy) v_u_7, (ref) v_u_11, (ref) v_u_12, (ref) v_u_17
	if v_u_9.Visible then
		local v68 = v_u_8.current(p67)
		while #v_u_18 > #p67.teams do
			table.remove(v_u_18).frame:Destroy()
		end
		for v69, v70 in p67.teams do
			local v71 = v_u_18[v69] or v_u_55(v69)
			v_u_18[v69] = v71
			if not v71.box:IsFocused() then
				v71.box.Text = v70.name
			end
			v_u_66(v71, (v_u_33(p67, v70)))
			local v72 = v69 == v68
			v71.equipLabel.Text = v72 and "Equipped" or "Equip"
			local v73 = v71.equipGradient
			local v74
			if v72 then
				v74 = v_u_6
			else
				v74 = v_u_16.gradient
			end
			v73.Color = v74
			local v75 = v71.equipStroke
			local v76
			if v72 then
				v76 = v_u_7
			else
				v76 = v_u_16.stroke
			end
			v75.Color = v76
		end
		v_u_11.Visible = #p67.teams == 0
		local v77 = #p67.teams >= (p67.teamsMax or 6)
		local v78 = v77 or #p67.equipped == 0
		v_u_12:FindFirstChild("TextLabel").Text = not v77 and "+ Save Equipped as Team" or ("Teams full (%*/%*)"):format(#p67.teams, p67.teamsMax)
		local v79 = v_u_12:FindFirstChildOfClass("UIGradient")
		local v80
		if v78 then
			v80 = v_u_6
		else
			v80 = v_u_17.gradient
		end
		v79.Color = v80
		local v81 = v_u_12:FindFirstChildOfClass("UIStroke")
		local v82
		if v78 then
			v82 = v_u_7
		else
			v82 = v_u_17.stroke
		end
		v81.Color = v82
	end
end
function v_u_8.isOpen() -- name: isOpen
	-- upvalues: (ref) v_u_9
	return v_u_9.Visible
end
function v_u_8.open() -- name: open
	-- upvalues: (ref) v_u_9, (copy) v_u_8, (copy) v_u_5, (copy) v_u_1, (copy) v_u_3, (copy) v_u_18, (ref) v_u_12
	v_u_9.Visible = true
	v_u_8.render(v_u_5.get(v_u_1))
	local v83 = v_u_3.focusGamepad
	local v84
	if v_u_18[1] then
		v84 = v_u_18[1].equip
	else
		v84 = v_u_12
	end
	v83(v84)
end
function v_u_8.close() -- name: close
	-- upvalues: (ref) v_u_9, (copy) v_u_18, (copy) v_u_3
	if v_u_9.Visible then
		for _, v85 in v_u_18 do
			v85.armedAt = 0
			v85.deleteLabel.Text = "Delete"
			v85.updateArmedAt = 0
			v85.updateLabel.Text = v85.updateText
			v85.box:ReleaseFocus()
		end
		v_u_9.Visible = false
		v_u_3.releaseGamepad(v_u_9)
	end
end
function v_u_8.init(p_u_86, p87) -- name: init
	-- upvalues: (ref) v_u_15, (ref) v_u_9, (ref) v_u_10, (ref) v_u_11, (ref) v_u_12, (ref) v_u_13, (ref) v_u_14, (ref) v_u_16, (ref) v_u_17, (copy) v_u_3, (copy) v_u_8, (ref) v_u_19, (copy) v_u_5, (copy) v_u_1, (copy) v_u_18
	v_u_15 = p87
	v_u_9 = p_u_86:WaitForChild("TeamsOverlay")
	local v88 = v_u_9:WaitForChild("Card")
	v_u_10 = v88:WaitForChild("List")
	v_u_11 = v88:WaitForChild("EmptyLabel")
	v_u_12 = v88:WaitForChild("NewButton")
	v_u_13 = v_u_9:WaitForChild("RowTemplate")
	v_u_14 = v_u_9:WaitForChild("PetIcon")
	local v89 = v_u_13:WaitForChild("EquipButton")
	v_u_16 = {
		["gradient"] = v89:FindFirstChildOfClass("UIGradient").Color,
		["stroke"] = v89:FindFirstChildOfClass("UIStroke").Color
	}
	v_u_17 = {
		["gradient"] = v_u_12:FindFirstChildOfClass("UIGradient").Color,
		["stroke"] = v_u_12:FindFirstChildOfClass("UIStroke").Color
	}
	v_u_9.Visible = false
	v88:WaitForChild("CloseButton").Activated:Connect(function()
		-- upvalues: (ref) v_u_3, (ref) v_u_8
		v_u_3.click()
		v_u_8.close()
	end)
	v_u_12.Activated:Connect(function()
		-- upvalues: (ref) v_u_3, (ref) v_u_15, (ref) v_u_19, (ref) v_u_8, (ref) v_u_5, (ref) v_u_1, (ref) v_u_18, (ref) v_u_10
		v_u_3.click()
		local v90 = v_u_15.request("teamNew")
		if v90 and v90.ok then
			local v91 = v90.index
			if typeof(v91) == "number" then
				v_u_19 = v90.index
				v_u_15.changed()
				v_u_8.render(v_u_5.get(v_u_1))
				local v92 = v_u_18[v90.index]
				if v92 then
					v_u_10.CanvasPosition = Vector2.new(0, v92.frame.AbsolutePosition.Y - v_u_10.AbsolutePosition.Y + v_u_10.CanvasPosition.Y)
					if v_u_3.usingGamepad() then
						v_u_3.focusGamepad(v92.box)
						return
					end
					v92.box:CaptureFocus()
				end
				return
			end
		end
	end)
	p_u_86:GetPropertyChangedSignal("Visible"):Connect(function()
		-- upvalues: (copy) p_u_86, (ref) v_u_8
		if not p_u_86.Visible then
			v_u_8.close()
		end
	end)
end
return v_u_8