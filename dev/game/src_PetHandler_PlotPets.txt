local v_u_1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v3 = v2:WaitForChild("Modules")
local v_u_4 = require(v3:WaitForChild("PetInfo"))
local v_u_5 = require(v3:WaitForChild("PlotInfo"))
local v_u_6 = require(v3:WaitForChild("Abbreviate"))
local v_u_7 = v2:WaitForChild("Assets"):WaitForChild("PetTemplates"):WaitForChild("PetNameTag")
local v_u_8 = require(script.Parent:WaitForChild("Walker"))
local v_u_9 = require(script.Parent:WaitForChild("Fx"))
local v_u_10 = require(script.Parent:WaitForChild("Data"))
local v_u_11 = require(script.Parent:WaitForChild("HoverCard"))
local v_u_12 = {}
local v_u_13 = {}
local v_u_14 = {}
local v_u_15 = {}
local v_u_16 = nil
function v_u_12.setModelMaker(p17) -- name: setModelMaker
	-- upvalues: (ref) v_u_16
	v_u_16 = p17
end
local function v_u_25(p18) -- name: area
	-- upvalues: (copy) v_u_10
	local v19 = v_u_10.plot(p18)
	local v20
	if v19 then
		v20 = v19:FindFirstChild("Plate")
	else
		v20 = v19
	end
	if v19 then
		v19 = v19:FindFirstChild("Lever")
	end
	if not (v20 and v19) then
		return nil, Vector3.new(0, 0, 0), Vector3.new(0, 0, 0), 0, 0
	end
	local v21 = (v19:GetPivot().Position - v20.Position) * Vector3.new(1, 0, 1)
	local v22 = v21.Magnitude
	if v22 < 1 then
		return nil, Vector3.new(0, 0, 0), Vector3.new(0, 0, 0), 0, 0
	end
	local v23 = v21.Unit
	local v24 = v23:Cross(Vector3.new(0, 1, 0))
	return v20.Position, v23, v24, v22 * 0.5, v22 * 0.7
end
local function v_u_39(p26, p27) -- name: areaSpot
	-- upvalues: (copy) v_u_25
	local v28, v29, v30, v31, v32 = v_u_25(p26)
	if not v28 then
		return nil
	end
	local v33 = -1
	local v34 = nil
	for _ = 1, 10 do
		local v35 = v28 + v29 * (v31 + math.random() * (v32 - v31)) + v30 * ((math.random() * 2 - 1) * 14)
		local v36 = (1 / 0)
		for _, v37 in p27 or {} do
			local v38 = ((v37 - v35) * Vector3.new(1, 0, 1)).Magnitude
			v36 = math.min(v36, v38)
		end
		if v36 >= 3.5 then
			return v35
		end
		if v33 >= v36 then
			break
		end
		v34 = v35
		v33 = v36
	end
	return v34
end
function v_u_12.homeSpot(p40) -- name: homeSpot
	-- upvalues: (copy) v_u_13, (copy) v_u_39
	local v41 = v_u_13[p40]
	local v42 = {}
	if v41 then
		for _, v43 in v41.pets do
			local v44 = v43.walker.target or v43.walker.position
			table.insert(v42, v44)
		end
	end
	return v_u_39(p40, v42)
end
local function v_u_50(p45, p46) -- name: otherSpots
	local v47 = {}
	for _, v48 in p45.pets do
		if v48 == p46 then
			continue
		end
		local v49 = v48.walker.target or v48.walker.position
		table.insert(v47, v49)
	end
	return v47
end
local function v_u_54(p51, p52) -- name: wander
	-- upvalues: (copy) v_u_39, (copy) v_u_50
	task.wait(math.random() * 3)
	while p52.model.Parent do
		local v53 = not (p52.owner.anchor or (p52.busy or (p52.walker:isPaused() or p52.walker:isWalking()))) and v_u_39(p51, (v_u_50(p52.owner, p52)))
		if v53 then
			p52.walker:walkTo(v53, 4)
		end
		task.wait(4 + math.random() * 5)
	end
