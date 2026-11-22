local v_u_1 = game:GetService("Players").LocalPlayer
local v2 = {}
local v_u_3 = {}
local function v_u_9(p_u_4) -- name: hold
	-- upvalues: (copy) v_u_3
	if not v_u_3[p_u_4] then
		local v5 = {}
		for _, v6 in p_u_4:GetChildren() do
			local v7 = v6:IsA("BasePart")
			if v7 then
				if (v6.Name == "Bulb" or v6.Name == "Wire") and v6:GetAttribute("StairGap") ~= true then
					v7 = v6:FindFirstChildWhichIsA("Light") == nil
				else
					v7 = false
				end
			end
			if not v7 then
				continue
			end
			table.insert(v5, v6)
		end
		for _, v8 in v5 do
			v8.Parent = nil
		end
		v_u_3[p_u_4] = v5
		p_u_4.Destroying:Once(function()
			-- upvalues: (ref) v_u_3, (copy) p_u_4
			v_u_3[p_u_4] = nil
		end)
	end
end
function v2.init() -- name: init
	-- upvalues: (copy) v_u_1, (copy) v_u_3, (copy) v_u_9
	local v10 = workspace:WaitForChild("Plots")
	while true do
		local v11 = workspace.CurrentCamera
		local v12 = v_u_1
		local v13 = tostring(v12:GetAttribute("PlotNumber"))
		if v11 then
			local v14 = v11.CFrame.Position
			for _, v15 in v10:GetChildren() do
				local v16 = v15:FindFirstChild("SkinProps")
				if v16 then
					v16 = v16:FindFirstChild("FairyLights")
				end
				if not (v16 and v15:IsA("Model")) then
					continue
				end
				local v17 = v15:GetPivot().Position
				local v18 = Vector2.new(v14.X - v17.X, v14.Z - v17.Z).Magnitude
				local v19 = v15.Name == v13
				for _, v20 in v16:GetChildren() do
					if v19 or v18 < 200 then
						local v21 = v_u_3[v20]
						if not v21 then
							continue
						end
						v_u_3[v20] = nil
						for _, v22 in v21 do
							v22.Parent = v20
						end
					else
						if v18 <= 220 then
							continue
						end
						v_u_9(v20)
					end
				end
			end
		end
		task.wait(1)
	end
end
return v2