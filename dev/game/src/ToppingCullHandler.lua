local v_u_1 = {
	["High"] = {
		["mine"] = {
			["near"] = 8
		},
		["others"] = {
			["near"] = 3
		}
	},
	["Low"] = {
		["mine"] = {
			["near"] = 3
		},
		["others"] = {
			["near"] = -1
		}
	}
}
local v_u_2 = game:GetService("Players")
local v_u_3 = game:GetService("ReplicatedStorage")
local v_u_4 = require(v_u_3:WaitForChild("Modules"):WaitForChild("SquishyInfo"))
local v_u_5 = require(v_u_3:WaitForChild("Modules"):WaitForChild("PlotInfo"))
local v_u_6 = v_u_3:WaitForChild("Assets"):WaitForChild("Squishies")
local v_u_7 = v_u_2.LocalPlayer
local v_u_8 = {
	"Toppings",
	"Wax",
	"SolidWax",
	"Mesh"
}
local v_u_9 = {
	["Toppings"] = true,
	["Wax"] = true,
	["SolidWax"] = true,
	["Mesh"] = true
}
local v10 = {}
local v_u_11 = false
local v_u_12 = false
local v_u_13 = nil
local v_u_14 = {}
local v_u_15 = {}
local v_u_16 = {}
local v_u_17 = nil
local v_u_18 = nil
local v_u_19 = nil
local v_u_20 = nil
local v_u_21 = 0
local v_u_22 = {}
local v_u_23 = 1
local v_u_24 = false
local function v_u_37(p25) -- name: targetFor
	-- upvalues: (ref) v_u_19, (ref) v_u_20, (ref) v_u_18, (ref) v_u_11, (ref) v_u_14, (copy) v_u_1
	local v26 = v_u_19
	if v26 and (v_u_20 and p25.plot ~= v_u_18) then
		local v27 = p25.plot
		if v27 then
			v27 = v27:GetAttribute("StackBandScale")
		end
		local v28 = (typeof(v27) ~= "number" or v27 <= 0) and 1 or v27
		local v29 = v_u_18
		if v29 then
			v29 = v29:GetAttribute("StackBandScale")
		end
		if v28 ~= ((typeof(v29) ~= "number" or v29 <= 0) and 1 or v29) then
			local v30 = v_u_20
			local v31 = p25.plot
			if v31 then
				v31 = v31:GetAttribute("StackBandScale")
			end
			local v32 = v30 * ((typeof(v31) ~= "number" or v31 <= 0) and 1 or v31) / 24
			v26 = math.floor(v32)
		end
	end
	if not v26 then
		return 2
	end
	local v33 = (v_u_11 or not v_u_14[p25.plot]) and "Low" or "High"
	local v34 = p25.plot == v_u_18
	local v35 = p25.band - v26
	local v36 = math.abs(v35) <= v_u_1[v33][v34 and "mine" or "others"].near and 2 or 1
	return v34 and (v36 < 2 and (p25.band >= v26 - 2 and p25.band <= v26 + 1)) and 2 or v36
end
local function v_u_43(p38, p39) -- name: holdPart
	local v40 = p38.refs[p39]
	if v40 and (not p38.held[p39] and v40.Parent == p38.model) then
		if p39 == "Mesh" then
			local v41 = p38.plot
			if v41 then
				v41 = v41:GetAttribute("StackBandScale")
			end
			if ((typeof(v41) ~= "number" or v41 <= 0) and 1 or v41) ~= 1 and v40:IsA("BasePart") then
				v40.LocalTransparencyModifier = 1
				return
			end
		end
		p38.held[p39] = v40
		v40.Parent = nil
		local v42 = p38.held[p39]
		if v42 then
			p38.heldOffsets[p39] = p38.model:GetPivot():ToObjectSpace(v42:GetPivot())
		end
	end
end
local v_u_44 = {}
local function v_u_53(p45) -- name: restOf
	-- upvalues: (copy) v_u_44, (copy) v_u_6
	local v46 = p45.model.Name
	local v47 = v_u_44[v46]
	if v47 then
		return v47
	end
	local v48 = {}
	local v49 = v_u_6:FindFirstChild(v46)
	if v49 and v49:IsA("Model") then
		local v50 = v49:GetPivot()
		for _, v51 in { "Mesh", "Wax", "SolidWax" } do
			local v52 = v49:FindFirstChild(v51)
			if v52 then
				if not v52:IsA("BasePart") then
					v52 = v52:FindFirstChild("Mesh")
					if not (v52 and v52:IsA("BasePart")) then
						v52 = nil
					end
				end
			else
				v52 = nil
			end
			if not v52 then
				continue
			end
			v48[v51] = v50:ToObjectSpace(v52.CFrame)
		end
	end
	v_u_44[v46] = v48
	return v48
end
local function v_u_61(p54, p55, p56) -- name: snapToRest
	-- upvalues: (copy) v_u_53
	local v57 = v_u_53(p54)[p55]
	local v58
	if p56 then
		if p56:IsA("BasePart") then
			v58 = p56
		else
			v58 = p56:FindFirstChild("Mesh")
			if not (v58 and v58:IsA("BasePart")) then
				v58 = nil
			end
		end
	else
		v58 = nil
	end
	if not (v57 and v58) then
		return false
	end
	local v59 = p54.model:GetPivot() * v57 * v58.CFrame:Inverse()
	local _, v60 = v59:ToAxisAngle()
	if v59.Position.Magnitude >= 0.001 or math.abs(v60) >= 0.0001 then
		p56:PivotTo(v59 * p56:GetPivot())
	end
	return true
