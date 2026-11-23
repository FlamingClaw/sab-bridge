local v_u_1 = game:GetService("CollectionService")
local v_u_2 = game:GetService("Players").LocalPlayer
local v3 = {}
local v_u_4 = {}
local v_u_5 = true
local v_u_6 = nil
local function v_u_11(p_u_7) -- name: locate
	-- upvalues: (ref) v_u_6
	local v8 = p_u_7.station
	if not p_u_7.holder then
		local v_u_9 = v8:FindFirstChild("SquishyPlaceHolder")
		if v_u_9 and v_u_9:IsA("BasePart") then
			p_u_7.holder = v_u_9
			v_u_9.Destroying:Connect(function()
				-- upvalues: (copy) p_u_7, (copy) v_u_9
				p_u_7.held[v_u_9] = nil
				if p_u_7.holder == v_u_9 then
					p_u_7.holder = nil
				end
			end)
		end
	end
	if not p_u_7.liquid then
		local v_u_10 = v8:FindFirstChild("Pitcher")
		if v_u_10 then
			v_u_10 = v_u_10:FindFirstChild("PouringLiquid")
		end
		if v_u_10 and v_u_10:IsA("BasePart") then
			p_u_7.liquid = v_u_10
			p_u_7.liquidConnection = v_u_10:GetPropertyChangedSignal("Transparency"):Connect(function()
				-- upvalues: (ref) v_u_6, (copy) p_u_7
				v_u_6(p_u_7)
			end)
			v_u_10.Destroying:Connect(function()
				-- upvalues: (copy) p_u_7, (copy) v_u_10
				p_u_7.held[v_u_10] = nil
				if p_u_7.liquid == v_u_10 then
					p_u_7.liquid = nil
				end
			end)
		end
	end
end
v_u_6 = function(p_u_12)
	-- upvalues: (copy) v_u_11, (ref) v_u_5, (copy) v_u_2
	v_u_11(p_u_12)
	p_u_12.token = p_u_12.token + 1
	local v_u_13 = p_u_12.token
	if v_u_5 then
		local v14 = p_u_12.liquid
		local v15 = p_u_12.station:HasTag("Pouring")
		if not v15 then
			if p_u_12.station:GetAttribute("PourOwner") == nil then
				if v14 == nil then
					v15 = false
				else
					v15 = v14.Transparency < 1
				end
			else
				v15 = true
			end
		end
		if not v15 then
			local v16 = p_u_12.holder
			if v16 then
				local v17 = p_u_12.plot
				local v18 = v_u_2:GetAttribute("PlotNumber")
				local v19 = (v18 == nil and true or v17.Name == tostring(v18)) and p_u_12.held[v16]
				if v19 then
					p_u_12.held[v16] = nil
					if v19:IsDescendantOf(game) then
						v16.Parent = v19
					end
				end
			end
			task.delay(3, function()
				-- upvalues: (copy) p_u_12, (copy) v_u_13, (ref) v_u_5, (ref) v_u_2
				if p_u_12.token == v_u_13 and v_u_5 then
					local v20 = p_u_12
					local v21 = v20.liquid
					local v22 = v20.station:HasTag("Pouring")
					if not v22 then
						if v20.station:GetAttribute("PourOwner") == nil then
							if v21 == nil then
								v22 = false
							else
								v22 = v21.Transparency < 1
							end
						else
							v22 = true
						end
					end
					if not v22 then
						local v23 = p_u_12.liquid
						local v24 = p_u_12.holder
						if v23 then
							local v25 = p_u_12
							local v26 = v23.Parent
							if not v25.held[v23] and v26 then
								v25.held[v23] = v26
								v23.Parent = nil
							end
						end
						if v24 then
							local v27 = p_u_12.plot
							local v28 = v_u_2:GetAttribute("PlotNumber")
							if v28 ~= nil and v27.Name ~= tostring(v28) then
								local v29 = p_u_12
								local v30 = v24.Parent
								if not v29.held[v24] then
									if not v30 then
										return
									end
									v29.held[v24] = v30
									v24.Parent = nil
								end
							end
						end
						return
					end
				end
			end)
			return
		end
	end
	for v31 in p_u_12.held do
		local v32 = p_u_12.held[v31]
		if not v32 then
			continue
		end
		p_u_12.held[v31] = nil
		if not v32:IsDescendantOf(game) then
			continue
		end
		v31.Parent = v32
	end