end
local function v_u_114(p_u_55, p56, p57) -- name: gather
	-- upvalues: (copy) v_u_1, (copy) v_u_10
	local v58 = p57.Position
	p56.anchor = v58
	local v59 = workspace.CurrentCamera
	local v60
	if p_u_55 == v_u_1.LocalPlayer and v59 then
		v60 = v59.CFrame.LookVector
	else
		v60 = p57.CFrame.LookVector
	end
	local v61 = v60 * Vector3.new(1, 0, 1)
	local v62 = v61.Magnitude <= 0.1 and Vector3.new(0, 0, -1) or v61.Unit
	local v63 = v62.X
	local v64 = v62.Z
	local v65 = math.atan2(v63, v64)
	local v66 = {}
	for _, v67 in p56.pets do
		table.insert(v66, v67)
	end
	table.sort(v66, function(p68, p69)
		return p68.id < p69.id
	end)
	local v70 = v_u_10.plot(p_u_55)
	if v70 then
		v70 = v70:FindFirstChild("Plate")
	end
	local v71 = not v70 and 0 or v70.Size.X / 2 + 3
	local v72 = 5
	local v73 = 0
	local v74 = {}
	for _ = 1, #v66 do
		local v75 = 4.5 / v72
		local v76 = v73 // 2 * v75 + 0.6108652381980153
		if v76 > 2.6179938779914944 then
			v72 = v72 + 4.5
			local _ = 4.5 / v72
			v73 = 0
			v76 = 0.6108652381980153
		end
		local v77 = v65 + (v73 % 2 == 0 and 1 or -1) * v76
		local v78 = math.sin(v77)
		local v79 = math.cos(v77)
		local v80 = v58 + Vector3.new(v78, 0, v79) * v72
		if v70 then
			local v81 = (v80 - v70.Position) * Vector3.new(1, 0, 1)
			if v71 > v81.Magnitude then
				local v82
				if v81.Magnitude > 0.01 then
					v82 = v81.Unit
				else
					v82 = v62
				end
				local v83 = v70.Position.X
				local v84 = v80.Y
				local v85 = v70.Position.Z
				v80 = Vector3.new(v83, v84, v85) + v82 * v71
			end
		end
		table.insert(v74, v80)
		v73 = v73 + 1
	end
	for _ = 1, 8 do
		local v86 = false
		for v87 = 1, #v74 do
			for v88 = v87 + 1, #v74 do
				local v89 = (v74[v88] - v74[v87]) * Vector3.new(1, 0, 1)
				local v90 = v89.Magnitude
				if v90 >= 4.5 then
					continue
				end
				local v91
				if v90 > 0.01 then
					v91 = v89.Unit
				else
					local v92 = v87 + v88
					local v93 = math.cos(v92)
					local v94 = v87 + v88
					local v95 = math.sin(v94)
					v91 = Vector3.new(v93, 0, v95)
				end
				local v96 = v91 * ((4.5 - v90) / 2)
				local v97 = v74[v87] - v96
				if v70 then
					local v98 = (v97 - v70.Position) * Vector3.new(1, 0, 1)
					if v71 > v98.Magnitude then
						local v99
						if v98.Magnitude > 0.01 then
							v99 = v98.Unit
						else
							v99 = v62
						end
						local v100 = v70.Position.X
						local v101 = v97.Y
						local v102 = v70.Position.Z
						v97 = Vector3.new(v100, v101, v102) + v99 * v71
					end
				end
				v74[v87] = v97
				local v103 = v74[v88] + v96
				if v70 then
					local v104 = (v103 - v70.Position) * Vector3.new(1, 0, 1)
					if v71 > v104.Magnitude then
						local v105
						if v104.Magnitude > 0.01 then
							v105 = v104.Unit
						else
							v105 = v62
						end
						local v106 = v70.Position.X
						local v107 = v103.Y
						local v108 = v70.Position.Z
						v103 = Vector3.new(v106, v107, v108) + v105 * v71
					end
				end
				v74[v88] = v103
				v86 = true
			end
		end
		if v86 then
			break
		end
	end
	for v109, v_u_110 in v66 do
		local v111 = v74[v109]
		v_u_110.slot = v111
		if v_u_110.busy then
			continue
		end
		v_u_110.walker:walkTo(v111, 4, function()
			-- upvalues: (copy) p_u_55, (copy) v_u_110
			local v112 = v_u_110
			local v113 = p_u_55.Character
			if v113 then
				v113 = v113:FindFirstChild("HumanoidRootPart")
			end
			if v113 then
				v112.walker:face(v113.Position)
			end
		end)
	end