end
local function v_u_74(p62) -- name: placeHeld
	-- upvalues: (copy) v_u_53, (copy) v_u_61
	local v63 = p62.held.Mesh
	if v63 then
		if not v63:IsA("BasePart") then
			v63 = v63:FindFirstChild("Mesh")
			if not (v63 and v63:IsA("BasePart")) then
				v63 = nil
			end
		end
	else
		v63 = nil
	end
	local v64 = v_u_53(p62).Mesh
	local v65
	if v63 and v64 then
		v65 = p62.model:GetPivot() * v64 * v63.CFrame:Inverse()
	else
		v65 = nil
	end
	for v66, v67 in p62.held do
		if v66 == "Toppings" then
			if v65 then
				local _, v68 = v65:ToAxisAngle()
				if v65.Position.Magnitude >= 0.001 or math.abs(v68) >= 0.0001 then
					v67:PivotTo(v65 * v67:GetPivot())
				end
			else
				local v69 = p62.held[v66]
				local v70 = p62.heldOffsets[v66]
				if v69 and v70 then
					v69:PivotTo(p62.model:GetPivot() * v70)
				end
			end
		elseif not v_u_61(p62, v66, v67) then
			local v71 = p62.held[v66]
			local v72 = p62.heldOffsets[v66]
			if v71 and v72 then
				v71:PivotTo(p62.model:GetPivot() * v72)
			end
		end
		local v73 = p62.held[v66]
		if not v73 then
			continue
		end
		p62.heldOffsets[v66] = p62.model:GetPivot():ToObjectSpace(v73:GetPivot())
	end
end
local function v_u_79(p75, p76) -- name: releasePart
	local v77 = p75.refs.Mesh
	if p76 == "Mesh" and (v77 and v77:IsA("BasePart")) then
		v77.LocalTransparencyModifier = 0
	end
	local v78 = p75.held[p76]
	if v78 then
		p75.held[p76] = nil
		p75.heldOffsets[p76] = nil
		if p75.model.Parent == nil then
			v78:Destroy()
		else
			v78.Parent = p75.model
		end
	else
		return
	end
end
local v_u_80 = {}
local v_u_81 = false
local function v_u_87(p82) -- name: refreshWax
	local v83 = p82.proxy
	local v84 = p82.proxyWax
	local v85 = p82.refs.Mesh
	if v83 and (v84 and v85) then
		local v86 = p82.refs.Wax
		if v86 then
			v86 = v86:FindFirstChild("Mesh")
		end
		if p82.proxyBody then
			p82.proxyBody.Color = v85.Color
		end
		if p82.model:GetAttribute("HasWax") == true and (v86 and v86.Transparency < 0.95) then
			v84.Color = v85.Color:Lerp(v86.Color, 1 - v86.Transparency)
			v84.Transparency = 0
			if p82.waxRelative then
				v84.CFrame = p82.model:GetPivot() * p82.waxRelative
			end
			v84.Parent = v83
		else
			v84.Parent = nil
		end
	else
		return
	end
end
local function v_u_101(p_u_88) -- name: watchWax
	-- upvalues: (copy) v_u_15, (copy) v_u_87, (copy) v_u_101
	for _, v89 in p_u_88.waxConnections do
		v89:Disconnect()
	end
	table.clear(p_u_88.waxConnections)
	local v90 = p_u_88.refs.Wax
	local v91
	if v90 then
		v91 = v90:FindFirstChild("Mesh")
	else
		v91 = v90
	end
	if v91 then
		for _, v92 in { "Transparency", "Color" } do
			local v93 = p_u_88.waxConnections
			local v94 = v91:GetPropertyChangedSignal(v92)
			local function v96()
				-- upvalues: (copy) p_u_88, (ref) v_u_15, (ref) v_u_87
				local v_u_95 = p_u_88
				if not v_u_95.waxPending then
					v_u_95.waxPending = true
					task.delay(0.25, function()
						-- upvalues: (copy) v_u_95, (ref) v_u_15, (ref) v_u_87
						v_u_95.waxPending = false
						if v_u_15[v_u_95.model] == v_u_95 then
							v_u_87(v_u_95)
						end
					end)
				end
			end
			table.insert(v93, v94:Connect(v96))
		end
	elseif v90 then
		local v97 = p_u_88.waxConnections
		local v98 = v90.ChildAdded
		local function v100()
			-- upvalues: (ref) v_u_101, (copy) p_u_88, (ref) v_u_15, (ref) v_u_87
			v_u_101(p_u_88)
			local v_u_99 = p_u_88
			if not v_u_99.waxPending then
				v_u_99.waxPending = true
				task.delay(0.25, function()
					-- upvalues: (copy) v_u_99, (ref) v_u_15, (ref) v_u_87
					v_u_99.waxPending = false
					if v_u_15[v_u_99.model] == v_u_99 then
						v_u_87(v_u_99)
					end
				end)
			end
		end
		table.insert(v97, v98:Connect(v100))
	end
end
local function v_u_110(p102, p103) -- name: setPressed
	p102.pressed = p103
	if p102.proxy then
		local v104 = p102.model:GetPivot()
		if p102.press then
			for _, v105 in p102.press do
				local v106 = v105.part
				local v107
				if p103 then
					v107 = v105.down
				else
					v107 = v105.rest
				end
				v106.CFrame = v104 * v107
			end
		end
		if p102.proxyBody and p102.restSize then
			local v108 = p102.proxyBody
			local v109
			if p103 then
				v109 = p102.restSize * Vector3.new(1, 0.9, 1)
			else
				v109 = p102.restSize
			end
			v108.Size = v109
		end
	end