end
local function v_u_38(p33, p34) -- name: track
	-- upvalues: (copy) v_u_4, (ref) v_u_6
	if not v_u_4[p34] and p34:IsA("Model") then
		local v_u_35 = {
			["plot"] = nil,
			["station"] = nil,
			["holder"] = nil,
			["liquid"] = nil,
			["held"] = nil,
			["token"] = 0,
			["liquidConnection"] = nil,
			["plot"] = p33,
			["station"] = p34,
			["held"] = {}
		}
		v_u_4[p34] = v_u_35
		p34:GetAttributeChangedSignal("PourOwner"):Connect(function()
			-- upvalues: (ref) v_u_6, (copy) v_u_35
			v_u_6(v_u_35)
		end)
		p34.DescendantAdded:Connect(function(p36)
			-- upvalues: (ref) v_u_6, (copy) v_u_35
			if p36.Name == "SquishyPlaceHolder" or p36.Name == "PouringLiquid" then
				task.defer(v_u_6, v_u_35)
			end
		end)
		p34.Destroying:Connect(function()
			-- upvalues: (copy) v_u_35, (ref) v_u_4
			local v37 = v_u_35
			if v37.liquidConnection then
				v37.liquidConnection:Disconnect()
			end
			table.clear(v37.held)
			v_u_4[v37.station] = nil
		end)
		v_u_6(v_u_35)
	end
end
local function v_u_43(p_u_39) -- name: watchPlot
	-- upvalues: (copy) v_u_38
	task.spawn(function()
		-- upvalues: (copy) p_u_39, (ref) v_u_38
		local v40 = p_u_39:WaitForChild("WaxStations")
		for _, v41 in v40:GetChildren() do
			v_u_38(p_u_39, v41)
		end
		v40.ChildAdded:Connect(function(p42)
			-- upvalues: (ref) v_u_38, (ref) p_u_39
			v_u_38(p_u_39, p42)
		end)
	end)
end
local function v_u_45() -- name: evaluateAll
	-- upvalues: (copy) v_u_4, (ref) v_u_6
	for _, v44 in v_u_4 do
		v_u_6(v44)
	end
end
function v3.init(_) -- name: init
	-- upvalues: (copy) v_u_38, (copy) v_u_43, (copy) v_u_4, (copy) v_u_1, (ref) v_u_6, (copy) v_u_2, (copy) v_u_45, (ref) v_u_5
	local v46 = workspace:WaitForChild("Plots")
	for _, v_u_47 in v46:GetChildren() do
		task.spawn(function()
			-- upvalues: (copy) v_u_47, (ref) v_u_38
			local v48 = v_u_47:WaitForChild("WaxStations")
			for _, v49 in v48:GetChildren() do
				v_u_38(v_u_47, v49)
			end
			v48.ChildAdded:Connect(function(p50)
				-- upvalues: (ref) v_u_38, (ref) v_u_47
				v_u_38(v_u_47, p50)
			end)
		end)
	end
	v46.ChildAdded:Connect(v_u_43)
	v46.ChildRemoved:Connect(function(p51)
		-- upvalues: (ref) v_u_4
		for _, v52 in v_u_4 do
			if v52.plot ~= p51 then
				continue
			end
			if v52.liquidConnection then
				v52.liquidConnection:Disconnect()
			end
			table.clear(v52.held)
			v_u_4[v52.station] = nil
		end
	end)
	v_u_1:GetInstanceAddedSignal("Pouring"):Connect(function(p53)
		-- upvalues: (ref) v_u_4, (ref) v_u_6
		local v54 = v_u_4[p53]
		if v54 then
			v_u_6(v54)
		end
	end)
	v_u_1:GetInstanceRemovedSignal("Pouring"):Connect(function(p55)
		-- upvalues: (ref) v_u_4, (ref) v_u_6
		local v56 = v_u_4[p55]
		if v56 then
			v_u_6(v56)
		end
	end)
	v_u_2:GetAttributeChangedSignal("PlotNumber"):Connect(v_u_45)
	v_u_2:GetAttributeChangedSignal("IdleStationCullOff"):Connect(function()
		-- upvalues: (ref) v_u_5, (ref) v_u_2, (ref) v_u_4, (ref) v_u_6
		v_u_5 = v_u_2:GetAttribute("IdleStationCullOff") ~= true
		for _, v57 in v_u_4 do
			v_u_6(v57)
		end
	end)
end
return v3