end
local function v_u_122() -- name: gatherLoop
	-- upvalues: (copy) v_u_13, (copy) v_u_114
	while true do
		task.wait(0.25)
		for v115, v116 in v_u_13 do
			local v117 = v115.Character
			if v117 then
				v117 = v117:FindFirstChild("HumanoidRootPart")
			end
			if v117 and next(v116.pets) ~= nil then
				local v118 = v117.Position
				if v116.anchor and ((v118 - v116.anchor) * Vector3.new(1, 0, 1)).Magnitude > 10 then
					v116.anchor = nil
					for _, v119 in v116.pets do
						v119.slot = nil
					end
				end
				if v116.anchor then
					continue
				end
				for _, v120 in v116.pets do
					if ((v120.walker.position - v118) * Vector3.new(1, 0, 1)).Magnitude > 8 then
						continue
					end
					v_u_114(v115, v116, v117)
				end
			else
				if not v116.anchor then
					continue
				end
				v116.anchor = nil
				for _, v121 in v116.pets do
					v121.slot = nil
				end
			end
		end
	end
end
local function v_u_127(p123, p124, p125) -- name: removePet
	-- upvalues: (copy) v_u_9
	local v126 = p123.pets[p124]
	if v126 then
		p123.pets[p124] = nil
		if p125 then
			v_u_9.sparkle(v126.walker.position + Vector3.new(0, 1, 0), Color3.new(1, 1, 1), 8)
		end
		v126.walker:destroy()
		v126.model:Destroy()
	end
end
local function v_u_130(p128) -- name: cheer
	for _, v_u_129 in p128.pets do
		task.delay(math.random() * 0.25, function()
			-- upvalues: (copy) v_u_129
			if not v_u_129.busy then
				v_u_129.walker:jump(1.2, 0.4)
			end
		end)
	end
end
local function v_u_134(p131, p_u_132) -- name: watchStack
	-- upvalues: (copy) v_u_10, (copy) v_u_130
	local v133 = v_u_10.plot(p131)
	if v133 then
		v133 = v133:FindFirstChild("SquishyStack")
	end
	if v133 ~= p_u_132.stackFolder then
		if p_u_132.stackConnection then
			p_u_132.stackConnection:Disconnect()
			p_u_132.stackConnection = nil
		end
		p_u_132.stackFolder = v133
		if v133 then
			p_u_132.stackConnection = v133.ChildAdded:Connect(function()
				-- upvalues: (ref) v_u_130, (copy) p_u_132
				v_u_130(p_u_132)
			end)
		end
	end
end
local function v_u_145(p135, p136, p137) -- name: label
	-- upvalues: (copy) v_u_4, (copy) v_u_7, (copy) v_u_11
	local v138 = p137.nickname
	local v139
	if typeof(v138) == "string" and p137.nickname ~= "" then
		v139 = p137.nickname
	else
		v139 = nil
	end
	p136.model:SetAttribute("OwnerId", p135.UserId)
	p136.model:SetAttribute("PetId", p136.id)
	p136.model:SetAttribute("Pet", p137.name)
	p136.model:SetAttribute("Nickname", v139)
	p136.model:SetAttribute("Gender", p137.gender)
	p136.model:SetAttribute("Variant", p137.variant)
	p136.model:SetAttribute("Age", v_u_4.age(p137.ageSeconds))
	local v140 = p136.model:FindFirstChild("Body")
	if v140 then
		local v141 = v140:FindFirstChild("PetNameTag")
		if v139 then
			if not v141 then
				v141 = v_u_7:Clone()
				v141.Adornee = v140
				local v142 = p136.model:GetExtentsSize().Y + 0.6
				v141.StudsOffsetWorldSpace = Vector3.new(0, v142, 0)
				v141.Parent = v140
			end
			local v143 = v_u_4.Genders[p137.gender]
			local v144 = not v143 and "" or (" <font color=\"#%*\">%*</font>"):format(v143.color:ToHex(), v143.symbol)
			v141:FindFirstChild("NameLabel").Text = v_u_11.escape(v139) .. v144
		elseif v141 then
			v141:Destroy()
		end
	else
		return
	end