end
local v_u_111 = {}
local function v_u_131(p112, p113) -- name: attachProxy
	-- upvalues: (copy) v_u_111, (copy) v_u_80, (copy) v_u_87, (copy) v_u_110
	if p112.proxy and (p112.proxy.Parent == p112.model and p112.proxyBare == p113) then
		return
	else
		if p112.proxy then
			p112.proxy:Destroy()
			p112.proxy = nil
		end
		if p112.proxyWax then
			p112.proxyWax:Destroy()
			p112.proxyWax = nil
		end
		p112.proxyBody = nil
		p112.bodyRelative = nil
		p112.press = nil
		local v114
		if p113 then
			local v115 = p112.model.Name
			v114 = v_u_111[v115]
			if not v114 then
				local v116 = v_u_80[v115]
				if v116 then
					v114 = v116:Clone()
					local v117 = v114:FindFirstChild("Toppings")
					if v117 then
						v117:Destroy()
					end
					v_u_111[v115] = v114
				else
					v114 = nil
				end
			end
		else
			v114 = v_u_80[p112.model.Name]
		end
		if v114 and p112.model.Parent ~= nil then
			p112.proxyBare = p113
			local v118 = v114:Clone()
			local v119 = p112.model:GetPivot()
			v118.Name = "Proxy"
			v118:PivotTo(v119)
			local v120 = v118:FindFirstChild("Wax")
			local v121 = v118:FindFirstChild("Body")
			local v122
			if v120 then
				v122 = v119:ToObjectSpace(v120.CFrame)
			else
				v122 = nil
			end
			p112.waxRelative = v122
			local v123
			if v121 then
				v123 = v119:ToObjectSpace(v121.CFrame)
			else
				v123 = nil
			end
			p112.bodyRelative = v123
			p112.proxyWax = v120
			p112.proxyBody = v121
			local v124
			if v121 then
				v124 = v121.Size
			else
				v124 = nil
			end
			p112.restSize = v124
			local v125 = {}
			for _, v126 in v118:GetDescendants() do
				if not v126:IsA("BasePart") or (v126 == v120 or v126 == v121) then
					continue
				end
				local v127 = v119:ToObjectSpace(v126.CFrame)
				local v128 = (v127.Position - Vector3.new(0, 3, 0)).Magnitude / 8
				local v129 = {
					["part"] = v126,
					["rest"] = v127
				}
				local v130 = (1 - math.clamp(v128, 0, 1)) * -5
				v129.down = v127 + Vector3.new(0, v130, 0)
				table.insert(v125, v129)
			end
			p112.press = v125
			if v120 then
				v120.Parent = nil
			end
			v118.Parent = p112.model
			p112.proxy = v118
			v_u_87(p112)
			if p112.pressed then
				v_u_110(p112, true)
			end
		end
	end
end
local function v_u_138(p132) -- name: moveProxy
	local v133 = p132.proxy
	local v134 = p132.proxyBody
	local v135 = p132.bodyRelative
	if v133 then
		if v134 and v135 then
			local v136 = p132.model:GetPivot() * v135 * v134.CFrame:Inverse()
			local _, v137 = v136:ToAxisAngle()
			if v136.Position.Magnitude >= 0.01 or math.abs(v137) >= 0.001 then
				v133:PivotTo(v136 * v133:GetPivot())
			end
		else
			v133:PivotTo(p132.model:GetPivot())
			return
		end
	else
		return
	end
end
local function v_u_149(p139, p140) -- name: applyState
	-- upvalues: (ref) v_u_12, (ref) v_u_81, (copy) v_u_80, (copy) v_u_131, (copy) v_u_74, (copy) v_u_8, (copy) v_u_43, (copy) v_u_79, (ref) v_u_13
	local v141 = v_u_12
	if v141 then
		v141 = p139.high
	end
	if p140 == 2 then
		local v142 = p139.refs.Mesh
		local v143
		if v142 == nil then
			v143 = false
		else
			v143 = v142.Parent == p139.model and true or p139.held.Mesh == v142
		end
		p140 = not v143 and 1 or p140
	end
	if p140 == 1 then
		if v_u_81 and v_u_80[p139.model.Name] then
			v_u_131(p139, v141)
			if not p139.proxy then
				p139.wantProxy = true
				p140 = 2
			end
		else
			p140 = 2
		end
	end
	if v141 then
		v141 = p140 == 1
	end
	local v144 = v141 and 3 or p140
	if p139.applied ~= v144 then
		p139.applied = v144
		if v144 == 2 or v144 == 4 then
			v_u_74(p139)
		end
		for _, v145 in v_u_8 do
			local v146
			if v144 == 4 then
				v146 = v145 == "Toppings"
			else
				v146 = v144 ~= 2
			end
			if v146 then
				v_u_43(p139, v145)
			else
				v_u_79(p139, v145)
			end
		end
		if v144 ~= 1 and v144 ~= 3 then
			if p139.proxy then
				p139.proxy:Destroy()
				p139.proxy = nil
			end
			if p139.proxyWax then
				p139.proxyWax:Destroy()
				p139.proxyWax = nil
			end
			p139.proxyBody = nil
			p139.bodyRelative = nil
			p139.press = nil
		end
		if v141 then
			local v147 = p139.held.Toppings
			if v147 then
				if p139.model:GetAttribute("LocalToppings") then
					p139.held.Toppings = nil
					p139.heldOffsets.Toppings = nil
					if p139.refs.Toppings == v147 then
						p139.refs.Toppings = nil
					end
					v147:Destroy()
				end
			end
		elseif v144 == 2 and v_u_13 then
			local v148 = v_u_13
			task.defer(v148, p139.model)
		end
	end
