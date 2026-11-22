local v1 = game:GetService("ReplicatedStorage")
local v_u_2 = require(v1:WaitForChild("Modules"):WaitForChild("LocalToppings"))
local v_u_3 = require(script.Parent:WaitForChild("ToppingCullHandler"))
local v4 = {}
local v_u_5 = {}
local v_u_6 = {}
local function v_u_17(p7, p8) -- name: align
	-- upvalues: (copy) v_u_2
	local v9 = p8.toppings
	if v9 and (v9.Parent == p7 and v9:IsA("Model")) then
		local v10 = v_u_2.restOf(p7.Name)
		if v10 then
			local v11 = p7:GetPivot()
			local v12 = v11 * v10
			local v13 = v_u_2.offsetsOf(p7.Name, v9, false)
			if v13 then
				for v14, v15 in v13 do
					local v16 = v11 * v15
					if v14:IsA("Model") then
						if v16:FuzzyEq(v14:GetPivot(), 0.001) then
							continue
						end
						v14:PivotTo(v16)
					else
						if v16:FuzzyEq(v14.CFrame, 0.001) then
							continue
						end
						v14.CFrame = v16
					end
				end
				if not v9.PrimaryPart then
					v9.WorldPivot = v12
				end
			elseif not v12:FuzzyEq(v9:GetPivot(), 0.001) then
				v9:PivotTo(v12)
			end
		else
			return
		end
	else
		return
	end
end
local function v_u_22(p18, p19) -- name: ensure
	-- upvalues: (copy) v_u_3, (copy) v_u_17, (copy) v_u_2
	local v20 = v_u_3.toppingsOf(p18)
	if v20 then
		p19.toppings = v20
		v_u_17(p18, p19)
		return
	elseif v_u_3.isCulled(p18) or not p18:FindFirstChild("Mesh") then
		return
	else
		local v21 = v_u_2.build(p18)
		if v21 then
			p19.toppings = v21
			v21.Parent = p18
		end
	end
end
local function v_u_38(p_u_23) -- name: watch
	-- upvalues: (copy) v_u_5, (copy) v_u_2, (copy) v_u_6, (copy) v_u_38, (copy) v_u_17, (copy) v_u_22, (copy) v_u_3
	if p_u_23:IsA("Model") and (not v_u_5[p_u_23] and v_u_2.restOf(p_u_23.Name)) then
		if p_u_23:GetAttribute(v_u_2.ATTRIBUTE) then
			local v_u_24 = {
				["toppings"] = nil,
				["connections"] = nil,
				["connections"] = {}
			}
			v_u_5[p_u_23] = v_u_24
			local v25 = v_u_24.connections
			local v26 = p_u_23:GetPropertyChangedSignal("WorldPivot")
			local function v27()
				-- upvalues: (ref) v_u_17, (copy) p_u_23, (copy) v_u_24
				v_u_17(p_u_23, v_u_24)
			end
			table.insert(v25, v26:Connect(v27))
			local v28 = v_u_24.connections
			local v29 = p_u_23.ChildAdded
			local function v31(p30)
				-- upvalues: (copy) v_u_24, (ref) v_u_17, (copy) p_u_23, (ref) v_u_5, (ref) v_u_22
				if p30 == v_u_24.toppings then
					v_u_17(p_u_23, v_u_24)
				elseif p30.Name == "Mesh" then
					task.defer(function()
						-- upvalues: (ref) v_u_5, (ref) p_u_23, (ref) v_u_24, (ref) v_u_22
						if v_u_5[p_u_23] == v_u_24 and p_u_23.Parent then
							v_u_22(p_u_23, v_u_24)
						end
					end)
				end
			end
			table.insert(v28, v29:Connect(v31))
			local v32 = v_u_24.connections
			local v33 = p_u_23.ChildRemoved
			local function v36(p34)
				-- upvalues: (copy) v_u_24, (ref) v_u_5, (copy) p_u_23, (ref) v_u_3, (ref) v_u_22
				if p34 == v_u_24.toppings then
					task.defer(function()
						-- upvalues: (ref) v_u_5, (ref) p_u_23, (ref) v_u_24, (ref) v_u_3, (ref) v_u_22
						if v_u_5[p_u_23] == v_u_24 and p_u_23.Parent then
							local v35 = p_u_23
							if not v_u_3.toppingsOf(v35) then
								v_u_24.toppings = nil
								v_u_22(p_u_23, v_u_24)
							end
						end
					end)
				end
			end
			table.insert(v32, v33:Connect(v36))
			task.defer(function()
				-- upvalues: (ref) v_u_5, (copy) p_u_23, (copy) v_u_24, (ref) v_u_22
				if v_u_5[p_u_23] == v_u_24 and p_u_23.Parent then
					v_u_22(p_u_23, v_u_24)
				end
			end)
		elseif not v_u_6[p_u_23] then
			v_u_6[p_u_23] = p_u_23:GetAttributeChangedSignal(v_u_2.ATTRIBUTE):Connect(function()
				-- upvalues: (ref) v_u_6, (copy) p_u_23, (ref) v_u_38
				local v37 = v_u_6[p_u_23]
				if v37 then
					v37:Disconnect()
					v_u_6[p_u_23] = nil
				end
				v_u_38(p_u_23)
			end)
		end
	else
		return
	end