end
local function v_u_162(p146) -- name: refresh
	-- upvalues: (copy) v_u_13, (copy) v_u_10, (copy) v_u_127, (copy) v_u_134, (copy) v_u_4, (copy) v_u_145, (copy) v_u_14, (copy) v_u_15, (ref) v_u_16, (copy) v_u_8, (copy) v_u_39, (copy) v_u_50, (copy) v_u_114, (copy) v_u_54
	local v147 = v_u_13[p146]
	if v147 then
		local v148 = v_u_10.plot(p146)
		if v148 then
			v148 = v148:FindFirstChild("Plate")
		end
		local v149 = v_u_10.get(p146)
		local v150 = {}
		if v148 then
			for _, v151 in v149.equipped do
				if table.find(v149.arriving, v151) then
					continue
				end
				v150[v151] = true
			end
		end
		for v152 in v147.pets do
			if v150[v152] then
				continue
			end
			v_u_127(v147, v152, true)
		end
		if v148 then
			v_u_134(p146, v147)
			for v153 in v150 do
				local v154 = v_u_10.find(v149, v153)
				if not (v154 and v_u_4.Pets[v154.name]) then
					continue
				end
				local v155 = v147.pets[v153]
				if v155 then
					v_u_145(p146, v155, v154)
				else
					local v156 = ("%*:%*"):format(p146.UserId, v153)
					local v157 = v_u_14[v156]
					if not v157 and (v_u_15[v156] or 0) > os.clock() then
						continue
					end
					local v158, v159
					if v157 then
						v_u_14[v156] = nil
						v158 = v157.model
						v159 = v157.walker
					else
						v158 = v_u_16(v154.name, v154.variant)
						v159 = v_u_8.new(v158, v_u_39(p146, (v_u_50(v147, nil))) or v148.Position)
					end
					local v160 = {
						["id"] = nil,
						["name"] = nil,
						["model"] = nil,
						["walker"] = nil,
						["busy"] = false,
						["owner"] = nil,
						["slot"] = nil,
						["id"] = v153,
						["name"] = v154.name,
						["model"] = v158,
						["walker"] = v159,
						["owner"] = v147
					}
					v147.pets[v153] = v160
					v_u_145(p146, v160, v154)
					if v147.anchor then
						local v161 = p146.Character
						if v161 then
							v161 = v161:FindFirstChild("HumanoidRootPart")
						end
						if v161 then
							v_u_114(p146, v147, v161)
						end
					end
					task.spawn(v_u_54, p146, v160)
				end
			end
		end
	else
		return
	end
end
function v_u_12.expect(p163, p164) -- name: expect
	-- upvalues: (copy) v_u_15
	v_u_15[("%*:%*"):format(p163, p164)] = os.clock() + 20
end
function v_u_12.receive(p165, p166, p167, p168) -- name: receive
	-- upvalues: (copy) v_u_15, (copy) v_u_14, (copy) v_u_1, (copy) v_u_162, (copy) v_u_9
	local v_u_169 = ("%*:%*"):format(p165, p166)
	v_u_15[v_u_169] = nil
	v_u_14[v_u_169] = {
		["model"] = p167,
		["walker"] = p168
	}
	local v170 = v_u_1:GetPlayerByUserId(p165)
	if v170 then
		v_u_162(v170)
	end
	task.delay(6, function()
		-- upvalues: (ref) v_u_14, (copy) v_u_169, (ref) v_u_9
		local v171 = v_u_14[v_u_169]
		if v171 then
			v_u_14[v_u_169] = nil
			v_u_9.sparkle(v171.walker.position + Vector3.new(0, 1, 0), Color3.new(1, 1, 1), 8)
			v171.walker:destroy()
			v171.model:Destroy()
		end
	end)
end
local function v_u_177(p172, p173) -- name: findPet
	-- upvalues: (copy) v_u_1, (copy) v_u_13
	local v174 = v_u_1:GetPlayerByUserId(p172)
	local v175
	if v174 then
		v175 = v_u_13[v174]
	else
		v175 = v174
	end
	if not v175 then
		return v174, nil
	end
	for _, v176 in v175.pets do
		if not p173(v176.name) or v176.busy then
			continue
		end
		return v174, v176
	end
	return v174, nil