end
local function v_u_154(p150, p151) -- name: processCell
	-- upvalues: (ref) v_u_12, (copy) v_u_149
	local v152 = p150.target
	for _, v153 in p150.butters do
		if v153.applied == (v_u_12 and (v153.high and v152 == 1) and 3 or v152) then
			continue
		end
		v_u_149(v153, v152)
		if p151 > os.clock() then
			continue
		end
		return false
	end
	p150.settled = v152
	return true
end
local function v_u_156() -- name: drain
	-- upvalues: (ref) v_u_24, (ref) v_u_23, (ref) v_u_22, (copy) v_u_154
	v_u_24 = true
	while v_u_23 <= #v_u_22 do
		local v155 = os.clock() + 0.004
		while v_u_23 <= #v_u_22 and v_u_154(v_u_22[v_u_23], v155) do
			v_u_23 = v_u_23 + 1
		end
		if v_u_23 > #v_u_22 then
			break
		end
		task.wait()
	end
	table.clear(v_u_22)
	v_u_23 = 1
	v_u_24 = false
end
local function v_u_168() -- name: retarget
	-- upvalues: (ref) v_u_19, (copy) v_u_16, (copy) v_u_37, (ref) v_u_18, (ref) v_u_22, (ref) v_u_23, (ref) v_u_24, (copy) v_u_156
	local v_u_157 = v_u_19 or 0
	local v158 = {}
	for _, v159 in v_u_16 do
		for _, v160 in v159 do
			v160.target = v_u_37(v160)
			if v160.settled == v160.target then
				continue
			end
			table.insert(v158, v160)
		end
	end
	table.sort(v158, function(p161, p162)
		-- upvalues: (ref) v_u_18, (copy) v_u_157
		local v163 = p161.plot == v_u_18 and 0 or 1000
		local v164 = p161.band - v_u_157
		local v165 = v163 + math.abs(v164)
		local v166 = p162.plot == v_u_18 and 0 or 1000
		local v167 = p162.band - v_u_157
		return v165 < v166 + math.abs(v167)
	end)
	v_u_22 = v158
	v_u_23 = 1
	if #v158 > 0 and not v_u_24 then
		task.spawn(v_u_156)
	end
end
local function v_u_179() -- name: refreshHighPlots
	-- upvalues: (copy) v_u_7, (copy) v_u_5, (ref) v_u_14, (copy) v_u_168
	local v169 = workspace:FindFirstChild("Plots")
	local v170 = v_u_7
	local v171 = tonumber(v170:GetAttribute("PlotNumber"))
	local v172 = v_u_5.plotCount
	local v173 = {}
	if v169 and v171 then
		for _, v174 in { v171, (v171 - 2) % v172 + 1, v171 % v172 + 1 } do
			local v175 = v169:FindFirstChild((tostring(v174)))
			if not v175 then
				continue
			end
			v173[v175] = true
		end
	end
	local v176 = false
	for v177 in v173 do
		if v_u_14[v177] then
			continue
		end
		v176 = true
	end
	for v178 in v_u_14 do
		if v173[v178] then
			continue
		end
		v176 = true
	end
	if v176 then
		v_u_14 = v173
		v_u_168()
	end
end
local function v_u_196(p180) -- name: place
	-- upvalues: (ref) v_u_17, (ref) v_u_12, (copy) v_u_149, (copy) v_u_16, (copy) v_u_37, (ref) v_u_22, (ref) v_u_24, (copy) v_u_156
	if v_u_17 then
		local v181 = p180.model:GetPivot().Position.Y - v_u_17
		local v182 = p180.plot
		if v182 then
			v182 = v182:GetAttribute("StackBandScale")
		end
		local v183 = v181 * ((typeof(v182) ~= "number" or v182 <= 0) and 1 or v182)
		local v184 = v183 / 24
		local v185 = math.floor(v184)
		local v186 = v183 / 6
		local v187 = math.floor(v186) + 1 > 100
		local v188 = v187 ~= p180.high
		p180.high = v187
		if p180.cell and p180.cell.band == v185 then
			if v188 and v_u_12 then
				v_u_149(p180, p180.cell.target)
			end
		else
			local v189 = p180.cell
			if v189 then
				p180.cell = nil
				v189.butters[p180.model] = nil
				if next(v189.butters) == nil then
					local v190 = v_u_16[v189.plot]
					if v190 and v190[v189.band] == v189 then
						v190[v189.band] = nil
					end
				end
			end
			local v191 = v_u_16[p180.plot]
			if not v191 then
				v191 = {}
				v_u_16[p180.plot] = v191
			end
			local v192 = v191[v185]
			if not v192 then
				v192 = {
					["plot"] = nil,
					["band"] = nil,
					["butters"] = nil,
					["target"] = 2,
					["settled"] = nil,
					["plot"] = p180.plot,
					["band"] = v185,
					["butters"] = {}
				}
				v192.target = v_u_37(v192)
				v191[v185] = v192
			end
			v192.butters[p180.model] = p180
			p180.cell = v192
			local v193 = p180.applied
			local v194 = v192.target
			if v193 ~= (v_u_12 and (p180.high and v194 == 1) and 3 or v194) then
				v192.settled = nil
				local v195 = v_u_22
				table.insert(v195, v192)
				if not v_u_24 then
					task.spawn(v_u_156)
				end
			end
		end
	else
		return
	end
