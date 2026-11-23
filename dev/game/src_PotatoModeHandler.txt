local v_u_1 = game:GetService("Players").LocalPlayer
local v_u_2 = require(script.Parent:WaitForChild("ToppingCullHandler"))
local v3 = {}
local v_u_4 = false
local v_u_5 = {}
local v_u_6 = {}
local v_u_7 = nil
local function v_u_9(p8) -- name: isEffect
	return p8:IsA("ParticleEmitter") or p8:IsA("Trail") or (p8:IsA("Light") or p8:IsA("Fire") or (p8:IsA("Smoke") or p8:IsA("Sparkles")))
end
local function v_u_12(p_u_10) -- name: mute
	-- upvalues: (copy) v_u_5, (copy) v_u_6
	if v_u_5[p_u_10] == nil and p_u_10:IsDescendantOf(workspace) then
		if p_u_10:GetAttribute("KeepOnLow") ~= true then
			v_u_5[p_u_10] = p_u_10.Enabled
			p_u_10.Enabled = false
			v_u_6[p_u_10] = { p_u_10:GetPropertyChangedSignal("Enabled"):Connect(function()
					-- upvalues: (copy) p_u_10, (ref) v_u_5, (copy) p_u_10
					if p_u_10.Enabled then
						v_u_5[p_u_10] = true
						p_u_10.Enabled = false
					end
				end), p_u_10.Destroying:Connect(function()
					-- upvalues: (ref) v_u_6, (copy) p_u_10, (ref) v_u_5
					for _, v11 in v_u_6[p_u_10] or {} do
						v11:Disconnect()
					end
					v_u_6[p_u_10] = nil
					v_u_5[p_u_10] = nil
				end) }
		end
	else
		return
	end
end
local function v_u_17() -- name: restoreAll
	-- upvalues: (copy) v_u_6, (copy) v_u_5
	for _, v13 in v_u_6 do
		for _, v14 in v13 do
			v14:Disconnect()
		end
	end
	table.clear(v_u_6)
	for v15, v16 in v_u_5 do
		if not v15.Parent then
			continue
		end
		v15.Enabled = v16
	end
	table.clear(v_u_5)
end
local function v_u_22(p18) -- name: setLow
	-- upvalues: (ref) v_u_4, (copy) v_u_2, (ref) v_u_7, (copy) v_u_17, (copy) v_u_9, (copy) v_u_12
	if p18 == v_u_4 then
		return
	else
		v_u_4 = p18
		v_u_2.setEnabled(p18)
		if p18 then
			v_u_7 = workspace.DescendantAdded:Connect(function(p_u_19)
				-- upvalues: (ref) v_u_9, (ref) v_u_4, (ref) v_u_12
				if v_u_9(p_u_19) then
					task.defer(function()
						-- upvalues: (ref) v_u_4, (ref) v_u_12, (copy) p_u_19
						if v_u_4 then
							v_u_12(p_u_19)
						end
					end)
				end
			end)
			task.spawn(function()
				-- upvalues: (ref) v_u_4, (ref) v_u_9, (ref) v_u_12
				for v20, v21 in workspace:GetDescendants() do
					if not v_u_4 then
						return
					end
					if v_u_9(v21) then
						v_u_12(v21)
					end
					if v20 % 400 ~= 0 then
						continue
					end
					task.wait()
				end
			end)
		else
			if v_u_7 then
				v_u_7:Disconnect()
				v_u_7 = nil
			end
			v_u_17()
		end
	end
end
function v3.init(_) -- name: init
	-- upvalues: (copy) v_u_1, (copy) v_u_22
	v_u_1:GetAttributeChangedSignal("GraphicsLow"):Connect(function()
		-- upvalues: (ref) v_u_22, (ref) v_u_1
		v_u_22(v_u_1:GetAttribute("GraphicsLow") == true)
	end)
	v_u_22(v_u_1:GetAttribute("GraphicsLow") == true)
end
return v3