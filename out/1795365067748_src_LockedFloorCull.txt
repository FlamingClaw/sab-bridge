local v1 = game:GetService("ReplicatedStorage")
local v_u_2 = require(v1:WaitForChild("Modules"):WaitForChild("PlotInfo"))
local v_u_3 = {}
local v_u_4 = {}
local v_u_5 = true
local v_u_6 = {}
local v_u_7 = {}
local function v_u_18(p8, p9) -- name: getFloor
	-- upvalues: (copy) v_u_2
	local v10 = p8:FindFirstChild("WaxStations")
	if v10 and (p9 ~= v10 and p9:IsDescendantOf(v10)) then
		while p9.Parent ~= v10 do
			p9 = p9.Parent
		end
		local v11 = v_u_2.getStationFloor
		local v12 = p9.Name
		local v13 = v11(tonumber(v12) or 0)
		if v_u_2.allFloors[v13] then
			return v13
		else
			return nil
		end
	else
		for v14, v15 in v_u_2.allFloors do
			local v16 = p8:FindFirstChild(v15.deck)
			if not v16 or (p9 == v16 or not p9:IsDescendantOf(v16)) then
				continue
			end
			local v17 = v16:FindFirstChild("FloorSign")
			if v17 and (p9 == v17 or p9:IsDescendantOf(v17)) then
				return nil
			else
				return v14
			end
		end
		return nil
	end
end
local v_u_19 = {
	["Stairs"] = true,
	["Ramp"] = true,
	["Teleport"] = true,
	["Cannon"] = true,
	["Tube"] = true
}
local function v_u_26(p20, p21) -- name: isOtherLift
	-- upvalues: (copy) v_u_19
	local v22 = p21:GetAttribute("LiftMode")
	local v23 = p20:GetAttribute("LiftMode")
	local v24 = (type(v23) ~= "string" or not v_u_19[v23]) and "Pads" or v23
	local v25
	if v22 == nil or (v22 == v24 or v22 == "Open" and v24 ~= "Pads") then
		v25 = true
	elseif type(v22) == "string" then
		v25 = string.find((",%*,"):format(v22), (",%*,"):format(v24), 1, true) ~= nil
	else
		v25 = false
	end
	return not v25
end
local function v_u_32(p27, p28) -- name: getSignFloor
	-- upvalues: (copy) v_u_2
	for v29, v30 in v_u_2.allFloors do
		local v31 = p27:FindFirstChild(v30.deck)
		if v31 then
			v31 = v31:FindFirstChild("FloorSign")
		end
		if not (v31 and p28:IsDescendantOf(v31)) then
			continue
		end
		return v29
	end
	return nil
end
local function v_u_43(p_u_33, p_u_34) -- name: trackSign
	-- upvalues: (copy) v_u_32, (copy) v_u_7, (ref) v_u_5, (copy) v_u_4, (copy) v_u_2, (copy) v_u_6
	local v_u_35 = v_u_32(p_u_33, p_u_34)
	if v_u_35 and not v_u_7[p_u_34] then
		v_u_7[p_u_34] = true
		p_u_34:GetPropertyChangedSignal("Transparency"):Connect(function()
			-- upvalues: (copy) p_u_33, (copy) p_u_34, (copy) v_u_35, (ref) v_u_5, (ref) v_u_4, (ref) v_u_2, (ref) v_u_6
			local v36 = p_u_33
			local v37 = p_u_34
			local v38 = v_u_35
			local v39 = v37.Parent
			if v_u_5 and (not v_u_4[v37] and (v39 and (v37.Name ~= "Screen" and v37.Transparency >= 1))) then
				local v40
				if v_u_2.floors[v38] == nil then
					v40 = false
				else
					v40 = (v36:GetAttribute("FloorsUnlocked") or 1) == v38 - 1
				end
				if v40 then
					return
				end
				v_u_4[v37] = v39
				v_u_6[v37] = v38
				v37.Parent = nil
			end
		end)
		local v41 = p_u_34.Parent
		if v_u_5 and (not v_u_4[p_u_34] and (v41 and (p_u_34.Name ~= "Screen" and p_u_34.Transparency >= 1))) then
			local v42
			if v_u_2.floors[v_u_35] == nil then
				v42 = false
			else
				v42 = (p_u_33:GetAttribute("FloorsUnlocked") or 1) == v_u_35 - 1
			end
			if v42 then
				return
			end
			v_u_4[p_u_34] = v41
			v_u_6[p_u_34] = v_u_35
			p_u_34.Parent = nil
		end
	end
end
local function v_u_49(p44, p45) -- name: cull
	-- upvalues: (ref) v_u_5, (copy) v_u_4, (copy) v_u_43, (copy) v_u_18, (copy) v_u_26
	local v46 = p45.Parent
	if v_u_5 and (not v_u_4[p45] and (v46 and p45:FindFirstAncestor("FloorSign"))) then
		v_u_43(p44, p45)
	elseif v_u_5 and (not v_u_4[p45] and (v46 and p45:GetAttribute("FloorTransparency") ~= nil)) then
		local v47 = v_u_18(p44, v46)
		local v48
		if v47 == nil then
			v48 = false
		else
			v48 = (p44:GetAttribute("FloorsUnlocked") or 1) < v47
		end
		if not v48 then
			if v_u_18(p44, v46) == nil then
				v48 = false
			else
				v48 = v_u_26(p44, p45)
			end
		end
		if v48 then
			v_u_4[p45] = v46
			p45.Parent = nil
			return
		end
	end