end
local function v_u_209(p_u_197, p198) -- name: onPart
	-- upvalues: (copy) v_u_9, (copy) v_u_61, (copy) v_u_15, (copy) v_u_43, (copy) v_u_101, (copy) v_u_87, (copy) v_u_149
	if p198 == p_u_197.hitbox then
		return
	elseif p198.Name == "Hitbox" and p198:IsA("BasePart") then
		local v199 = p_u_197.held.Hitbox
		if v199 then
			v199:Destroy()
			p_u_197.held.Hitbox = nil
		end
		p_u_197.hitbox = p198
		p_u_197.refs.Hitbox = p198
		return
	elseif v_u_9[p198.Name] then
		local v_u_200 = p198.Name
		local v201 = p_u_197.held[v_u_200]
		if v201 and v201 ~= p198 then
			v201:Destroy()
			p_u_197.held[v_u_200] = nil
		end
		p_u_197.refs[v_u_200] = p198
		if v_u_200 ~= "Toppings" and p198.Parent == p_u_197.model then
			v_u_61(p_u_197, v_u_200, p198)
		end
		local v202 = p_u_197.applied
		local v203
		if v202 == 4 then
			v203 = v_u_200 == "Toppings"
		else
			v203 = v202 ~= 2
		end
		if v203 then
			task.defer(function()
				-- upvalues: (ref) v_u_15, (copy) p_u_197, (copy) v_u_200, (ref) v_u_43
				if v_u_15[p_u_197.model] == p_u_197 then
					local v204 = p_u_197.applied
					local v205 = v_u_200
					local v206
					if v204 == 4 then
						v206 = v205 == "Toppings"
					else
						v206 = v204 ~= 2
					end
					if v206 then
						v_u_43(p_u_197, v_u_200)
						if p_u_197.applied == 4 or p_u_197.applied == 3 then
							local v207 = p_u_197
							local v208 = v207.held.Toppings
							if v208 then
								if not v207.model:GetAttribute("LocalToppings") then
									return
								end
								v207.held.Toppings = nil
								v207.heldOffsets.Toppings = nil
								if v207.refs.Toppings == v208 then
									v207.refs.Toppings = nil
								end
								v208:Destroy()
							end
						end
					end
				end
			end)
		end
		if v_u_200 == "Wax" then
			v_u_101(p_u_197)
			if not p_u_197.waxPending then
				p_u_197.waxPending = true
				task.delay(0.25, function()
					-- upvalues: (copy) p_u_197, (ref) v_u_15, (ref) v_u_87
					p_u_197.waxPending = false
					if v_u_15[p_u_197.model] == p_u_197 then
						v_u_87(p_u_197)
					end
				end)
			end
		end
		if v_u_200 == "Mesh" then
			task.defer(function()
				-- upvalues: (ref) v_u_15, (copy) p_u_197, (ref) v_u_149
				if v_u_15[p_u_197.model] == p_u_197 and p_u_197.cell then
					p_u_197.wantProxy = false
					v_u_149(p_u_197, p_u_197.cell.target)
				end
			end)
		end
	end
end
local function v_u_226(p210, p211) -- name: addButter
	-- upvalues: (copy) v_u_15, (copy) v_u_4, (copy) v_u_9, (copy) v_u_101, (copy) v_u_87, (copy) v_u_209, (copy) v_u_149, (copy) v_u_138, (copy) v_u_196, (copy) v_u_74
	if p211:IsA("Model") and not v_u_15[p211] then
		local v212 = v_u_4[p211.Name]
		if not (v212 and v212.squishStyle) then
			local v_u_213 = {
				["model"] = nil,
				["plot"] = nil,
				["cell"] = nil,
				["applied"] = 2,
				["refs"] = nil,
				["held"] = nil,
				["heldOffsets"] = nil,
				["hitbox"] = nil,
				["proxy"] = nil,
				["proxyWax"] = nil,
				["proxyBody"] = nil,
				["waxRelative"] = nil,
				["bodyRelative"] = nil,
				["restSize"] = nil,
				["press"] = nil,
				["pressed"] = false,
				["wantProxy"] = false,
				["waxPending"] = false,
				["waxConnections"] = nil,
				["attributeConnection"] = nil,
				["moveConnection"] = nil,
				["partConnection"] = nil,
				["partRemovedConnection"] = nil,
				["movePending"] = false,
				["high"] = false,
				["proxyBare"] = false,
				["model"] = p211,
				["plot"] = p210,
				["refs"] = {},
				["held"] = {},
				["heldOffsets"] = {},
				["waxConnections"] = {}
			}
			for v214 in v_u_9 do
				local v215 = p211:FindFirstChild(v214)
				if not v215 then
					continue
				end
				v_u_213.refs[v214] = v215
			end
			v_u_15[p211] = v_u_213
			v_u_101(v_u_213)
			v_u_213.attributeConnection = p211:GetAttributeChangedSignal("HasWax"):Connect(function()
				-- upvalues: (copy) v_u_213, (ref) v_u_15, (ref) v_u_87
				local v_u_216 = v_u_213
				if not v_u_216.waxPending then
					v_u_216.waxPending = true
					task.delay(0.25, function()
						-- upvalues: (copy) v_u_216, (ref) v_u_15, (ref) v_u_87
						v_u_216.waxPending = false
						if v_u_15[v_u_216.model] == v_u_216 then
							v_u_87(v_u_216)
						end
					end)
				end
			end)
			v_u_213.partConnection = p211.ChildAdded:Connect(function(p217)
				-- upvalues: (ref) v_u_209, (copy) v_u_213
				v_u_209(v_u_213, p217)
			end)
			v_u_213.partRemovedConnection = p211.ChildRemoved:Connect(function(p218)
				-- upvalues: (copy) v_u_213, (ref) v_u_15, (ref) v_u_149
				local v_u_219 = v_u_213
				if p218 == v_u_219.refs.Mesh then
					if v_u_219.held.Mesh == p218 then
						return
					end
					task.defer(function()
						-- upvalues: (ref) v_u_15, (copy) v_u_219, (ref) v_u_149
						if v_u_15[v_u_219.model] == v_u_219 and v_u_219.cell then
							local v220 = v_u_219
							local v221 = v220.refs.Mesh
							local v222
							if v221 == nil then
								v222 = false
							else
								v222 = v221.Parent == v220.model and true or v220.held.Mesh == v221
							end
							if not v222 then
								v_u_149(v_u_219, v_u_219.cell.target)
							end
						end
					end)
				end
			end)
			v_u_213.moveConnection = p211:GetPropertyChangedSignal("WorldPivot"):Connect(function()
				-- upvalues: (copy) v_u_213, (ref) v_u_138, (ref) v_u_15, (ref) v_u_196, (ref) v_u_74, (ref) v_u_87
				local v_u_223 = v_u_213
				v_u_138(v_u_223)
				if not v_u_223.movePending then
					v_u_223.movePending = true
					task.delay(0.2, function()
						-- upvalues: (copy) v_u_223, (ref) v_u_15, (ref) v_u_196, (ref) v_u_74, (ref) v_u_138, (ref) v_u_87
						v_u_223.movePending = false
						if v_u_15[v_u_223.model] == v_u_223 then
							v_u_196(v_u_223)
							local v224 = v_u_223
							v_u_74(v224)
							if v224.proxy then
								v_u_138(v224)
								if v224.proxyWax and v224.proxyWax.Parent == nil then
									v_u_87(v224)
								end
							end
						end
					end)
				end
			end)
			local v225 = p211:FindFirstChild("Hitbox")
			if v225 and v225:IsA("BasePart") then
				v_u_213.hitbox = v225
				v_u_213.refs.Hitbox = v225
			end
			v_u_196(v_u_213)
		end
	else
		return
	end