end
local function v_u_182(p_u_178, p179, p_u_180) -- name: errand
	p_u_178.busy = true
	p_u_178.walker.busy = true
	local function v_u_181() -- name: done
		-- upvalues: (copy) p_u_178
		if p_u_178.busy then
			p_u_178.busy = false
			p_u_178.walker.busy = false
			if p_u_178.slot and p_u_178.owner.anchor then
				p_u_178.walker:walkTo(p_u_178.slot, 4)
			end
		end
	end
	p_u_178.walker:walkTo(p179, 11, function()
		-- upvalues: (copy) p_u_178, (copy) p_u_180, (copy) v_u_181
		p_u_178.walker:jump(1.2, 0.4)
		p_u_180()
		task.delay(1.2, v_u_181)
	end)
	task.delay(8, v_u_181)
end
function v_u_12.onStir(p183, p184, p185, p_u_186, p_u_187) -- name: onStir
	-- upvalues: (copy) v_u_1, (copy) v_u_13, (copy) v_u_10, (copy) v_u_9, (copy) v_u_177, (copy) v_u_4, (copy) v_u_5, (copy) v_u_182
	local v188 = v_u_1:GetPlayerByUserId(p183)
	local v189
	if v188 then
		v189 = v_u_13[v188]
	else
		v189 = v188
	end
	local v_u_190
	if v188 then
		v_u_190 = v_u_10.plot(v188)
	else
		v_u_190 = v188
	end
	if v_u_190 then
		v_u_190 = v_u_190:FindFirstChild("WaxStations")
	end
	if v_u_190 then
		v_u_190 = v_u_190:FindFirstChild((tostring(p185)))
	end
	if v_u_190 then
		v_u_190 = v_u_190:FindFirstChild("SquishyPlaceHolder")
	end
	if v_u_190 then
		local function v191() -- name: show
			-- upvalues: (ref) v_u_9, (copy) v_u_190, (copy) p_u_187, (copy) p_u_186
			v_u_9.sparkle(v_u_190.Position + Vector3.new(0, 1.5, 0), Color3.fromRGB(150, 220, 255), 8)
			v_u_9.floatText(v_u_190.Position + Vector3.new(0, 3, 0), p_u_187 or ("-%*s"):format(p_u_186), Color3.fromRGB(150, 230, 255), 4)
			v_u_9.play("SatisfyingClick", 1.3, 0.6, v_u_190)
		end
		local v192 = nil
		if v189 and p184 then
			v192 = v189.pets[p184]
		elseif not p184 then
			local v193
			v193, v192 = v_u_177(p183, function(p194)
				-- upvalues: (ref) v_u_4
				local v195 = v_u_4.Pets[p194].boost.kind
				return v195 == "headStart" and true or v195 == "socialHeadStart"
			end)
		end
		if v192 and (not v192.busy and v_u_5.groundWaxStationCount >= p185) then
			local v196 = v_u_10.plot(v188)
			if v196 then
				v196 = v196:FindFirstChild("Plate")
			end
			local v197 = not v196 and Vector3.new(0, 0, 0) or (v196.Position - v_u_190.Position).Unit * 3
			local v198 = v_u_182
			local v199 = v_u_190.Position
			local v200 = v197.X
			local v201 = v197.Z
			v198(v192, v199 + Vector3.new(v200, 0, v201), v191)
		else
			v191()
		end
	else
		return
	end
end
function v_u_12.onHeadStart(p202, p203, p204) -- name: onHeadStart
	-- upvalues: (copy) v_u_12
	v_u_12.onStir(p202, nil, p203, p204, "Head start!")
end
function v_u_12.onGift(p205, p206, p207) -- name: onGift
	-- upvalues: (copy) v_u_1, (copy) v_u_13, (copy) v_u_9, (copy) v_u_6
	local v208 = v_u_1:GetPlayerByUserId(p205)
	local v209
	if v208 then
		v209 = v_u_13[v208]
	else
		v209 = v208
	end
	if v209 then
		v209 = v209.pets[p206]
	end
	if v209 then
		v209.walker:jump(1, 0.4)
		v_u_9.sparkle(v209.walker.position + Vector3.new(0, 2, 0), Color3.fromRGB(140, 230, 120), 8)
		v_u_9.floatText(v209.walker.position + Vector3.new(0, 4, 0), ("+$%*"):format((v_u_6(p207))), Color3.fromRGB(150, 240, 130), 4)
		if v208 == v_u_1.LocalPlayer then
			v_u_9.play("SatisfyingClick", 1.2, 0.6)
		end
	end