end
local function v_u_56(p50) -- name: scan
	-- upvalues: (copy) v_u_2, (copy) v_u_49
	if p50.Parent then
		for _, v51 in v_u_2.allFloors do
			local v52 = p50:FindFirstChild(v51.deck)
			for _, v53 in not v52 and {} or v52:GetDescendants() do
				if not v53:IsA("BasePart") then
					continue
				end
				v_u_49(p50, v53)
			end
		end
		local v54 = p50:FindFirstChild("WaxStations")
		for _, v55 in not v54 and {} or v54:GetDescendants() do
			if not v55:IsA("BasePart") then
				continue
			end
			v_u_49(p50, v55)
		end
	end
end
function v_u_3.restore(_, p57) -- name: restore
	-- upvalues: (copy) v_u_4, (copy) v_u_6, (copy) v_u_2, (copy) v_u_18, (copy) v_u_26
	for v58, v59 in v_u_4 do
		local v60 = v_u_6[v58]
		if v60 then
			if not v59:IsDescendantOf(p57) then
				continue
			end
			local v61
			if v_u_2.floors[v60] == nil then
				v61 = false
			else
				v61 = (p57:GetAttribute("FloorsUnlocked") or 1) == v60 - 1
			end
			if not v61 then
				continue
			end
			v_u_4[v58] = nil
			v_u_6[v58] = nil
			v58.Parent = v59
		else
			if not v59:IsDescendantOf(p57) then
				continue
			end
			local v62 = v_u_18(p57, v59)
			local v63
			if v62 == nil then
				v63 = false
			else
				v63 = (p57:GetAttribute("FloorsUnlocked") or 1) < v62
			end
			if not v63 then
				if v_u_18(p57, v59) == nil then
					v63 = false
				else
					v63 = v_u_26(p57, v58)
				end
			end
			if v63 then
				continue
			end
			v_u_4[v58] = nil
			v58.Parent = v59
		end
	end
end
local v_u_64 = {}
function v_u_3.setEnabled(_, p65) -- name: setEnabled
	-- upvalues: (ref) v_u_5, (copy) v_u_64, (copy) v_u_56, (copy) v_u_4, (copy) v_u_6
	v_u_5 = p65
	for _, v66 in v_u_64 do
		if p65 then
			v_u_56(v66)
		else
			for v67, v68 in v_u_4 do
				if not v68:IsDescendantOf(v66) then
					continue
				end
				v_u_4[v67] = nil
				v_u_6[v67] = nil
				v67.Parent = v68
			end
		end
	end
end
local function v_u_72(p_u_69) -- name: watchPlot
	-- upvalues: (copy) v_u_64, (copy) v_u_3, (copy) v_u_56, (copy) v_u_49
	local v70 = v_u_64
	table.insert(v70, p_u_69)
	p_u_69:GetAttributeChangedSignal("FloorsUnlocked"):Connect(function()
		-- upvalues: (ref) v_u_3, (copy) p_u_69, (ref) v_u_56
		v_u_3:restore(p_u_69)
		task.delay(1, v_u_56, p_u_69)
	end)
	p_u_69:GetAttributeChangedSignal("LiftMode"):Connect(function()
		-- upvalues: (ref) v_u_3, (copy) p_u_69, (ref) v_u_56
		v_u_3:restore(p_u_69)
		task.delay(1, v_u_56, p_u_69)
	end)
	p_u_69.DescendantAdded:Connect(function(p71)
		-- upvalues: (ref) v_u_49, (copy) p_u_69
		if p71:IsA("BasePart") then
			task.defer(v_u_49, p_u_69, p71)
		end
	end)
	v_u_56(p_u_69)
end
function v_u_3.init(_) -- name: init
	-- upvalues: (copy) v_u_72, (copy) v_u_2, (copy) v_u_64, (copy) v_u_3, (copy) v_u_56, (copy) v_u_4, (copy) v_u_6
	local v73 = workspace:WaitForChild("Plots")
	for _, v74 in v73:GetChildren() do
		v_u_72(v74)
	end
	v73.ChildAdded:Connect(v_u_72)
	v_u_2.onStackRaiseChanged(function()
		-- upvalues: (ref) v_u_64, (ref) v_u_3, (ref) v_u_56
		for _, v75 in v_u_64 do
			v_u_3:restore(v75)
			task.delay(1, v_u_56, v75)
		end
	end)
	v73.ChildRemoved:Connect(function(p76)
		-- upvalues: (ref) v_u_64, (ref) v_u_4, (ref) v_u_6
		local v77 = table.find(v_u_64, p76)
		if v77 then
			table.remove(v_u_64, v77)
		end
		for v78, v79 in v_u_4 do
			if v79 ~= p76 and not v79:IsDescendantOf(p76) then
				continue
			end
			v_u_4[v78] = nil
			v_u_6[v78] = nil
		end
	end)
end
return v_u_3