end
local function v_u_233(p227) -- name: removeButter
	-- upvalues: (copy) v_u_15, (copy) v_u_16, (copy) v_u_74, (copy) v_u_79
	local v228 = v_u_15[p227]
	if v228 then
		v_u_15[p227] = nil
		if v228.partConnection then
			v228.partConnection:Disconnect()
		end
		if v228.partRemovedConnection then
			v228.partRemovedConnection:Disconnect()
		end
		if v228.moveConnection then
			v228.moveConnection:Disconnect()
		end
		local v229 = v228.cell
		if v229 then
			v228.cell = nil
			v229.butters[v228.model] = nil
			if next(v229.butters) == nil then
				local v230 = v_u_16[v229.plot]
				if v230 and v230[v229.band] == v229 then
					v230[v229.band] = nil
				end
			end
		end
		if v228.proxy then
			v228.proxy:Destroy()
			v228.proxy = nil
		end
		if v228.proxyWax then
			v228.proxyWax:Destroy()
			v228.proxyWax = nil
		end
		v228.proxyBody = nil
		v228.bodyRelative = nil
		v228.press = nil
		for _, v231 in v228.waxConnections do
			v231:Disconnect()
		end
		if v228.attributeConnection then
			v228.attributeConnection:Disconnect()
		end
		v_u_74(v228)
		for v232 in v228.held do
			v_u_79(v228, v232)
		end
	end
end
local function v_u_243(p_u_234) -- name: watchWaxStations
	-- upvalues: (copy) v_u_4, (copy) v_u_226, (copy) v_u_15, (copy) v_u_233
	local v235 = p_u_234:WaitForChild("WaxStations")
	v235.DescendantAdded:Connect(function(p236)
		-- upvalues: (ref) v_u_4, (ref) v_u_226, (copy) p_u_234
		local v237 = p236.Parent
		local v238 = p236:IsA("Model")
		if v238 then
			if v237 == nil or v237.Name ~= "SquishyPlaceHolder" then
				v238 = false
			else
				v238 = v_u_4[p236.Name] ~= nil
			end
		end
		if v238 then
			v_u_226(p_u_234, p236)
		end
	end)
	v235.DescendantRemoving:Connect(function(p239)
		-- upvalues: (ref) v_u_15, (ref) v_u_233
		if v_u_15[p239] then
			v_u_233(p239)
		end
	end)
	for _, v240 in v235:GetDescendants() do
		local v241 = v240.Parent
		local v242 = v240:IsA("Model")
		if v242 then
			if v241 == nil or v241.Name ~= "SquishyPlaceHolder" then
				v242 = false
			else
				v242 = v_u_4[v240.Name] ~= nil
			end
		end
		if not v242 then
			continue
		end
		v_u_226(p_u_234, v240)
	end
end
local function v_u_249(p_u_244) -- name: watchPlot
	-- upvalues: (copy) v_u_243, (copy) v_u_226, (copy) v_u_15, (copy) v_u_149, (copy) v_u_233
	task.spawn(v_u_243, p_u_244)
	local v245 = p_u_244:WaitForChild("SquishyStack")
	v245.ChildAdded:Connect(function(p246)
		-- upvalues: (ref) v_u_226, (copy) p_u_244, (ref) v_u_15, (ref) v_u_149
		v_u_226(p_u_244, p246)
		local v247 = v_u_15[p246]
		if v247 and v247.cell then
			v_u_149(v247, v247.cell.target)
		end
	end)
	v245.ChildRemoved:Connect(v_u_233)
	for _, v248 in v245:GetChildren() do
		v_u_226(p_u_244, v248)
	end