end
local function v_u_46(p_u_39) -- name: left
	-- upvalues: (copy) v_u_6, (copy) v_u_5
	task.defer(function()
		-- upvalues: (copy) p_u_39, (ref) v_u_6, (ref) v_u_5
		local v40 = p_u_39.Parent
		local v41
		if v40 == nil then
			v41 = false
		else
			v41 = v40.Name == "SquishyStack" and true or v40.Name == "SquishyPlaceHolder"
		end
		if not v41 then
			local v42 = p_u_39
			local v43 = v_u_6[v42]
			if v43 then
				v43:Disconnect()
				v_u_6[v42] = nil
			end
			local v44 = v_u_5[v42]
			if not v44 then
				return
			end
			v_u_5[v42] = nil
			for _, v45 in v44.connections do
				v45:Disconnect()
			end
		end
	end)
end
local function v_u_62(p47) -- name: watchStations
	-- upvalues: (copy) v_u_38, (copy) v_u_5, (copy) v_u_6
	local v48 = p47:WaitForChild("WaxStations")
	v48.DescendantAdded:Connect(function(p49)
		-- upvalues: (ref) v_u_38
		if p49:IsA("Model") then
			local v50 = p49.Parent
			local v51
			if v50 == nil then
				v51 = false
			else
				v51 = v50.Name == "SquishyStack" and true or v50.Name == "SquishyPlaceHolder"
			end
			if v51 then
				v_u_38(p49)
			end
		end
	end)
	v48.DescendantRemoving:Connect(function(p_u_52)
		-- upvalues: (ref) v_u_5, (ref) v_u_6
		if v_u_5[p_u_52] or v_u_6[p_u_52] then
			task.defer(function()
				-- upvalues: (copy) p_u_52, (ref) v_u_6, (ref) v_u_5
				local v53 = p_u_52.Parent
				local v54
				if v53 == nil then
					v54 = false
				else
					v54 = v53.Name == "SquishyStack" and true or v53.Name == "SquishyPlaceHolder"
				end
				if not v54 then
					local v55 = p_u_52
					local v56 = v_u_6[v55]
					if v56 then
						v56:Disconnect()
						v_u_6[v55] = nil
					end
					local v57 = v_u_5[v55]
					if not v57 then
						return
					end
					v_u_5[v55] = nil
					for _, v58 in v57.connections do
						v58:Disconnect()
					end
				end
			end)
		end
	end)
	for _, v59 in v48:GetDescendants() do
		if not v59:IsA("Model") then
			continue
		end
		local v60 = v59.Parent
		local v61
		if v60 == nil then
			v61 = false
		else
			v61 = v60.Name == "SquishyStack" and true or v60.Name == "SquishyPlaceHolder"
		end
		if not v61 then
			continue
		end
		v_u_38(v59)
	end
end
local function v_u_66(p63) -- name: watchPlot
	-- upvalues: (copy) v_u_62, (copy) v_u_38, (copy) v_u_46
	task.spawn(v_u_62, p63)
	local v64 = p63:WaitForChild("SquishyStack")
	v64.ChildAdded:Connect(v_u_38)
	v64.ChildRemoved:Connect(v_u_46)
	for _, v65 in v64:GetChildren() do
		v_u_38(v65)
	end
end
function v4.init(_) -- name: init
	-- upvalues: (copy) v_u_3, (copy) v_u_5, (copy) v_u_22, (copy) v_u_66
	local v67 = workspace:WaitForChild("Plots")
	v_u_3.onToppingsWanted(function(p68)
		-- upvalues: (ref) v_u_5, (ref) v_u_22
		local v69 = v_u_5[p68]
		if v69 and p68.Parent then
			v_u_22(p68, v69)
		end
	end)
	v67.ChildAdded:Connect(function(p70)
		-- upvalues: (ref) v_u_66
		task.spawn(v_u_66, p70)
	end)
	for _, v71 in v67:GetChildren() do
		task.spawn(v_u_66, v71)
	end
end
return v4