end
function v_u_12.onLucky(p210, p_u_211) -- name: onLucky
	-- upvalues: (copy) v_u_177, (copy) v_u_4, (copy) v_u_10, (copy) v_u_9, (copy) v_u_182
	local v_u_213, v214 = v_u_177(p210, function(p212)
		-- upvalues: (ref) v_u_4
		return v_u_4.Pets[p212].boost.kind == "luckyPull"
	end)
	if v_u_213 then
		v_u_213 = v_u_10.plot(v_u_213)
	end
	if v_u_213 then
		v_u_213 = v_u_213:FindFirstChild("Lever")
	end
	if v_u_213 then
		local v_u_215 = v_u_213:GetPivot().Position
		local function v216() -- name: show
			-- upvalues: (ref) v_u_9, (copy) v_u_215, (copy) p_u_211, (copy) v_u_213
			v_u_9.sparkle(v_u_215 + Vector3.new(0, 3, 0), Color3.fromRGB(255, 220, 90), 8)
			v_u_9.floatText(v_u_215 + Vector3.new(0, 6, 0), ("Lucky pull! +%* chance%*"):format(p_u_211, p_u_211 == 1 and "" or "s"), Color3.fromRGB(255, 235, 150), 5)
			v_u_9.play("SatisfyingClick", 1.1, 0.8, v_u_213.PrimaryPart)
		end
		if v214 then
			v_u_182(v214, v_u_215 + Vector3.new(2.5, 0, 0), v216)
		else
			v216()
		end
	else
		return
	end
end
function v_u_12.onGlazed(p217, p_u_218) -- name: onGlazed
	-- upvalues: (copy) v_u_177, (copy) v_u_4, (copy) v_u_9
	local _, v220 = v_u_177(p217, function(p219)
		-- upvalues: (ref) v_u_4, (copy) p_u_218
		return v_u_4.Pets[p219].boost.kind == (p_u_218 or "glaze")
	end)
	if v220 then
		v220.walker:jump(1, 0.4)
		v_u_9.sparkle(v220.walker.position + Vector3.new(0, 2, 0), Color3.fromRGB(255, 215, 80), 8)
	end
end
local function v_u_226(p_u_221) -- name: track
	-- upvalues: (copy) v_u_13, (copy) v_u_162
	if not v_u_13[p_u_221] then
		v_u_13[p_u_221] = {
			["pets"] = nil,
			["anchor"] = nil,
			["pets"] = {}
		}
		p_u_221:GetAttributeChangedSignal("PetsData"):Connect(function()
			-- upvalues: (ref) v_u_162, (copy) p_u_221
			v_u_162(p_u_221)
		end)
		p_u_221:GetAttributeChangedSignal("PlotNumber"):Connect(function()
			-- upvalues: (ref) v_u_13, (copy) p_u_221, (ref) v_u_162
			local v222 = v_u_13[p_u_221]
			if v222 then
				v222.anchor = nil
				for _, v223 in v222.pets do
					v223.slot = nil
				end
				for v224 in v222.pets do
					local v225 = v222.pets[v224]
					if not v225 then
						continue
					end
					v222.pets[v224] = nil
					v225.walker:destroy()
					v225.model:Destroy()
				end
			end
			v_u_162(p_u_221)
		end)
		v_u_162(p_u_221)
	end
end
function v_u_12.init() -- name: init
	-- upvalues: (copy) v_u_1, (copy) v_u_226, (copy) v_u_13, (copy) v_u_122, (copy) v_u_162
	for _, v227 in v_u_1:GetPlayers() do
		task.spawn(v_u_226, v227)
	end
	v_u_1.PlayerAdded:Connect(v_u_226)
	v_u_1.PlayerRemoving:Connect(function(p228)
		-- upvalues: (ref) v_u_13
		local v229 = v_u_13[p228]
		if v229 then
			v_u_13[p228] = nil
			if v229.stackConnection then
				v229.stackConnection:Disconnect()
			end
			for v230 in v229.pets do
				local v231 = v229.pets[v230]
				if not v231 then
					continue
				end
				v229.pets[v230] = nil
				v231.walker:destroy()
				v231.model:Destroy()
			end
		end
	end)
	task.spawn(v_u_122)
	task.spawn(function()
		-- upvalues: (ref) v_u_13, (ref) v_u_162
		while true do
			task.wait(3)
			for v232 in v_u_13 do
				v_u_162(v232)
			end
		end
	end)
end
return v_u_12