end
local function v_u_252(p250) -- name: guardHeld
	-- upvalues: (copy) v_u_4, (copy) v_u_233
	if p250:IsA("Model") and v_u_4[p250.Name] then
		v_u_233(p250)
		local v251 = p250:FindFirstChild("Proxy")
		if v251 then
			v251:Destroy()
		end
	end
end
local function v_u_256(p253) -- name: watchCharacter
	-- upvalues: (copy) v_u_252, (copy) v_u_4, (copy) v_u_233
	p253.ChildAdded:Connect(v_u_252)
	for _, v254 in p253:GetChildren() do
		if not v254:IsA("Model") then
			continue
		end
		if not v_u_4[v254.Name] then
			continue
		end
		v_u_233(v254)
		local v255 = v254:FindFirstChild("Proxy")
		if not v255 then
			continue
		end
		v255:Destroy()
	end
end
local function v_u_261(p257) -- name: watchPlayer
	-- upvalues: (copy) v_u_256, (copy) v_u_252, (copy) v_u_4, (copy) v_u_233
	p257.CharacterAdded:Connect(v_u_256)
	if p257.Character then
		local v258 = p257.Character
		v258.ChildAdded:Connect(v_u_252)
		for _, v259 in v258:GetChildren() do
			if not v259:IsA("Model") then
				continue
			end
			if not v_u_4[v259.Name] then
				continue
			end
			v_u_233(v259)
			local v260 = v259:FindFirstChild("Proxy")
			if not v260 then
				continue
			end
			v260:Destroy()
		end
	end
end
local function v_u_269(p262) -- name: plotUnderFoot
	local v263 = workspace:FindFirstChild("Plots")
	if not v263 then
		return nil
	end
	for _, v264 in v263:GetChildren() do
		local v265 = v264:FindFirstChild("Base")
		if not v265 then
			continue
		end
		local v266 = v265.CFrame:PointToObjectSpace(p262.Position)
		local v267 = v266.Y
		if math.abs(v267) > v265.Size.Y / 2 then
			continue
		end
		local v268 = v266.Z
		if math.abs(v268) > v265.Size.Z / 2 then
			continue
		end
		return v264
	end
	return nil
end
local function v_u_273() -- name: findOrigin
	local v270 = workspace:FindFirstChild("Plots")
	if not v270 then
		return nil
	end
	for _, v271 in v270:GetChildren() do
		local v272 = v271:FindFirstChild("Plate")
		if not v272 then
			continue
		end
		return v272.Position.Y
	end
	return nil
end
local function v_u_282() -- name: poll
	-- upvalues: (copy) v_u_7, (ref) v_u_17, (copy) v_u_273, (copy) v_u_15, (copy) v_u_196, (copy) v_u_269, (ref) v_u_18, (ref) v_u_21, (ref) v_u_19, (ref) v_u_20, (copy) v_u_168
	local v274 = v_u_7.Character
	if v274 then
		v274 = v274:FindFirstChild("HumanoidRootPart")
	end
	if v274 then
		if not v_u_17 then
			v_u_17 = v_u_273()
			if not v_u_17 then
				return
			end
			for _, v275 in v_u_15 do
				v_u_196(v275)
			end
		end
		local v276 = v_u_269(v274)
		if v276 == nil and v_u_18 ~= nil then
			v_u_21 = v_u_21 + 1
			if v_u_21 < 3 then
				v276 = v_u_18
			end
		else
			v_u_21 = 0
		end
		local v277 = v274.Position.Y - v_u_17
		local v278
		if v276 then
			v278 = v276:GetAttribute("StackBandScale")
		else
			v278 = v276
		end
		local v279 = v277 * ((typeof(v278) ~= "number" or v278 <= 0) and 1 or v278)
		local v280
		if v276 == v_u_18 then
			v280 = v_u_19
		else
			v280 = nil
		end
		v_u_20 = v277
		if not v280 or (v279 < v280 * 24 - 6 or (v280 + 1) * 24 + 6 <= v279) then
			local v281 = v279 / 24
			v280 = math.floor(v281)
		end
		if v276 ~= v_u_18 or v280 ~= v_u_19 then
			v_u_18 = v276
			v_u_19 = v280
			v_u_168()
		end
	end
end
function v10.toppingsOf(p283) -- name: toppingsOf
	-- upvalues: (copy) v_u_15
	local v284 = v_u_15[p283]
	return v284 and v284.held.Toppings or p283:FindFirstChild("Toppings")
end
function v10.getPart(p285, p286, p287) -- name: getPart
	-- upvalues: (copy) v_u_15
	local v288 = v_u_15[p285]
	if v288 then
		v288 = v288.held[p286]
	end
	if v288 then
		return v288
	elseif p287 then
		return p285:WaitForChild(p286, p287)
	else
		return p285:WaitForChild(p286)
	end
end
function v10.isCulled(p289) -- name: isCulled
	-- upvalues: (copy) v_u_15
	local v290 = v_u_15[p289]
	local v291
	if v290 == nil then
		v291 = false
	else
		v291 = v290.applied ~= 2
	end
	return v291
end
function v10.pulse(p292, p293) -- name: pulse
	-- upvalues: (copy) v_u_15, (copy) v_u_110
	local v294 = v_u_15[p292]
	if v294 then
		v_u_110(v294, p293)
	end
end
function v10.setEnabled(p295) -- name: setEnabled
	-- upvalues: (ref) v_u_11, (ref) v_u_12, (copy) v_u_16, (copy) v_u_168
	if p295 ~= v_u_11 then
		v_u_11 = p295
		v_u_12 = p295
		for _, v296 in v_u_16 do
			for _, v297 in v296 do
				v297.settled = nil
			end
		end
		v_u_168()
	end
end
function v10.onToppingsWanted(p298) -- name: onToppingsWanted
	-- upvalues: (ref) v_u_13
	v_u_13 = p298
end
local function v_u_301() -- name: loadProxies
	-- upvalues: (copy) v_u_3, (copy) v_u_80, (ref) v_u_81, (copy) v_u_15, (ref) v_u_12, (copy) v_u_149
	for _, v299 in v_u_3:WaitForChild("Assets"):WaitForChild("ButterProxies"):GetChildren() do
		if not v299:IsA("Model") then
			continue
		end
		v_u_80[v299.Name] = v299
	end
	v_u_81 = true
	for _, v300 in v_u_15 do
		if not v300.cell or v300.cell.target ~= 1 or v300.applied == (v_u_12 and v300.high and 3 or 1) then
			continue
		end
		v_u_149(v300, 1)
	end
end
local function v318() -- name: start
	-- upvalues: (copy) v_u_301, (copy) v_u_2, (copy) v_u_261, (copy) v_u_256, (copy) v_u_252, (copy) v_u_4, (copy) v_u_233, (copy) v_u_15, (copy) v_u_196, (copy) v_u_74, (copy) v_u_79, (copy) v_u_43, (ref) v_u_18, (ref) v_u_20, (ref) v_u_19, (copy) v_u_168, (copy) v_u_249, (copy) v_u_179, (copy) v_u_7, (ref) v_u_21, (copy) v_u_282
	task.spawn(v_u_301)
	v_u_2.PlayerAdded:Connect(v_u_261)
	for _, v302 in v_u_2:GetPlayers() do
		v302.CharacterAdded:Connect(v_u_256)
		if not v302.Character then
			continue
		end
		local v303 = v302.Character
		v303.ChildAdded:Connect(v_u_252)
		for _, v304 in v303:GetChildren() do
			if not v304:IsA("Model") then
				continue
			end
			if not v_u_4[v304.Name] then
				continue
			end
			v_u_233(v304)
			local v305 = v304:FindFirstChild("Proxy")
			if not v305 then
				continue
			end
			v305:Destroy()
		end
	end
	local v306 = workspace:WaitForChild("Plots")
	for _, v_u_307 in v306:GetChildren() do
		v_u_307:GetAttributeChangedSignal("StackBandScale"):Connect(function()
			-- upvalues: (ref) v_u_15, (copy) v_u_307, (ref) v_u_196, (ref) v_u_74, (ref) v_u_79, (ref) v_u_43, (ref) v_u_18, (ref) v_u_20, (ref) v_u_19, (ref) v_u_168
			for _, v308 in v_u_15 do
				if v308.plot ~= v_u_307 then
					continue
				end
				v_u_196(v308)
				if v308.applied == 2 then
					continue
				end
				v_u_74(v308)
				v_u_79(v308, "Mesh")
				v_u_43(v308, "Mesh")
			end
			if v_u_307 == v_u_18 and v_u_20 then
				local v309 = v_u_20
				local v310 = v_u_307
				if v310 then
					v310 = v310:GetAttribute("StackBandScale")
				end
				local v311 = v309 * ((typeof(v310) ~= "number" or v310 <= 0) and 1 or v310) / 24
				v_u_19 = math.floor(v311)
			end
			v_u_168()
		end)
		task.spawn(v_u_249, v_u_307)
	end
	v306.ChildAdded:Connect(function(p_u_312)
		-- upvalues: (ref) v_u_15, (ref) v_u_196, (ref) v_u_74, (ref) v_u_79, (ref) v_u_43, (ref) v_u_18, (ref) v_u_20, (ref) v_u_19, (ref) v_u_168, (ref) v_u_249, (ref) v_u_179
		p_u_312:GetAttributeChangedSignal("StackBandScale"):Connect(function()
			-- upvalues: (ref) v_u_15, (copy) p_u_312, (ref) v_u_196, (ref) v_u_74, (ref) v_u_79, (ref) v_u_43, (ref) v_u_18, (ref) v_u_20, (ref) v_u_19, (ref) v_u_168
			for _, v313 in v_u_15 do
				if v313.plot ~= p_u_312 then
					continue
				end
				v_u_196(v313)
				if v313.applied == 2 then
					continue
				end
				v_u_74(v313)
				v_u_79(v313, "Mesh")
				v_u_43(v313, "Mesh")
			end
			if p_u_312 == v_u_18 and v_u_20 then
				local v314 = v_u_20
				local v315 = p_u_312
				if v315 then
					v315 = v315:GetAttribute("StackBandScale")
				end
				local v316 = v314 * ((typeof(v315) ~= "number" or v315 <= 0) and 1 or v315) / 24
				v_u_19 = math.floor(v316)
			end
			v_u_168()
		end)
		task.spawn(v_u_249, p_u_312)
		v_u_179()
	end)
	v306.ChildRemoved:Connect(v_u_179)
	v_u_7:GetAttributeChangedSignal("PlotNumber"):Connect(v_u_179)
	v_u_2.PlayerAdded:Connect(v_u_179)
	v_u_2.PlayerRemoving:Connect(function()
		-- upvalues: (ref) v_u_179
		task.defer(v_u_179)
	end)
	v_u_179()
	v_u_7.CharacterAdded:Connect(function(p317)
		-- upvalues: (ref) v_u_21, (ref) v_u_282
		p317:WaitForChild("HumanoidRootPart")
		v_u_21 = 3
		v_u_282()
	end)
	while true do
		v_u_282()
		task.wait(0.25)
	end
end
task.spawn(v318)
return v10