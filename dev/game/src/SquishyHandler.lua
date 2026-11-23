local v_u_1 = game:GetService("Players")
local v_u_2 = v_u_1.LocalPlayer
local v_u_3 = v_u_2.PlayerGui
local v_u_4 = game:GetService("AssetService")
game:GetService("CollectionService")
local v_u_5 = game:GetService("RunService")
local v6 = game:GetService("ReplicatedStorage")
local v_u_7 = Instance.new("HapticEffect")
v_u_7.Type = Enum.HapticEffectType.UIHover
v_u_7.Looped = false
v_u_7.Position = Vector3.new(0, 0, 0)
v_u_7.Radius = 1
v_u_7.Parent = workspace
local v_u_8 = v6:WaitForChild("Remotes")
local v_u_9 = v6:WaitForChild("Assets")
local v_u_10 = v6:WaitForChild("SFX")
local v11 = v6:WaitForChild("Modules")
local v_u_12 = require(v11:WaitForChild("SquishyInfo"))
local v_u_13 = require(v11:WaitForChild("StackIncome"))
local v_u_14 = require(v11:WaitForChild("GiveRules"))
local v_u_15 = require(v11:WaitForChild("LocalToppings"))
local v_u_16 = game:GetService("TweenService")
local v_u_17 = require(script.Parent:WaitForChild("PlotHandler"))
require(v11:WaitForChild("PrettyNumber"))
local v_u_18 = require(v11:WaitForChild("Abbreviate"))
local v_u_19 = require(v6:WaitForChild("Packages"):WaitForChild("ClientEffects"))
local v_u_20 = require(script.Parent:WaitForChild("SettingsHandler"))
local v_u_21 = require(script.Parent:WaitForChild("ToppingCullHandler"))
local v_u_22 = require(script:WaitForChild("SquishStatus"))
local v_u_23 = require(script:WaitForChild("SquishDeform"))
local v_u_24 = 4
local v_u_25 = nil
local v_u_26 = nil
local v_u_27 = Random.new()
local v_u_28 = OverlapParams.new()
v_u_28.FilterType = Enum.RaycastFilterType.Include
game:GetService("MarketplaceService");
({})["2xMoney"] = 1947693118
local v_u_29 = {}
local v_u_30 = {
	["SquishyStack"] = {},
	["InPlateBounds"] = false,
	["Climbing"] = false,
	["Configs"] = {
		["PUFF_STRENGTH"] = Vector3.new(1.7, 2, 1),
		["SQUISH_STRENGTH"] = 5,
		["SQUISH_RADIUS"] = 8,
		["SQUISH_INTERPOLATION"] = 0.1,
		["RISE_INTERPOLATION"] = 0.03
	}
}
local v31 = {
	["ButterSquishy"] = {
		["meshContent"] = Content.fromAssetId(73903411555951),
		["waxMeshContent"] = Content.fromAssetId(97506734056168),
		["originalWaxMeshContent"] = Content.fromAssetId(86004428772179)
	}
}
v_u_30.PreloadedMeshes = v31
local function v_u_125(p_u_32) -- name: preloadMesh
	-- upvalues: (copy) v_u_4, (copy) v_u_30
	p_u_32.originalMesh = v_u_4:CreateMeshPartAsync(p_u_32.meshContent, {})
	p_u_32.originalWaxMesh = v_u_4:CreateMeshPartAsync(p_u_32.originalWaxMeshContent, {})
	local v33 = v_u_4:CreateEditableMeshAsync(p_u_32.meshContent, {})
	local function v34()
		-- upvalues: (ref) v_u_4, (copy) p_u_32
		return v_u_4:CreateEditableMeshAsync(p_u_32.waxMeshContent, {})
	end
	local v35, v36 = pcall(v34)
	if not v35 then
		v33:Destroy()
		error(v36)
	end
	p_u_32.squishedMesh = v_u_4:CreateMeshPartAsync(Content.fromObject(v33), {})
	p_u_32.squishedWaxMesh = v_u_4:CreateMeshPartAsync(Content.fromObject(v36), {})
	local v37 = v33:GetSize()
	v36:GetSize()
	p_u_32.meshSize = v33:GetSize()
	p_u_32.waxMeshSize = v36:GetSize()
	v36:MergeVertices(0.0001)
	for _, v38 in v33:GetVertices() do
		local v39 = v33:GetPosition(v38)
		local v40 = v_u_30.Configs.SQUISH_STRENGTH
		local v41 = v_u_30.Configs.SQUISH_RADIUS
		local v42 = v_u_30.Configs.PUFF_STRENGTH
		local v43 = v39.Y
		local v44 = 90 - math.abs(v43) / (v37.Y / 2) * 90
		local v45 = math.rad(v44)
		local v46 = math.sin(v45)
		local v47 = v39.X
		local v48 = v46 * math.sign(v47) * (v42.X * 0.5)
		local v49
		if v39.Y < 0 then
			local v50 = v39.Z
			local v51 = 90 - math.abs(v50) / (v37.Z / 2) * 90
			local v52 = math.rad(v51)
			v49 = math.sin(v52) * -1 * v42.Y
		else
			v49 = 0
		end
		local v53 = v39.Y
		local v54 = 90 - math.abs(v53) / (v37.Y / 2) * 90
		local v55 = math.rad(v54)
		local v56 = math.sin(v55)
		local v57 = v39.Z
		local v58 = v56 * math.sign(v57) * v42.Z
		local v59 = v39 + Vector3.new(v48, v49, v58) * 0.5
		local v60 = v59.Magnitude / v41
		local v61 = v40 * (1 - math.clamp(v60, 0, 1))
		v33:SetPosition(v38, v59 - Vector3.new(0, v61, 0))
	end
	local v62 = v36:GetFaces()
	local v63 = {}
	for _, v64 in v62 do
		local v65 = v36:GetFaceVertices(v64)
		local v66 = Vector3.new(0, 0, 0)
		for _, v67 in v65 do
			v66 = v66 + v36:GetPosition(v67)
		end
		if #v65 > 0 then
			v66 = v66 / #v65
		end
		v63[tostring(v64)] = v66
	end
	local v68 = {}
	for _, v69 in v62 do
		local v70 = v36:GetAdjacentFaces(v69)
		local v71 = Vector3.new(0, 0, 0)
		local v72 = false
		for _, v73 in v70 do
			if v68[tostring(v73)] then
				v68[tostring(v69)] = v68[tostring(v73)]
				v72 = true
				break
			end
			v71 = v71 + v63[tostring(v73)]
		end
		if v72 then
			break
		end
		local v74
		if #v70 > 0 then
			v74 = v71 / #v70
		else
			v74 = v63[tostring(v69)]
		end
		v68[tostring(v69)] = v74
	end
	local v75 = {}
	local v76 = {}
	for v77, v78 in v68 do
		local v79 = tonumber(v77)
		if not v79 then
			continue
		end
		local v80 = v_u_30.Configs.PUFF_STRENGTH
		local _ = v_u_30.Configs.SQUISH_STRENGTH
		local _ = v_u_30.Configs.SQUISH_RADIUS
		local v81 = v78.Y
		local v82 = 90 - math.abs(v81) / (v37.Y / 2) * 90
		local v83 = math.rad(v82)
		local v84 = math.sin(v83)
		local v85 = v78.X
		local v86 = v84 * math.sign(v85) * v80.X
		local v87
		if v78.Y < 0 then
			local v88 = v78.Z
			local v89 = 90 - math.abs(v88) / (v37.Z / 2) * 90
			local v90 = math.rad(v89)
			v87 = math.sin(v90) * -1 * v80.Y
		else
			v87 = 0
		end
		local v91 = v78.Y
		local v92 = 90 - math.abs(v91) / (v37.Y / 2) * 90
		local v93 = math.rad(v92)
		local v94 = math.sin(v93)
		local v95 = v78.Z
		local v96 = v94 * math.sign(v95) * v80.Z
		local v97 = Vector3.new(v86, v87, v96)
		v75[tostring(v79)] = v97
		for _, v98 in v36:GetFaceVertices(v79) do
			local v99 = v36:GetPosition(v98)
			local v100 = v99.Y
			local v101 = 90 - math.abs(v100) / (v37.Y / 2) * 90
			local v102 = math.rad(v101)
			local v103 = math.sin(v102)
			local v104 = v99.X
			local v105 = v103 * math.sign(v104) * (v80.X * 0.5)
			local v106
			if v99.Y < 0 then
				local v107 = v99.Z
				local v108 = 90 - math.abs(v107) / (v37.Z / 2) * 90
				local v109 = math.rad(v108)
				v106 = math.sin(v109) * -1 * v80.Y
			else
				v106 = 0
			end
			local v110 = v99.Y
			local v111 = 90 - math.abs(v110) / (v37.Y / 2) * 90
			local v112 = math.rad(v111)
			local v113 = math.sin(v112)
			local v114 = v99.Z
			local v115 = v113 * math.sign(v114) * (v80.Z * 2)
			v76[tostring(v98)] = Vector3.new(v105, v106, v115)
		end
	end
	local _ = v_u_30.Configs.RISE_INTERPOLATION
	local _ = v_u_30.Configs.SQUISH_INTERPOLATION
	local _ = v_u_30.Configs.SQUISH_RADIUS
	local v116 = {}
	for _, v117 in v62 do
		local _ = v68[tostring(v117)]
		local v118 = Vector3.new(0, 0, 0) + v75[tostring(v117)] * 0.5
		local v119 = v_u_30.Configs.SQUISH_STRENGTH * 0.75
		local v120 = v_u_30.Configs.SQUISH_RADIUS
		for _, v121 in v36:GetFaceVertices(v117) do
			if v116[v121] then
				continue
			end
			v116[v121] = true
			local v122 = v36:GetPosition(v121) + v118 + v76[tostring(v121)] * 0.5 * 0.5
			local v123 = v122.Magnitude / v120
			local v124 = v119 * (1 - math.clamp(v123, 0, 1))
			v36:SetPosition(v121, v122 - Vector3.new(0, v124, 0))
		end
	end
end
local v_u_126 = { 5, 15, 45 }
local function v_u_131() -- name: preloadAll
	-- upvalues: (copy) v_u_30, (copy) v_u_125
	for _, v127 in v_u_30.PreloadedMeshes do
		local v128 = v_u_125
		local v129, v130 = pcall(v128, v127)
		if v129 then
			continue
		end
		print((("failed to preload squishy meshes, squishing is off for now: %*"):format(v130)))
		return false
	end
	return true
end
v_u_30.EditableMeshesAvailable = false
task.spawn(function()
	-- upvalues: (copy) v_u_131, (copy) v_u_30, (copy) v_u_22, (copy) v_u_126
	if v_u_131() then
		v_u_30.EditableMeshesAvailable = true
		v_u_22.hide()
	else
		v_u_30.EditableMeshesAvailable = false
		v_u_22.show()
		local v132 = 0
		while not v_u_30.EditableMeshesAvailable do
			v132 = v132 + 1
			task.wait(v_u_126[v132] or 60)
			if not v_u_131() then
				continue
			end
			v_u_30.EditableMeshesAvailable = true
			v_u_22.hide()
		end
	end
end)
local v_u_133 = RaycastParams.new()
v_u_133.FilterType = Enum.RaycastFilterType.Include
v_u_133.FilterDescendantsInstances = {}
local v_u_134 = os.clock()
local v_u_135 = 0
local v_u_136 = 10
local v_u_137 = 0
local v_u_138 = false
local v_u_139 = setmetatable({}, {
	["__mode"] = "k"
})
local function v_u_146(p140, p141) -- name: isUnderFoot
	local v142 = p140.CFrame:PointToObjectSpace(p141.Position)
	local v143 = v142.X
	local v144
	if math.abs(v143) <= p140.Size.X / 2 then
		local v145 = v142.Z
		if math.abs(v145) <= p140.Size.Z / 2 and v142.Y >= 0 then
			v144 = v142.Y <= p140.Size.Y / 2 + 6
		else
			v144 = false
		end
	else
		v144 = false
	end
	return v144
end
local v_u_147 = setmetatable({}, {
	["__mode"] = "k"
})
local v_u_148 = setmetatable({}, {
	["__mode"] = "k"
})
local v_u_149 = setmetatable({}, {
	["__mode"] = "k"
})
function v_u_30.initSquishyMesh(_, p_u_150, p_u_151, p_u_152) -- name: initSquishyMesh
	-- upvalues: (copy) v_u_29, (copy) v_u_133, (copy) v_u_149, (copy) v_u_30, (copy) v_u_21, (copy) v_u_147, (copy) v_u_148, (ref) v_u_137, (ref) v_u_135, (copy) v_u_4, (ref) v_u_136, (ref) v_u_138, (copy) v_u_23, (copy) v_u_15, (copy) v_u_9, (copy) v_u_18, (copy) v_u_12, (copy) v_u_16
	if not p_u_150:HasTag("Squishy") then
		p_u_150:AddTag("Squishy")
	end
	local v_u_153 = v_u_29[p_u_150]
	if not v_u_153 then
		local v154 = v_u_133.FilterDescendantsInstances
		if not table.find(v154, p_u_150) then
			v154[#v_u_133.FilterDescendantsInstances + 1] = p_u_150
			v_u_133.FilterDescendantsInstances = v154
		end
	end
	task.spawn(function()
		-- upvalues: (copy) v_u_153, (copy) p_u_150, (copy) p_u_151, (copy) p_u_152, (ref) v_u_149, (ref) v_u_30, (ref) v_u_21, (ref) v_u_147, (ref) v_u_148, (ref) v_u_29, (ref) v_u_133, (ref) v_u_137, (ref) v_u_135, (ref) v_u_4, (ref) v_u_136, (ref) v_u_138, (ref) v_u_23, (ref) v_u_15, (ref) v_u_9, (ref) v_u_18, (ref) v_u_12, (ref) v_u_16
		if not (v_u_153 or p_u_150:FindFirstChild("Hitbox")) then
			local v_u_155 = p_u_150
			local v_u_156 = p_u_151
			local v_u_157 = p_u_152
			if not v_u_149[v_u_155] then
				v_u_149[v_u_155] = true
				local v_u_158 = nil
				v_u_158 = v_u_155.ChildAdded:Connect(function(p159)
					-- upvalues: (ref) v_u_158, (ref) v_u_149, (copy) v_u_155, (ref) v_u_30, (copy) v_u_156, (copy) v_u_157
					if p159.Name == "Hitbox" and p159:IsA("BasePart") then
						v_u_158:Disconnect()
						v_u_149[v_u_155] = nil
						v_u_30:initSquishyMesh(v_u_155, v_u_156, v_u_157)
					end
				end)
			end
		end
		local v160 = v_u_21.getPart(p_u_150, "Mesh")
		local v_u_161 = v_u_21.getPart(p_u_150, "Wax")
		if v_u_161 then
			v_u_161 = v_u_161:WaitForChild("Mesh")
		end
		local v162 = v_u_21.getPart(p_u_150, "SolidWax")
		local v163 = v162
		if v163 then
			v163 = v162:WaitForChild("Mesh")
		end
		local v164 = {
			["mesh"] = nil,
			["solidify"] = true,
			["updateStartTime"] = nil,
			["canSquish"] = true,
			["isStacked"] = false,
			["wantsEditableMesh"] = nil,
			["waxData"] = nil,
			["mesh"] = v160,
			["updateStartTime"] = os.clock(),
			["wantsEditableMesh"] = not p_u_151,
			["waxData"] = {
				["mesh"] = v_u_161,
				["solidMesh"] = v163
			}
		}
		local v_u_165 = p_u_150
		if not v_u_147[v_u_165] then
			v_u_147[v_u_165] = true
			v_u_165.Destroying:Connect(function()
				-- upvalues: (ref) v_u_148, (copy) v_u_165, (ref) v_u_29, (ref) v_u_30, (ref) v_u_133
				v_u_148[v_u_165] = true
				local v166 = v_u_29[v_u_165]
				if v166 then
					if v166.editableMesh then
						v166.editableMesh:Destroy()
						v166.editableMesh = nil
					end
					if v166.waxData and v166.waxData.editableMesh then
						v166.waxData.editableMesh:Destroy()
						v166.waxData.editableMesh = nil
					end
					local v167 = v166.isStacked
					if v167 then
						v167 = table.find(v_u_30.SquishyStack, v_u_165)
					end
					if v167 then
						table.remove(v_u_30.SquishyStack, v167)
					end
				end
				v_u_29[v_u_165] = nil
				local v168 = v_u_165
				local v169 = v_u_133.FilterDescendantsInstances
				local v170 = table.find(v169, v168)
				if v170 then
					table.remove(v169, v170)
					v_u_133.FilterDescendantsInstances = v169
				end
			end)
		end
		local v_u_171 = nil
		local v_u_172 = nil
		if not p_u_151 and (v_u_30.EditableMeshesAvailable and (v_u_137 <= os.clock() and (p_u_152 or v_u_135 <= os.clock()))) and (v_u_153 ~= nil or p_u_152) then
			local function v173()
				-- upvalues: (ref) v_u_171, (ref) v_u_4, (ref) v_u_30, (copy) v_u_161, (ref) v_u_172
				v_u_171 = v_u_4:CreateEditableMeshAsync(v_u_30.PreloadedMeshes.ButterSquishy.meshContent, {})
				if v_u_161 then
					v_u_172 = v_u_4:CreateEditableMeshAsync(v_u_30.PreloadedMeshes.ButterSquishy.waxMeshContent, {})
				end
			end
			local v174, v175 = pcall(v173)
			if v174 and (not v_u_171 or v_u_161 and not v_u_172) then
				v174 = false
				v175 = "EditableMesh memory budget"
			end
			if v174 then
				v_u_136 = 10
			elseif v175 == "EditableMesh memory budget" then
				if v_u_137 <= os.clock() then
					v_u_137 = os.clock() + v_u_136
					local v176 = v_u_136 * 2
					v_u_136 = math.min(v176, 120)
				end
				if not v_u_138 then
					v_u_138 = true
					warn((("squish meshes hit this device\'s EditableMesh memory budget (%*): butters without one keep their plain mesh"):format(p_u_150.Name)))
				end
			else
				print((("failed to build %*\'s squish mesh: %*"):format(p_u_150.Name, v175)))
				v_u_135 = os.clock() + 10
			end
			if not v174 then
				if v_u_171 then
					v_u_171:Destroy()
					local v177 = nil
					v_u_171 = v177
				end
				if v_u_172 then
					v_u_172:Destroy()
					local v178 = nil
					v_u_172 = v178
				end
			end
		end
		if v_u_171 then
			v164.editableMesh = v_u_171
			local v179 = workspace:GetAttribute("SquishVersion")
			local v180 = (typeof(v179) ~= "number" and 4 or v179) >= 1
			local v181 = v180 and {} or v_u_171:GetVertices()
			if v180 then
				v164.fast = v_u_23.setupBody(v_u_171, v_u_30.PreloadedMeshes.ButterSquishy.meshSize or v160.Size, v_u_30.Configs.PUFF_STRENGTH)
			end
			v164.vertices = v181
			v164.originalVertices = {}
			v164.puffOffsets = {}
			for _, v182 in v181 do
				local v183 = v_u_171:GetPosition(v182)
				v164.originalVertices[tostring(v182)] = v183
				local v184 = v_u_30.Configs.PUFF_STRENGTH
				local v185 = v183.Y
				local v186 = 90 - math.abs(v185) / (v160.Size.Y / 2) * 90
				local v187 = math.rad(v186)
				local v188 = math.sin(v187)
				local v189 = v183.X
				local v190 = v188 * math.sign(v189) * (v184.X * 0.5)
				local v191
				if v183.Y < 0 then
					local v192 = v183.Z
					local v193 = 90 - math.abs(v192) / (v160.Size.Z / 2) * 90
					local v194 = math.rad(v193)
					v191 = math.sin(v194) * -1 * v184.Y
				else
					v191 = 0
				end
				local v195 = v183.Y
				local v196 = 90 - math.abs(v195) / (v160.Size.Y / 2) * 90
				local v197 = math.rad(v196)
				local v198 = math.sin(v197)
				local v199 = v183.Z
				local v200 = v198 * math.sign(v199) * v184.Z
				v164.puffOffsets[tostring(v182)] = Vector3.new(v190, v191, v200)
			end
			local v201 = v_u_4:CreateMeshPartAsync(Content.fromObject(v_u_171), {
				["CollisionFidelity"] = Enum.CollisionFidelity.Default,
				["RenderFidelity"] = Enum.RenderFidelity.Precise
			})
			v164.mesh.Size = v201.Size
			v164.mesh:ApplyMesh(v201)
			if v_u_161 and v_u_172 then
				v164.waxData.editableMesh = v_u_172
				v_u_172:MergeVertices(0.0001)
				local v202 = v164.fast and {} or v_u_172:GetVertices()
				if v164.fast then
					v_u_23.setupWax(v164.fast, v_u_172, v_u_30.PreloadedMeshes.ButterSquishy.meshSize or v160.Size, v_u_30.Configs.PUFF_STRENGTH)
				end
				v164.waxData.vertices = v202
				v164.waxData.originalVertices = {}
				for _, v203 in v202 do
					v164.waxData.originalVertices[tostring(v203)] = v_u_172:GetPosition(v203)
				end
				local v204 = v164.fast and {} or v_u_172:GetFaces()
				v164.waxData.faces = v204
				v164.waxData.facePositions = {}
				for _, v205 in v204 do
					local v206 = v_u_172:GetFaceVertices(v205)
					local v207 = Vector3.new(0, 0, 0)
					for _, v208 in v206 do
						v207 = v207 + v_u_172:GetPosition(v208)
					end
					if #v206 > 0 then
						v207 = v207 / #v206
					end
					v164.waxData.facePositions[tostring(v205)] = v207
				end
				v164.waxData.fragmentPuffOffsets = {}
				v164.waxData.puffOffsets = {}
				v164.waxData.fragmentPositions = {}
				for _, v209 in v164.waxData.faces do
					local v210 = v_u_172:GetAdjacentFaces(v209)
					local v211 = Vector3.new(0, 0, 0)
					local v212 = false
					for _, v213 in v210 do
						if v164.waxData.fragmentPositions[tostring(v213)] then
							v164.waxData.fragmentPositions[tostring(v209)] = v164.waxData.fragmentPositions[tostring(v213)]
							v212 = true
							break
						end
						v211 = v211 + v164.waxData.facePositions[tostring(v213)]
					end
					if v212 then
						break
					end
					local v214
					if #v210 > 0 then
						v214 = v211 / #v210
					else
						v214 = v164.waxData.facePositions[tostring(v209)]
					end
					v164.waxData.fragmentPositions[tostring(v209)] = v214
				end
				for v215, v216 in v164.waxData.fragmentPositions do
					local v217 = tonumber(v215)
					if not v217 then
						return
					end
					local v218 = v_u_30.Configs.PUFF_STRENGTH
					local v219 = v216.Y
					local v220 = 90 - math.abs(v219) / (v160.Size.Y / 2) * 90
					local v221 = math.rad(v220)
					local v222 = math.sin(v221)
					local v223 = v216.X
					local v224 = v222 * math.sign(v223) * v218.X
					local v225
					if v216.Y < 0 then
						local v226 = v216.Z
						local v227 = 90 - math.abs(v226) / (v160.Size.Z / 2) * 90
						local v228 = math.rad(v227)
						v225 = math.sin(v228) * -1 * v218.Y
					else
						v225 = 0
					end
					local v229 = v216.Y
					local v230 = 90 - math.abs(v229) / (v160.Size.Y / 2) * 90
					local v231 = math.rad(v230)
					local v232 = math.sin(v231)
					local v233 = v216.Z
					local v234 = v232 * math.sign(v233) * v218.Z
					local v235 = Vector3.new(v224, v225, v234)
					v164.waxData.fragmentPuffOffsets[tostring(v217)] = v235
					for _, v236 in v_u_172:GetFaceVertices(v217) do
						local v237 = v164.waxData.originalVertices[tostring(v236)]
						local v238 = v_u_30.Configs.PUFF_STRENGTH
						local v239 = v237.Y
						local v240 = 90 - math.abs(v239) / (v160.Size.Y / 2) * 90
						local v241 = math.rad(v240)
						local v242 = math.sin(v241)
						local v243 = v237.X
						local v244 = v242 * math.sign(v243) * (v238.X * 0.5)
						local v245
						if v237.Y < 0 then
							local v246 = v237.Z
							local v247 = 90 - math.abs(v246) / (v160.Size.Z / 2) * 90
							local v248 = math.rad(v247)
							v245 = math.sin(v248) * -1 * v238.Y
						else
							v245 = 0
						end
						local v249 = v237.Y
						local v250 = 90 - math.abs(v249) / (v160.Size.Y / 2) * 90
						local v251 = math.rad(v250)
						local v252 = math.sin(v251)
						local v253 = v237.Z
						local v254 = v252 * math.sign(v253) * (v238.Z * 2)
						v164.waxData.puffOffsets[tostring(v236)] = Vector3.new(v244, v245, v254)
					end
				end
				v164.waxData.finalMesh = v_u_4:CreateMeshPartAsync(Content.fromObject(v_u_172), {
					["CollisionFidelity"] = Enum.CollisionFidelity.Default,
					["RenderFidelity"] = Enum.RenderFidelity.Precise
				})
				v_u_161.Size = Vector3.new(0, 0, 0)
				v163.Size = v164.waxData.finalMesh.Size
				v164.waxData.mesh:ApplyMesh(v164.waxData.finalMesh)
			end
		end
		if v_u_153 then
			v164.canSquish = v_u_153.canSquish
			v164.isStacked = v_u_153.isStacked
		end
		local v255 = v_u_21.toppingsOf(p_u_150)
		local v256, v257, v258, v259, v260, v261, v262, v263, v264, v265, v266, v267, v268, v269, v270, v271, v272, v273, v274, v275, v276
		if v_u_153 then
			local v277 = v_u_153.toppingData
			if v277 then
				v277 = v_u_153.toppingData.model
			end
			if v277 == v255 then
				if v_u_153 then
					v164.toppingData = v_u_153.toppingData
				end
			elseif v255 then
				v164.toppingData = {
					["model"] = v255,
					["originalCF"] = {},
					["puffOffsets"] = {}
				}
				v256 = v_u_15.offsetsOf(p_u_150.Name, v255, true)
				for v280, v281 in v255:GetChildren() do
					v257 = v281:IsA("Model") and v281:GetPivot() or v281.CFrame
					v258 = v256 and v256[v281] or v164.mesh.CFrame:ToObjectSpace(v257)
					v259 = v258.Position
					v164.toppingData.originalCF[v281] = v258
					v260 = v_u_30.Configs.PUFF_STRENGTH
					v261 = v259.Y
					v262 = 90 - math.abs(v261) / (v164.mesh.Size.Y / 2) * 90
					v263 = math.rad(v262)
					v264 = math.sin(v263)
					v265 = v259.X
					v266 = v264 * math.sign(v265) * (v260.X * (p_u_150.Name == "MozzarellaButter" and 7 or 1))
					if v259.Y < 0 then
						v267 = v259.Z
						v268 = 90 - math.abs(v267) / (v164.mesh.Size.Z / 2) * 90
						v269 = math.rad(v268)
						v270 = math.sin(v269) * -1 * v260.Y
					else
						v270 = 0
					end
					v271 = v259.Y
					v272 = 90 - math.abs(v271) / (v164.mesh.Size.Y / 2) * 90
					v273 = math.rad(v272)
					v274 = math.sin(v273)
					v275 = v259.Z
					v276 = v274 * math.sign(v275) * v260.Z
					v164.toppingData.puffOffsets[v281] = Vector3.new(v266, v270, v276)
				end
			end
		elseif v255 then
			v164.toppingData = {
				["model"] = v255,
				["originalCF"] = {},
				["puffOffsets"] = {}
			}
			v256 = v_u_15.offsetsOf(p_u_150.Name, v255, true)
			for v280, v281 in v255:GetChildren() do
				v257 = v281:IsA("Model") and v281:GetPivot() or v281.CFrame
				v258 = v256 and v256[v281] or v164.mesh.CFrame:ToObjectSpace(v257)
				v259 = v258.Position
				v164.toppingData.originalCF[v281] = v258
				v260 = v_u_30.Configs.PUFF_STRENGTH
				v261 = v259.Y
				v262 = 90 - math.abs(v261) / (v164.mesh.Size.Y / 2) * 90
				v263 = math.rad(v262)
				v264 = math.sin(v263)
				v265 = v259.X
				v266 = v264 * math.sign(v265) * (v260.X * (p_u_150.Name == "MozzarellaButter" and 7 or 1))
				if v259.Y < 0 then
					v267 = v259.Z
					v268 = 90 - math.abs(v267) / (v164.mesh.Size.Z / 2) * 90
					v269 = math.rad(v268)
					v270 = math.sin(v269) * -1 * v260.Y
				else
					v270 = 0
				end
				v271 = v259.Y
				v272 = 90 - math.abs(v271) / (v164.mesh.Size.Y / 2) * 90
				v273 = math.rad(v272)
				v274 = math.sin(v273)
				v275 = v259.Z
				v276 = v274 * math.sign(v275) * v260.Z
				v164.toppingData.puffOffsets[v281] = Vector3.new(v266, v270, v276)
			end
		end
		if v_u_153 then
			v164.hitbox = v_u_153.hitbox
			v164.incomeGui = v_u_153.incomeGui
			v164.incomeTweenIn = v_u_153.incomeTweenIn
			v164.incomeTweenOut = v_u_153.incomeTweenOut
		else
			local v282 = p_u_150:FindFirstChild("Hitbox")
			if not v282 then
				if v_u_171 then
					v_u_171:Destroy()
				end
				if v_u_172 then
					v_u_172:Destroy()
				end
				local v_u_283 = p_u_150
				local v_u_284 = p_u_151
				local v_u_285 = p_u_152
				if not v_u_149[v_u_283] then
					v_u_149[v_u_283] = true
					local v_u_286 = nil
					v_u_286 = v_u_283.ChildAdded:Connect(function(p287)
						-- upvalues: (ref) v_u_286, (ref) v_u_149, (copy) v_u_283, (ref) v_u_30, (copy) v_u_284, (copy) v_u_285
						if p287.Name == "Hitbox" and p287:IsA("BasePart") then
							v_u_286:Disconnect()
							v_u_149[v_u_283] = nil
							v_u_30:initSquishyMesh(v_u_283, v_u_284, v_u_285)
						end
					end)
				end
				return
			end
			v164.hitbox = v282
			local v288 = v_u_9:WaitForChild("IncomeGui"):Clone()
			v288.TextLabel.Text = ("+$%*"):format((v_u_18(v_u_12[p_u_150.Name].income)))
			v288.Parent = v282
			v164.incomeGui = v288
			v164.incomeTweenIn = v_u_16:Create(v288.TextLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, false), {
				["TextTransparency"] = 0
			})
			v164.incomeTweenOut = v_u_16:Create(v288.TextLabel, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0, false), {
				["TextTransparency"] = 1
			})
		end
		if v_u_148[p_u_150] then
			if v_u_171 then
				v_u_171:Destroy()
			end
			if v_u_172 then
				v_u_172:Destroy()
			end
		else
			local v289 = v_u_29[p_u_150]
			if v289 and (v289 ~= v164 and (v289.editableMesh and v289.editableMesh ~= v_u_171)) then
				if v289.editableMesh then
					v289.editableMesh:Destroy()
					v289.editableMesh = nil
				end
				if v289.waxData and v289.waxData.editableMesh then
					v289.waxData.editableMesh:Destroy()
					v289.waxData.editableMesh = nil
				end
			end
			v_u_29[p_u_150] = v164
		end
	end)
end
local v_u_290 = os.clock()
local function v_u_298(p291, p292, p293) -- name: waveLift
	local v294 = p291 / p292
	local v295 = v294 * 3.141592653589793 * 2 * 1.25 - p293 * 7
	local v296 = math.sin(v295) * 0.45
	local v297 = v294 * 3.141592653589793 * 0.5
	return v296 * (math.cos(v297) * 0.45 + 0.55)
end
local v_u_299 = {
	["Keycap"] = 0.1,
	["Pop"] = 0.15
}
local function v_u_304(p300, p301) -- name: setBubblePopped
	if p300:GetAttribute("Popped") == true ~= p301 then
		local v302 = p300.Parent
		local v303 = p300:GetAttribute("BaseColor")
		p300:SetAttribute("Popped", p301)
		p300.CFrame = p300.CFrame + v302:GetPivot().UpVector * (p301 and -0.55 or 0.55)
		if typeof(v303) == "Color3" then
			if p301 then
				v303 = v303:Lerp(Color3.new(0, 0, 0), 0.3)
			end
			p300.Color = v303
		end
	end
end
local function v_u_318(p_u_305) -- name: popBubblesNearPlayer
	-- upvalues: (copy) v_u_2, (copy) v_u_304, (copy) v_u_10
	local v_u_306 = p_u_305:FindFirstChild("Toppings")
	local v307 = v_u_2.Character
	if v307 then
		v307 = v307:FindFirstChild("HumanoidRootPart")
	end
	if not v_u_306 or (not v307 or v_u_306:GetAttribute("Resetting")) then
		return 0
	end
	local v_u_308 = {}
	local v309 = 0
	local v310 = true
	for _, v311 in v_u_306:GetDescendants() do
		if v311.Name ~= "Bubble" or not v311:IsA("BasePart") then
			continue
		end
		table.insert(v_u_308, v311)
		if v311:GetAttribute("Popped") then
			continue
		end
		local v312 = v311.Position - v307.Position
		if Vector2.new(v312.X, v312.Z).Magnitude < 3.5 then
			v_u_304(v311, true)
			v309 = v309 + 1
		else
			v310 = false
		end
	end
	if v310 and #v_u_308 > 0 then
		v_u_306:SetAttribute("Resetting", true)
		table.sort(v_u_308, function(p313, p314)
			-- upvalues: (copy) p_u_305
			return p_u_305.Mesh.CFrame:PointToObjectSpace(p313.Position).X < p_u_305.Mesh.CFrame:PointToObjectSpace(p314.Position).X
		end)
		task.spawn(function()
			-- upvalues: (copy) v_u_308, (ref) v_u_304, (ref) v_u_10, (copy) p_u_305, (copy) v_u_306
			task.wait(0.25)
			for v315, v316 in v_u_308 do
				if not v316.Parent then
					break
				end
				v_u_304(v316, false)
				if v315 % 4 == 0 then
					local v317 = v_u_10.SquishyPopSound:Clone()
					v317.PlaybackSpeed = 1.2 + v315 / #v_u_308 * 0.8
					v317.Volume = v317.Volume * 0.6
					v317.Parent = p_u_305.Mesh
					v317.PlayOnRemove = true
					v317:Destroy()
				end
				task.wait(0.03)
			end
			v_u_306:SetAttribute("Resetting", nil)
		end)
	end
	return v309
end
local function v_u_323(p319) -- name: playLimitedClick
	-- upvalues: (copy) v_u_12, (copy) v_u_10, (copy) v_u_318, (copy) v_u_27
	local v320 = v_u_12[p319.Name]
	if v320 then
		v320 = v320.squishStyle
	end
	local v321 = p319:FindFirstChild("Mesh")
	if v320 and v321 then
		local v322
		if v320 == "Pop" then
			v322 = v_u_10.SquishyPopSound:Clone()
		else
			v322 = v_u_10.SatisfyingClick:Clone()
		end
		if v320 == "Pop" then
			if v_u_318(p319) > 0 then
				v322.PlaybackSpeed = v_u_27:NextNumber() * 0.3 + 1.1
			else
				v322.PlaybackSpeed = v_u_27:NextNumber() * 0.2 + 0.8
				v322.Volume = v322.Volume * 0.4
			end
		else
			v322.PlaybackSpeed = v_u_27:NextNumber() * 0.2 + 0.8
		end
		v322.Parent = v321
		v322.PlayOnRemove = true
		v322:Destroy()
	end
end
function v_u_30.hasSquishyData(_, p324) -- name: hasSquishyData
	-- upvalues: (copy) v_u_29
	return v_u_29[p324] ~= nil
end
function v_u_30.releaseSquishyMesh(_, p325) -- name: releaseSquishyMesh
	-- upvalues: (copy) v_u_29, (copy) v_u_30, (copy) v_u_133
	local v326 = v_u_29[p325]
	if v326 and not v326.isStacked then
		v_u_29[p325] = nil
		if v326.editableMesh then
			v326.editableMesh:Destroy()
			v326.editableMesh = nil
			v326.mesh:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalMesh)
			v326.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.meshSize
		end
		if v326.waxData and v326.waxData.editableMesh then
			v326.waxData.editableMesh:Destroy()
			v326.waxData.editableMesh = nil
			v326.waxData.mesh:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalWaxMesh)
			v326.waxData.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.waxMeshSize
			v326.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
		end
		if v326.toppingData then
			for _, v327 in v326.toppingData.model:GetChildren() do
				local v328 = v326.toppingData.originalCF[v327]
				if not v328 then
					continue
				end
				local v329 = v326.mesh.CFrame * (v328.Rotation + v328.Position)
				if v327:IsA("Model") then
					v327:PivotTo(v329)
				else
					v327.CFrame = v329
				end
			end
		end
		if v326.incomeGui then
			v326.incomeGui:Destroy()
		end
		local v330 = v_u_133.FilterDescendantsInstances
		local v331 = table.find(v330, p325)
		if v331 then
			table.remove(v330, v331)
			v_u_133.FilterDescendantsInstances = v330
		end
	end
end
local function v_u_338(p332, p333) -- name: releaseLiveMesh
	-- upvalues: (copy) v_u_30, (copy) v_u_12
	if p333.editableMesh then
		p333.editableMesh:Destroy()
		p333.editableMesh = nil
		p333.mesh:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalMesh)
		p333.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.meshSize
	end
	if p333.waxData and p333.waxData.editableMesh then
		p333.waxData.editableMesh:Destroy()
		p333.waxData.editableMesh = nil
		p333.waxData.mesh:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalWaxMesh)
		p333.waxData.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.waxMeshSize
		p333.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
	end
	if p333.toppingData then
		for _, v334 in p333.toppingData.model:GetChildren() do
			local v335 = p333.toppingData.originalCF[v334]
			if not v335 then
				continue
			end
			local v336 = p333.mesh.CFrame * (v335.Rotation + v335.Position)
			if v334:IsA("Model") then
				v334:PivotTo(v336)
			else
				v334.CFrame = v336
			end
			local v337 = v_u_12[p332.Name]
			if v337 then
				v337 = v337.squishStyle
			end
			if v337 ~= "Keycap" then
				continue
			end
			v334.SurfaceGui.Frame.TextLabel.TextColor3 = Color3.fromRGB(90, 90, 90)
		end
	end
end
local v_u_339 = {}
local v_u_340 = nil
local v_u_341 = 0
local v_u_342 = 0
local v_u_343 = nil
local function v_u_348(p344) -- name: towerPlateUnder
	local v345 = workspace:FindFirstChild("Plots")
	if not v345 then
		return nil
	end
	for _, v346 in v345:GetChildren() do
		local v347 = v346:FindFirstChild("Plate")
		if not v347 or (Vector2.new(p344.Position.X, p344.Position.Z) - Vector2.new(v347.Position.X, v347.Position.Z)).Magnitude >= v347.Size.X * 0.6 then
			continue
		end
		return v347
	end
	return nil
end
local function v_u_360(p349) -- name: closestLiveStacked
	-- upvalues: (copy) v_u_29
	local v350 = {}
	for v351, v352 in v_u_29 do
		if not (v352.isStacked and v352.hitbox) then
			continue
		end
		local v353 = v352.hitbox.Position.Y - p349.Y
		if math.abs(v353) >= 10 then
			continue
		end
		local v354 = {
			["model"] = v351,
			["distance"] = (v352.hitbox.Position - p349).Magnitude
		}
		table.insert(v350, v354)
	end
	table.sort(v350, function(p355, p356)
		return p355.distance < p356.distance
	end)
	local v357 = #v350
	local v358 = {}
	for v359 = 1, math.min(3, v357) do
		v358[v350[v359].model] = true
	end
	return v358
end
local function v_u_369(p_u_361, p362, p363) -- name: rebuildCollision
	-- upvalues: (ref) v_u_24, (copy) v_u_4
	if p362 and not p_u_361.rebuilding then
		local v364 = p363 and 0.1 or (v_u_24 >= 3 and 0.05 or 0)
		local v_u_365 = p_u_361.editableMesh
		if v_u_365 and os.clock() - (p_u_361.lastMeshBuild or 0) >= v364 then
			p_u_361.lastMeshBuild = os.clock()
			p_u_361.rebuilding = true
			task.spawn(function()
				-- upvalues: (ref) v_u_4, (copy) v_u_365, (copy) p_u_361
				local function v366()
					-- upvalues: (ref) v_u_4, (ref) v_u_365
					return v_u_4:CreateMeshPartAsync(Content.fromObject(v_u_365), {
						["CollisionFidelity"] = Enum.CollisionFidelity.Default,
						["RenderFidelity"] = Enum.RenderFidelity.Precise
					})
				end
				local v367, v368 = pcall(v366)
				p_u_361.rebuilding = nil
				if v367 then
					if p_u_361.editableMesh == v_u_365 then
						p_u_361.mesh.Size = v368.Size
						p_u_361.mesh:ApplyMesh(v368)
					end
				else
					warn((("squish collision rebuild failed: %*"):format(v368)))
					return
				end
			end)
		end
	else
		return
	end
end
local function v_u_565(_) -- name: onRenderStepped
	-- upvalues: (copy) v_u_20, (ref) v_u_290, (ref) v_u_24, (copy) v_u_30, (copy) v_u_2, (copy) v_u_17, (ref) v_u_340, (ref) v_u_341, (ref) v_u_342, (copy) v_u_348, (ref) v_u_343, (ref) v_u_339, (copy) v_u_29, (copy) v_u_360, (copy) v_u_133, (ref) v_u_135, (ref) v_u_137, (copy) v_u_12, (copy) v_u_338, (copy) v_u_139, (copy) v_u_146, (copy) v_u_28, (copy) v_u_23, (copy) v_u_298, (copy) v_u_369, (copy) v_u_4, (ref) v_u_134, (copy) v_u_299, (copy) v_u_7, (ref) v_u_25, (ref) v_u_26, (copy) v_u_21, (copy) v_u_27, (copy) v_u_323
	local v370 = v_u_20.get("PerformanceMode")
	if os.clock() - v_u_290 < 0.015 then
		return
	end
	v_u_290 = os.clock()
	local v371 = workspace:GetAttribute("SquishVersion")
	v_u_24 = typeof(v371) ~= "number" and 4 or v371
	local v372 = v_u_30.Configs.SQUISH_INTERPOLATION
	local v373 = v_u_30.Configs.RISE_INTERPOLATION
	local v374 = v_u_2.Character
	if not v374 then
		return
	end
	local v375 = v374:FindFirstChild("HumanoidRootPart")
	if not v375 then
		return
	end
	local v376 = v374:FindFirstChildWhichIsA("Humanoid")
	if not v376 then
		return
	end
	v_u_30.InPlateBounds = false
	local v377 = v_u_17.PlotModel
	if v377 then
		v377 = v_u_17.PlotModel:FindFirstChild("Plate")
	end
	if v377 and (Vector2.new(v375.Position.X, v375.Position.Z) - Vector2.new(v377.Position.X, v377.Position.Z)).Magnitude < v377.Size.X * 0.6 then
		v_u_30.InPlateBounds = true
	end
	local v378 = os.clock()
	local v379 = v375.Position.Y
	if v_u_340 and v_u_341 < v378 then
		local v380 = v_u_342 * 0.8
		local v381 = v379 - v_u_340
		v_u_342 = v380 + math.abs(v381) / (v378 - v_u_341) * 0.19999999999999996
	end
	v_u_340 = v379
	v_u_341 = v378
	local v382 = v_u_348(v375)
	if v382 and (v382.Position.Y + 8 < v379 and v_u_342 > 2) then
		v_u_343 = v_u_343 or v378
	else
		v_u_343 = nil
	end
	local v383
	if v_u_343 == nil then
		v383 = false
	else
		v383 = v378 - v_u_343 >= 1.2
	end
	v_u_30.Climbing = v383
	local v384 = nil
	if v383 then
		v_u_339 = {}
	elseif v370 then
		v_u_339 = {}
		local v385 = {}
		for v386, v387 in v_u_29 do
			if not v387.isStacked then
				continue
			end
			local v388 = {
				["model"] = v386,
				["distance"] = (v387.hitbox.Position - v375.Position).Magnitude
			}
			table.insert(v385, v388)
		end
		table.sort(v385, function(p389, p390)
			return p389.distance < p390.distance
		end)
		local v391 = #v385
		for v392 = 1, math.min(2, v391) do
			v_u_339[v385[v392].model] = true
		end
	end
	if v370 then
		v384 = v_u_339
	elseif v_u_24 >= 3 and not v383 then
		v384 = v_u_360(v375.Position)
	end
	local v393 = (1 / 0)
	local v394 = false
	local v395 = nil
	for v396, v397 in v_u_29 do
		if v397.editableMesh then
			continue
		end
		local v398
		if v397.meshRequestedAt == nil then
			v398 = false
		else
			v398 = os.clock() - v397.meshRequestedAt < 10
		end
		if v398 then
			v394 = true
		else
			local v399 = v397.isStacked and not v383
			if v399 then
				local v400 = v397.hitbox.Position.Y - v375.Position.Y
				if math.abs(v400) < 10 and v_u_30.InPlateBounds == true then
					v399 = not v384 or v384[v396] == true
				else
					v399 = false
				end
			end
			if not v399 then
				local v401 = not v397.isStacked and (v397.wantsEditableMesh == true and not v383)
				if v401 then
					v401 = (v397.hitbox.Position - v375.Position).Magnitude < 30
				end
				if not v401 then
					continue
				end
			end
			local v402 = (v397.hitbox.Position - v375.Position).Magnitude
			if v402 >= v393 then
				continue
			end
			v395 = v396
			v393 = v402
		end
	end
	if v394 then
		v395 = nil
	end
	for v403, v404 in v_u_29 do
		if v403.Parent then
			local _ = v404.mesh
			local v405 = (v404.hitbox.Position - v375.Position).Magnitude
			local v406 = v404.isStacked and not v383
			if v406 then
				local v407 = v404.hitbox.Position.Y - v375.Position.Y
				if math.abs(v407) < 10 and v_u_30.InPlateBounds == true then
					v406 = not v384 or v384[v403] == true
				else
					v406 = false
				end
			end
			if v404.isStacked and (os.clock() - v404.updateStartTime > 1 or v406 and not v404.editableMesh) then
				v404.updateStartTime = os.clock()
				if v406 then
					if v403 == v395 and not v404.editableMesh then
						local v408
						if v404.meshRequestedAt == nil then
							v408 = false
						else
							v408 = os.clock() - v404.meshRequestedAt < 10
						end
						if not v408 and (v_u_30.EditableMeshesAvailable and (v_u_135 <= os.clock() and v_u_137 <= os.clock())) then
							v404.meshRequestedAt = os.clock()
							v_u_30:initSquishyMesh(v403)
							if v403:FindFirstChild("Toppings") and v404.toppingData then
								for _, v409 in v404.toppingData.model:GetChildren() do
									local v410 = v404.toppingData.originalCF[v409]
									if not v410 then
										continue
									end
									local v411 = v404.mesh.CFrame * (v410.Rotation + v410.Position)
									if v409:IsA("Model") then
										v409:PivotTo(v411)
									else
										v409.CFrame = v411
									end
									local v412 = v_u_12[v403.Name]
									if v412 then
										v412 = v412.squishStyle
									end
									if v412 ~= "Keycap" then
										continue
									end
									v409.SurfaceGui.Frame.TextLabel.TextColor3 = Color3.fromRGB(90, 90, 90)
								end
							end
						end
					end
				elseif v404.editableMesh then
					v404.editableMesh:Destroy()
					v404.editableMesh = nil
					v404.mesh:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalMesh)
					v404.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.meshSize
					if v404.waxData and v404.waxData.editableMesh then
						v404.waxData.editableMesh:Destroy()
						v404.waxData.editableMesh = nil
						v404.waxData.mesh:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalWaxMesh)
						v404.waxData.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.waxMeshSize
						v404.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
					end
					if v403:FindFirstChild("Toppings") and v404.toppingData then
						for _, v413 in v404.toppingData.model:GetChildren() do
							local v414 = v404.toppingData.originalCF[v413]
							if not v414 then
								continue
							end
							local v415 = v404.mesh.CFrame * (v414.Rotation + v414.Position)
							if v413:IsA("Model") then
								v413:PivotTo(v415)
							else
								v413.CFrame = v415
							end
							local v416 = v_u_12[v403.Name]
							if v416 then
								v416 = v416.squishStyle
							end
							if v416 ~= "Keycap" then
								continue
							end
							v413.SurfaceGui.Frame.TextLabel.TextColor3 = Color3.fromRGB(90, 90, 90)
						end
					end
				end
			end
			local v417, v418, v419, v420, v421, v422, v423, v424, v425, v426, v427, v428, v429, v430, v431, v432, v433, v434, v435, v436, v437, v438, v439, v440, v441, v442, v443, v444, v445, v446, v447, v448, v449, v450, v451, v452, v453, v454, v455, v456, v457, v458, v459, v460, v461, v462, v463, v464, v465, v466, v467, v468, v469, v470, v471, v472, v473, v474, v475, v476, v477, v478, v479, v480, v481, v482, v483, v484, v485, v486, v487, v488, v489, v490, v491, v492, v493, v494, v495, v496, v497, v498, v499, v500, v501, v502, v503, v504, v505, v506, v507, v508, v509, v510, v511, v512, v513, v514, v515, v516, v517, v518, v519, v520, v521, v522, v523, v524
			if v404.isStacked then
				if v404.editableMesh and (v404.vertices and v404.waxData.finalMesh) then
					v417 = (Vector2.new(v404.hitbox.Position.X, v404.hitbox.Position.Z) - Vector2.new(v375.Position.X, v375.Position.Z)).Magnitude
					v_u_28.FilterDescendantsInstances = { v374 }
					v418 = v404.hitbox
					if v403:FindFirstChild("StepCollider") then
						v419 = v418.CFrame * CFrame.new(0, 1.5, 0)
						v420 = v418.Size + Vector3.new(0, 3, 0)
					else
						v419 = v418.CFrame
						v420 = v418.Size
					end
					v421 = workspace:GetPartBoundsInBox(v419, v420, v_u_28)
					v422 = v404.hitbox.CFrame:ToObjectSpace(v375.CFrame).Position
					v423 = v421[1] and (v422.Y >= 0 and (v404.canSquish and not v383)) and true or false
					v424 = v404.fast
					if v424 ~= nil == (v_u_24 >= 1) then
						if v424 then
							v425 = v_u_23.isRest(v424)
						else
							v426 = v404.editableMesh:GetPosition(v404.vertices[1])
							v427 = v404.originalVertices
							v428 = v404.vertices[1]
							v425 = (v426 - v427[tostring(v428)]).Magnitude < 0.001
						end
						if v425 then
							if v404.solidify and v404.waxData.solidMesh then
								v404.waxData.solidMesh.Size = v404.waxData.finalMesh.Size
								v404.waxData.mesh.Size = Vector3.new(0, 0, 0)
							else
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
							end
						end
						v429 = v422.X
						v430 = v404.hitbox.Size.Y / 2
						v431 = v422.Z
						v432 = Vector3.new(v429, v430, v431)
						if v404.incomeSquish and not (v423 or v370) then
							v433 = v404.hitbox.Size.Y / 2
							v432 = Vector3.new(0, v433, 0)
							v434 = true
						else
							v434 = v423
						end
						if v425 and not v434 then
							continue
						end
						if v424 and (v_u_24 >= 2 and (v424.settled and (v424.lastIn == v434 and (v424.lastPoint and (v432 - v424.lastPoint).Magnitude < 0.02)))) then
							v435 = v_u_12[v403.Name]
							if v435 == nil then
								v436 = false
							else
								v436 = v435.squishShape == "Wave"
							end
							if not v436 then
								v437 = v_u_12[v403.Name]
								if v437 then
									v437 = v437.squishStyle
								end
								if not v437 and (not v423 or v376.MoveDirection.Magnitude <= 0) then
									continue
								end
							end
						end
						v438 = v_u_12[v403.Name]
						if v438 == nil then
							v439 = false
						else
							v439 = v438.squishShape == "Wave"
						end
						v440 = os.clock()
						v441 = v404.mesh.Size.X / 2
						if v424 and (v_u_24 >= 4 and not v423) then
							v424.skipFrame = not v424.skipFrame
							if v424.skipFrame then
								continue
							end
							v442 = 1 - (1 - v372) ^ 2
							v443 = 1 - (1 - v373) ^ 2
						else
							v443 = v373
							v442 = v372
						end
						if v424 then
							v444 = v_u_23.step
							v445 = v404.editableMesh
							v446 = v404.waxData.editableMesh
							v447 = v404.solidify
							v448 = v_u_30.Configs.SQUISH_STRENGTH
							v449 = v_u_30.Configs.SQUISH_RADIUS
							if v439 then
								v450 = v_u_298
							else
								v450 = nil
							end
							v451, v452 = v444(v424, v445, v446, v434, v432, v447, v442, v443, v448, v449, v450, v441, v440)
							if v_u_24 >= 2 then
								v453 = v452 < (v_u_24 >= 4 and 0.0001 or 1e-8)
							else
								v453 = false
							end
							v424.settled = v453
							v424.lastIn = v434
							v424.lastPoint = v432
						else
							v451 = true
						end
						for v550, v551 in v404.vertices do
							v454 = v404.originalVertices[tostring(v551)]
							v455 = v404.editableMesh:GetPosition(v551)
							if v434 then
								v456 = v_u_30.Configs.SQUISH_STRENGTH
								v457 = v_u_30.Configs.SQUISH_RADIUS
								v458 = v404.puffOffsets[tostring(v551)]
								v459 = (Vector2.new(v454.X, v454.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v457
								v460 = v454 + v458 * ((1 - math.clamp(v459, 0, 1)) * 0.5 + 0.5)
								if v439 then
									v461 = v460.X / v441
									v462 = v461 * 3.141592653589793 * 2 * 1.25 - v440 * 7
									v463 = math.sin(v462) * 0.45
									v464 = v461 * 3.141592653589793 * 0.5
									v465 = v463 * (math.cos(v464) * 0.45 + 0.55)
									v460 = v460 + Vector3.new(0, v465, 0)
								end
								v466 = (v460 - v432).Magnitude / v457
								v467 = v456 * (1 - math.clamp(v466, 0, 1))
								v468 = v455:Lerp(v460 - Vector3.new(0, v467, 0), v442)
							else
								v468 = v455:Lerp(v454, v443)
							end
							v404.editableMesh:SetPosition(v551, v468)
						end
						if v404.waxData and v404.waxData.editableMesh then
							v469 = v443
							v470 = v442
							v471 = {}
							v472 = not v424 and true or v451
							for v552, v553 in v404.waxData.faces do
								v473 = v404.waxData.fragmentPositions[tostring(v553)]
								v474 = Vector3.new(0, 0, 0)
								v475 = v_u_30.Configs.SQUISH_STRENGTH
								v476 = v_u_30.Configs.SQUISH_RADIUS
								if v434 then
									v477 = (Vector2.new(v473.X, v473.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v476
									v478 = 1 - math.clamp(v477, 0, 1)
									v474 = v474 + v404.waxData.fragmentPuffOffsets[tostring(v553)] * v478
									v472 = false
								end
								for v554, v555 in v404.waxData.editableMesh:GetFaceVertices(v553) do
									if v471[v555] then
										continue
									end
									v471[v555] = true
									v479 = v404.waxData.originalVertices[tostring(v555)] + v474
									if v434 then
										v480 = (Vector2.new(v479.X, v479.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v476
										v481 = 1 - math.clamp(v480, 0, 1)
										v482 = v479 + v404.waxData.puffOffsets[tostring(v555)] * (v481 * 0.5 + 0.5)
										if v439 then
											v483 = v482.X / v441
											v484 = v483 * 3.141592653589793 * 2 * 1.25 - v440 * 7
											v485 = math.sin(v484) * 0.45
											v486 = v483 * 3.141592653589793 * 0.5
											v487 = v485 * (math.cos(v486) * 0.45 + 0.55)
											v482 = v482 + Vector3.new(0, v487, 0)
										end
										v488 = (v482 - v432).Magnitude / v476
										v489 = v475 * (1 - math.clamp(v488, 0, 1))
										v490 = v482 - Vector3.new(0, v489, 0)
										v491 = v404.waxData.editableMesh:GetPosition(v555):Lerp(v490, v442)
										v404.waxData.editableMesh:SetPosition(v555, v491)
									else
										if v404.solidify then
											continue
										end
										if (v404.waxData.originalVertices[tostring(v555)] - v404.waxData.editableMesh:GetPosition(v555)).Magnitude > 0.1 then
											v472 = false
										end
										v492 = v404.waxData.editableMesh:GetPosition(v555):Lerp(v479, v443)
										v404.waxData.editableMesh:SetPosition(v555, v492)
									end
								end
							end
							if v472 then
								v404.solidify = true
							elseif v404.solidify then
								v404.solidify = false
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
								v404.waxData.mesh:ApplyMesh(v404.waxData.finalMesh)
								if v404.waxData.solidMesh then
									v404.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
								end
							end
							if v404.solidify and v404.waxData.solidMesh then
								v404.waxData.solidMesh.Size = v404.waxData.solidMesh.Size:Lerp(v404.waxData.finalMesh.Size, v443 * 10)
								v404.waxData.mesh.Size = v404.waxData.mesh.Size:Lerp(Vector3.new(0, 0, 0), v443 * 0.01)
							else
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
							end
							if v434 then
								v404.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
							end
						else
							v469 = v443
							v470 = v442
						end
						if v404.toppingData then
							for v556, v557 in v404.toppingData.model:GetChildren() do
								v493 = v404.toppingData.originalCF[v557]
								if not v493 then
									continue
								end
								v494 = v493.Position
								if v434 then
									v495 = v_u_30.Configs.SQUISH_STRENGTH
									v496 = v_u_12[v403.Name]
									if v496 then
										v496 = v496.squishStyle
									end
									if v496 then
										v495 = v495 * 1.25
									end
									v497 = v_u_30.Configs.SQUISH_RADIUS
									v498 = v404.toppingData.puffOffsets[v557]
									v499 = (Vector2.new(v494.X, v494.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v497
									v500 = 1 - math.clamp(v499, 0, 1)
									v501 = v494 + (v498 * 0.5 + v498 * 0.5 * v500)
									if v439 then
										v502 = v501.X / v441
										v503 = v502 * 3.141592653589793 * 2 * 1.25 - v440 * 7
										v504 = math.sin(v503) * 0.45
										v505 = v502 * 3.141592653589793 * 0.5
										v506 = v504 * (math.cos(v505) * 0.45 + 0.55)
										v501 = v501 + Vector3.new(0, v506, 0)
									end
									v507 = (v501 - v432).Magnitude / v497
									v508 = v495 * (1 - math.clamp(v507, 0, 1))
									v509 = v501 - Vector3.new(0, v508, 0)
									v510 = v404.mesh.CFrame * (v493.Rotation + v509)
									v511 = (v557:IsA("Model") and v557:GetPivot() or v557.CFrame):Lerp(v510, v470)
								else
									v512 = v404.mesh.CFrame * (v493.Rotation + v494)
									v511 = (v557:IsA("Model") and v557:GetPivot() or v557.CFrame):Lerp(v512, v469)
								end
								v513 = v_u_12[v403.Name]
								if v513 then
									v513 = v513.squishStyle
								end
								if v513 == "Keycap" then
									v514 = v403.Mesh.ButterLabel.Color:Lerp(Color3.fromRGB(90, 90, 90), 0.0025)
									v515 = v403.Mesh.ButterLabel.Color:Lerp(Color3.fromRGB(90, 90, 90), 0.00025)
									v403.Mesh.ButterLabel.Color = v514
									v403.Wax.Mesh.Color = v515
									v403.SolidWax.Mesh.Color = v515
									for v558, v559 in v403.Toppings:GetChildren() do
										v559.SurfaceGui.Frame.TextLabel.TextColor3 = v559.SurfaceGui.Frame.TextLabel.TextColor3:Lerp(Color3.fromRGB(90, 90, 90), 0.0025)
									end
								end
								if v557:IsA("Model") then
									v557:PivotTo(v511)
								else
									v557.CFrame = v511
								end
							end
						end
						if not v434 then
							break
						end
						if v_u_24 >= 2 then
							v_u_369(v404, v423, v370)
						elseif not v370 or os.clock() - (v404.lastMeshBuild or 0) >= 0.1 then
							v404.lastMeshBuild = os.clock()
							v516 = v_u_4:CreateMeshPartAsync(Content.fromObject(v404.editableMesh), {
								["CollisionFidelity"] = Enum.CollisionFidelity.Default,
								["RenderFidelity"] = Enum.RenderFidelity.Precise
							})
							v404.mesh.Size = v516.Size
							v404.mesh:ApplyMesh(v516)
						end
						v517 = os.clock() - v_u_134
						v518 = v_u_299
						v519 = v_u_12[v403.Name]
						if v519 then
							v519 = v519.squishStyle
						end
						if (v518[v519 or ""] or 0.2) >= v517 or (v376.MoveDirection.Magnitude <= 0 or not v423) then
							break
						end
						v_u_134 = os.clock()
						if v_u_20.get("Vibrations") then
							v_u_7:Play()
						end
						if v_u_25 and v_u_26 then
							v520 = v_u_21.getPart(v403, "Wax", 1)
							if v520 then
								v520 = v520:WaitForChild("Mesh", 1)
							end
							if v403:GetAttribute("HasWax") and (not v520 or v520.Transparency <= 0.7) then
								v521 = v_u_25[math.random(#v_u_25)]
							else
								v521 = v_u_26[math.random(#v_u_26)]
							end
							v521.PlaybackSpeed = v_u_27:NextNumber() * 0.8 + 1.2
							v521:Play()
							v_u_323(v403)
						end
						v522 = v_u_12[v403.Name]
						if v522 then
							v522 = v522.squishStyle
						end
						if v522 ~= "Keycap" then
							break
						end
						v523 = Color3.fromHSV(os.clock() / 2 % 1, 1, 1)
						v403.Mesh.ButterLabel.Color = v523
						v403.Wax.Mesh.Color = v523
						v403.SolidWax.Mesh.Color = v523
						if not v403:FindFirstChild("Toppings") then
							break
						end
						for v560, v561 in v403.Toppings:GetChildren() do
							if (Vector2.new(v375.Position.X, v375.Position.Z) - Vector2.new(v561.Position.X, v561.Position.Z)).Magnitude >= v561.Size.Magnitude / 2 then
								continue
							end
							v561.SurfaceGui.Frame.TextLabel.TextColor3 = v523
						end
					else
						v_u_338(v403, v404)
					end
				else
					if not v404.isStacked then
						v406 = v404.wantsEditableMesh
					end
					if not v406 or (v404.editableMesh or v383) then
						continue
					end
					if v404.meshRequestedAt == nil then
						v524 = false
					else
						v524 = os.clock() - v404.meshRequestedAt < 10
					end
					if v524 or (not v_u_30.EditableMeshesAvailable or (v_u_137 > os.clock() or (os.clock() - (v_u_139[v403] or 0) < 2 or not v_u_146(v404.hitbox, v375)))) then
						continue
					end
					v_u_139[v403] = os.clock()
					v404.meshRequestedAt = os.clock()
					v_u_30:initSquishyMesh(v403, nil, true)
				end
			elseif v403 == v395 and not v404.editableMesh then
				local v537
				if v404.meshRequestedAt == nil then
					v537 = false
				else
					v537 = os.clock() - v404.meshRequestedAt < 10
				end
				if v537 or (not v_u_30.EditableMeshesAvailable or (v_u_135 > os.clock() or v_u_137 > os.clock())) then
					if v404.editableMesh and os.clock() - v404.updateStartTime > 1 then
						v404.updateStartTime = os.clock()
						if v405 > 45 then
							v_u_338(v403, v404)
						end
					end
					goto l2
				end
				v404.meshRequestedAt = os.clock()
				v_u_30:initSquishyMesh(v403)
				if v404.editableMesh and (v404.vertices and v404.waxData.finalMesh) then
					v417 = (Vector2.new(v404.hitbox.Position.X, v404.hitbox.Position.Z) - Vector2.new(v375.Position.X, v375.Position.Z)).Magnitude
					v_u_28.FilterDescendantsInstances = { v374 }
					v418 = v404.hitbox
					if v403:FindFirstChild("StepCollider") then
						v419 = v418.CFrame * CFrame.new(0, 1.5, 0)
						v420 = v418.Size + Vector3.new(0, 3, 0)
					else
						v419 = v418.CFrame
						v420 = v418.Size
					end
					v421 = workspace:GetPartBoundsInBox(v419, v420, v_u_28)
					v422 = v404.hitbox.CFrame:ToObjectSpace(v375.CFrame).Position
					v423 = v421[1] and (v422.Y >= 0 and (v404.canSquish and not v383)) and true or false
					v424 = v404.fast
					if v424 ~= nil == (v_u_24 >= 1) then
						if v424 then
							v425 = v_u_23.isRest(v424)
						else
							v426 = v404.editableMesh:GetPosition(v404.vertices[1])
							v427 = v404.originalVertices
							v428 = v404.vertices[1]
							v425 = (v426 - v427[tostring(v428)]).Magnitude < 0.001
						end
						if v425 then
							if v404.solidify and v404.waxData.solidMesh then
								v404.waxData.solidMesh.Size = v404.waxData.finalMesh.Size
								v404.waxData.mesh.Size = Vector3.new(0, 0, 0)
							else
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
							end
						end
						v429 = v422.X
						v430 = v404.hitbox.Size.Y / 2
						v431 = v422.Z
						v432 = Vector3.new(v429, v430, v431)
						if v404.incomeSquish and not (v423 or v370) then
							v433 = v404.hitbox.Size.Y / 2
							v432 = Vector3.new(0, v433, 0)
							v434 = true
						else
							v434 = v423
						end
						if v425 and not v434 then
							continue
						end
						if v424 and (v_u_24 >= 2 and (v424.settled and (v424.lastIn == v434 and (v424.lastPoint and (v432 - v424.lastPoint).Magnitude < 0.02)))) then
							v435 = v_u_12[v403.Name]
							if v435 == nil then
								v436 = false
							else
								v436 = v435.squishShape == "Wave"
							end
							if not v436 then
								v437 = v_u_12[v403.Name]
								if v437 then
									v437 = v437.squishStyle
								end
								if not v437 and (not v423 or v376.MoveDirection.Magnitude <= 0) then
									continue
								end
							end
						end
						v438 = v_u_12[v403.Name]
						if v438 == nil then
							v439 = false
						else
							v439 = v438.squishShape == "Wave"
						end
						v440 = os.clock()
						v441 = v404.mesh.Size.X / 2
						if v424 and (v_u_24 >= 4 and not v423) then
							v424.skipFrame = not v424.skipFrame
							if v424.skipFrame then
								continue
							end
							v442 = 1 - (1 - v372) ^ 2
							v443 = 1 - (1 - v373) ^ 2
						else
							v443 = v373
							v442 = v372
						end
						if v424 then
							v444 = v_u_23.step
							v445 = v404.editableMesh
							v446 = v404.waxData.editableMesh
							v447 = v404.solidify
							v448 = v_u_30.Configs.SQUISH_STRENGTH
							v449 = v_u_30.Configs.SQUISH_RADIUS
							if v439 then
								v450 = v_u_298
							else
								v450 = nil
							end
							v451, v452 = v444(v424, v445, v446, v434, v432, v447, v442, v443, v448, v449, v450, v441, v440)
							if v_u_24 >= 2 then
								v453 = v452 < (v_u_24 >= 4 and 0.0001 or 1e-8)
							else
								v453 = false
							end
							v424.settled = v453
							v424.lastIn = v434
							v424.lastPoint = v432
						else
							v451 = true
						end
						for v550, v551 in v404.vertices do
							v454 = v404.originalVertices[tostring(v551)]
							v455 = v404.editableMesh:GetPosition(v551)
							if v434 then
								v456 = v_u_30.Configs.SQUISH_STRENGTH
								v457 = v_u_30.Configs.SQUISH_RADIUS
								v458 = v404.puffOffsets[tostring(v551)]
								v459 = (Vector2.new(v454.X, v454.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v457
								v460 = v454 + v458 * ((1 - math.clamp(v459, 0, 1)) * 0.5 + 0.5)
								if v439 then
									v461 = v460.X / v441
									v462 = v461 * 3.141592653589793 * 2 * 1.25 - v440 * 7
									v463 = math.sin(v462) * 0.45
									v464 = v461 * 3.141592653589793 * 0.5
									v465 = v463 * (math.cos(v464) * 0.45 + 0.55)
									v460 = v460 + Vector3.new(0, v465, 0)
								end
								v466 = (v460 - v432).Magnitude / v457
								v467 = v456 * (1 - math.clamp(v466, 0, 1))
								v468 = v455:Lerp(v460 - Vector3.new(0, v467, 0), v442)
							else
								v468 = v455:Lerp(v454, v443)
							end
							v404.editableMesh:SetPosition(v551, v468)
						end
						if v404.waxData and v404.waxData.editableMesh then
							v469 = v443
							v470 = v442
							v471 = {}
							v472 = not v424 and true or v451
							for v552, v553 in v404.waxData.faces do
								v473 = v404.waxData.fragmentPositions[tostring(v553)]
								v474 = Vector3.new(0, 0, 0)
								v475 = v_u_30.Configs.SQUISH_STRENGTH
								v476 = v_u_30.Configs.SQUISH_RADIUS
								if v434 then
									v477 = (Vector2.new(v473.X, v473.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v476
									v478 = 1 - math.clamp(v477, 0, 1)
									v474 = v474 + v404.waxData.fragmentPuffOffsets[tostring(v553)] * v478
									v472 = false
								end
								for v554, v555 in v404.waxData.editableMesh:GetFaceVertices(v553) do
									if v471[v555] then
										continue
									end
									v471[v555] = true
									v479 = v404.waxData.originalVertices[tostring(v555)] + v474
									if v434 then
										v480 = (Vector2.new(v479.X, v479.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v476
										v481 = 1 - math.clamp(v480, 0, 1)
										v482 = v479 + v404.waxData.puffOffsets[tostring(v555)] * (v481 * 0.5 + 0.5)
										if v439 then
											v483 = v482.X / v441
											v484 = v483 * 3.141592653589793 * 2 * 1.25 - v440 * 7
											v485 = math.sin(v484) * 0.45
											v486 = v483 * 3.141592653589793 * 0.5
											v487 = v485 * (math.cos(v486) * 0.45 + 0.55)
											v482 = v482 + Vector3.new(0, v487, 0)
										end
										v488 = (v482 - v432).Magnitude / v476
										v489 = v475 * (1 - math.clamp(v488, 0, 1))
										v490 = v482 - Vector3.new(0, v489, 0)
										v491 = v404.waxData.editableMesh:GetPosition(v555):Lerp(v490, v442)
										v404.waxData.editableMesh:SetPosition(v555, v491)
									else
										if v404.solidify then
											continue
										end
										if (v404.waxData.originalVertices[tostring(v555)] - v404.waxData.editableMesh:GetPosition(v555)).Magnitude > 0.1 then
											v472 = false
										end
										v492 = v404.waxData.editableMesh:GetPosition(v555):Lerp(v479, v443)
										v404.waxData.editableMesh:SetPosition(v555, v492)
									end
								end
							end
							if v472 then
								v404.solidify = true
							elseif v404.solidify then
								v404.solidify = false
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
								v404.waxData.mesh:ApplyMesh(v404.waxData.finalMesh)
								if v404.waxData.solidMesh then
									v404.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
								end
							end
							if v404.solidify and v404.waxData.solidMesh then
								v404.waxData.solidMesh.Size = v404.waxData.solidMesh.Size:Lerp(v404.waxData.finalMesh.Size, v443 * 10)
								v404.waxData.mesh.Size = v404.waxData.mesh.Size:Lerp(Vector3.new(0, 0, 0), v443 * 0.01)
							else
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
							end
							if v434 then
								v404.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
							end
						else
							v469 = v443
							v470 = v442
						end
						if v404.toppingData then
							for v556, v557 in v404.toppingData.model:GetChildren() do
								v493 = v404.toppingData.originalCF[v557]
								if not v493 then
									continue
								end
								v494 = v493.Position
								if v434 then
									v495 = v_u_30.Configs.SQUISH_STRENGTH
									v496 = v_u_12[v403.Name]
									if v496 then
										v496 = v496.squishStyle
									end
									if v496 then
										v495 = v495 * 1.25
									end
									v497 = v_u_30.Configs.SQUISH_RADIUS
									v498 = v404.toppingData.puffOffsets[v557]
									v499 = (Vector2.new(v494.X, v494.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v497
									v500 = 1 - math.clamp(v499, 0, 1)
									v501 = v494 + (v498 * 0.5 + v498 * 0.5 * v500)
									if v439 then
										v502 = v501.X / v441
										v503 = v502 * 3.141592653589793 * 2 * 1.25 - v440 * 7
										v504 = math.sin(v503) * 0.45
										v505 = v502 * 3.141592653589793 * 0.5
										v506 = v504 * (math.cos(v505) * 0.45 + 0.55)
										v501 = v501 + Vector3.new(0, v506, 0)
									end
									v507 = (v501 - v432).Magnitude / v497
									v508 = v495 * (1 - math.clamp(v507, 0, 1))
									v509 = v501 - Vector3.new(0, v508, 0)
									v510 = v404.mesh.CFrame * (v493.Rotation + v509)
									v511 = (v557:IsA("Model") and v557:GetPivot() or v557.CFrame):Lerp(v510, v470)
								else
									v512 = v404.mesh.CFrame * (v493.Rotation + v494)
									v511 = (v557:IsA("Model") and v557:GetPivot() or v557.CFrame):Lerp(v512, v469)
								end
								v513 = v_u_12[v403.Name]
								if v513 then
									v513 = v513.squishStyle
								end
								if v513 == "Keycap" then
									v514 = v403.Mesh.ButterLabel.Color:Lerp(Color3.fromRGB(90, 90, 90), 0.0025)
									v515 = v403.Mesh.ButterLabel.Color:Lerp(Color3.fromRGB(90, 90, 90), 0.00025)
									v403.Mesh.ButterLabel.Color = v514
									v403.Wax.Mesh.Color = v515
									v403.SolidWax.Mesh.Color = v515
									for v558, v559 in v403.Toppings:GetChildren() do
										v559.SurfaceGui.Frame.TextLabel.TextColor3 = v559.SurfaceGui.Frame.TextLabel.TextColor3:Lerp(Color3.fromRGB(90, 90, 90), 0.0025)
									end
								end
								if v557:IsA("Model") then
									v557:PivotTo(v511)
								else
									v557.CFrame = v511
								end
							end
						end
						if not v434 then
							break
						end
						if v_u_24 >= 2 then
							v_u_369(v404, v423, v370)
						elseif not v370 or os.clock() - (v404.lastMeshBuild or 0) >= 0.1 then
							v404.lastMeshBuild = os.clock()
							v516 = v_u_4:CreateMeshPartAsync(Content.fromObject(v404.editableMesh), {
								["CollisionFidelity"] = Enum.CollisionFidelity.Default,
								["RenderFidelity"] = Enum.RenderFidelity.Precise
							})
							v404.mesh.Size = v516.Size
							v404.mesh:ApplyMesh(v516)
						end
						v517 = os.clock() - v_u_134
						v518 = v_u_299
						v519 = v_u_12[v403.Name]
						if v519 then
							v519 = v519.squishStyle
						end
						if (v518[v519 or ""] or 0.2) >= v517 or (v376.MoveDirection.Magnitude <= 0 or not v423) then
							break
						end
						v_u_134 = os.clock()
						if v_u_20.get("Vibrations") then
							v_u_7:Play()
						end
						if v_u_25 and v_u_26 then
							v520 = v_u_21.getPart(v403, "Wax", 1)
							if v520 then
								v520 = v520:WaitForChild("Mesh", 1)
							end
							if v403:GetAttribute("HasWax") and (not v520 or v520.Transparency <= 0.7) then
								v521 = v_u_25[math.random(#v_u_25)]
							else
								v521 = v_u_26[math.random(#v_u_26)]
							end
							v521.PlaybackSpeed = v_u_27:NextNumber() * 0.8 + 1.2
							v521:Play()
							v_u_323(v403)
						end
						v522 = v_u_12[v403.Name]
						if v522 then
							v522 = v522.squishStyle
						end
						if v522 ~= "Keycap" then
							break
						end
						v523 = Color3.fromHSV(os.clock() / 2 % 1, 1, 1)
						v403.Mesh.ButterLabel.Color = v523
						v403.Wax.Mesh.Color = v523
						v403.SolidWax.Mesh.Color = v523
						if not v403:FindFirstChild("Toppings") then
							break
						end
						for v560, v561 in v403.Toppings:GetChildren() do
							if (Vector2.new(v375.Position.X, v375.Position.Z) - Vector2.new(v561.Position.X, v561.Position.Z)).Magnitude >= v561.Size.Magnitude / 2 then
								continue
							end
							v561.SurfaceGui.Frame.TextLabel.TextColor3 = v523
						end
					else
						v_u_338(v403, v404)
					end
				else
					if not v404.isStacked then
						v406 = v404.wantsEditableMesh
					end
					if not v406 or (v404.editableMesh or v383) then
						continue
					end
					if v404.meshRequestedAt == nil then
						v524 = false
					else
						v524 = os.clock() - v404.meshRequestedAt < 10
					end
					if v524 or (not v_u_30.EditableMeshesAvailable or (v_u_137 > os.clock() or (os.clock() - (v_u_139[v403] or 0) < 2 or not v_u_146(v404.hitbox, v375)))) then
						continue
					end
					v_u_139[v403] = os.clock()
					v404.meshRequestedAt = os.clock()
					v_u_30:initSquishyMesh(v403, nil, true)
				end
			else
				if v404.editableMesh and os.clock() - v404.updateStartTime > 1 then
					v404.updateStartTime = os.clock()
					if v405 > 45 then
						v_u_338(v403, v404)
					end
				end
				::l2::
				if v404.editableMesh and (v404.vertices and v404.waxData.finalMesh) then
					v417 = (Vector2.new(v404.hitbox.Position.X, v404.hitbox.Position.Z) - Vector2.new(v375.Position.X, v375.Position.Z)).Magnitude
					v_u_28.FilterDescendantsInstances = { v374 }
					v418 = v404.hitbox
					if v403:FindFirstChild("StepCollider") then
						v419 = v418.CFrame * CFrame.new(0, 1.5, 0)
						v420 = v418.Size + Vector3.new(0, 3, 0)
					else
						v419 = v418.CFrame
						v420 = v418.Size
					end
					v421 = workspace:GetPartBoundsInBox(v419, v420, v_u_28)
					v422 = v404.hitbox.CFrame:ToObjectSpace(v375.CFrame).Position
					v423 = v421[1] and (v422.Y >= 0 and (v404.canSquish and not v383)) and true or false
					v424 = v404.fast
					if v424 ~= nil == (v_u_24 >= 1) then
						if v424 then
							v425 = v_u_23.isRest(v424)
						else
							v426 = v404.editableMesh:GetPosition(v404.vertices[1])
							v427 = v404.originalVertices
							v428 = v404.vertices[1]
							v425 = (v426 - v427[tostring(v428)]).Magnitude < 0.001
						end
						if v425 then
							if v404.solidify and v404.waxData.solidMesh then
								v404.waxData.solidMesh.Size = v404.waxData.finalMesh.Size
								v404.waxData.mesh.Size = Vector3.new(0, 0, 0)
							else
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
							end
						end
						v429 = v422.X
						v430 = v404.hitbox.Size.Y / 2
						v431 = v422.Z
						v432 = Vector3.new(v429, v430, v431)
						if v404.incomeSquish and not (v423 or v370) then
							v433 = v404.hitbox.Size.Y / 2
							v432 = Vector3.new(0, v433, 0)
							v434 = true
						else
							v434 = v423
						end
						if v425 and not v434 then
							continue
						end
						if v424 and (v_u_24 >= 2 and (v424.settled and (v424.lastIn == v434 and (v424.lastPoint and (v432 - v424.lastPoint).Magnitude < 0.02)))) then
							v435 = v_u_12[v403.Name]
							if v435 == nil then
								v436 = false
							else
								v436 = v435.squishShape == "Wave"
							end
							if not v436 then
								v437 = v_u_12[v403.Name]
								if v437 then
									v437 = v437.squishStyle
								end
								if not v437 and (not v423 or v376.MoveDirection.Magnitude <= 0) then
									continue
								end
							end
						end
						v438 = v_u_12[v403.Name]
						if v438 == nil then
							v439 = false
						else
							v439 = v438.squishShape == "Wave"
						end
						v440 = os.clock()
						v441 = v404.mesh.Size.X / 2
						if v424 and (v_u_24 >= 4 and not v423) then
							v424.skipFrame = not v424.skipFrame
							if v424.skipFrame then
								continue
							end
							v442 = 1 - (1 - v372) ^ 2
							v443 = 1 - (1 - v373) ^ 2
						else
							v443 = v373
							v442 = v372
						end
						if v424 then
							v444 = v_u_23.step
							v445 = v404.editableMesh
							v446 = v404.waxData.editableMesh
							v447 = v404.solidify
							v448 = v_u_30.Configs.SQUISH_STRENGTH
							v449 = v_u_30.Configs.SQUISH_RADIUS
							if v439 then
								v450 = v_u_298
							else
								v450 = nil
							end
							v451, v452 = v444(v424, v445, v446, v434, v432, v447, v442, v443, v448, v449, v450, v441, v440)
							if v_u_24 >= 2 then
								v453 = v452 < (v_u_24 >= 4 and 0.0001 or 1e-8)
							else
								v453 = false
							end
							v424.settled = v453
							v424.lastIn = v434
							v424.lastPoint = v432
						else
							v451 = true
						end
						for v550, v551 in v404.vertices do
							v454 = v404.originalVertices[tostring(v551)]
							v455 = v404.editableMesh:GetPosition(v551)
							if v434 then
								v456 = v_u_30.Configs.SQUISH_STRENGTH
								v457 = v_u_30.Configs.SQUISH_RADIUS
								v458 = v404.puffOffsets[tostring(v551)]
								v459 = (Vector2.new(v454.X, v454.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v457
								v460 = v454 + v458 * ((1 - math.clamp(v459, 0, 1)) * 0.5 + 0.5)
								if v439 then
									v461 = v460.X / v441
									v462 = v461 * 3.141592653589793 * 2 * 1.25 - v440 * 7
									v463 = math.sin(v462) * 0.45
									v464 = v461 * 3.141592653589793 * 0.5
									v465 = v463 * (math.cos(v464) * 0.45 + 0.55)
									v460 = v460 + Vector3.new(0, v465, 0)
								end
								v466 = (v460 - v432).Magnitude / v457
								v467 = v456 * (1 - math.clamp(v466, 0, 1))
								v468 = v455:Lerp(v460 - Vector3.new(0, v467, 0), v442)
							else
								v468 = v455:Lerp(v454, v443)
							end
							v404.editableMesh:SetPosition(v551, v468)
						end
						if v404.waxData and v404.waxData.editableMesh then
							v469 = v443
							v470 = v442
							v471 = {}
							v472 = not v424 and true or v451
							for v552, v553 in v404.waxData.faces do
								v473 = v404.waxData.fragmentPositions[tostring(v553)]
								v474 = Vector3.new(0, 0, 0)
								v475 = v_u_30.Configs.SQUISH_STRENGTH
								v476 = v_u_30.Configs.SQUISH_RADIUS
								if v434 then
									v477 = (Vector2.new(v473.X, v473.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v476
									v478 = 1 - math.clamp(v477, 0, 1)
									v474 = v474 + v404.waxData.fragmentPuffOffsets[tostring(v553)] * v478
									v472 = false
								end
								for v554, v555 in v404.waxData.editableMesh:GetFaceVertices(v553) do
									if v471[v555] then
										continue
									end
									v471[v555] = true
									v479 = v404.waxData.originalVertices[tostring(v555)] + v474
									if v434 then
										v480 = (Vector2.new(v479.X, v479.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v476
										v481 = 1 - math.clamp(v480, 0, 1)
										v482 = v479 + v404.waxData.puffOffsets[tostring(v555)] * (v481 * 0.5 + 0.5)
										if v439 then
											v483 = v482.X / v441
											v484 = v483 * 3.141592653589793 * 2 * 1.25 - v440 * 7
											v485 = math.sin(v484) * 0.45
											v486 = v483 * 3.141592653589793 * 0.5
											v487 = v485 * (math.cos(v486) * 0.45 + 0.55)
											v482 = v482 + Vector3.new(0, v487, 0)
										end
										v488 = (v482 - v432).Magnitude / v476
										v489 = v475 * (1 - math.clamp(v488, 0, 1))
										v490 = v482 - Vector3.new(0, v489, 0)
										v491 = v404.waxData.editableMesh:GetPosition(v555):Lerp(v490, v442)
										v404.waxData.editableMesh:SetPosition(v555, v491)
									else
										if v404.solidify then
											continue
										end
										if (v404.waxData.originalVertices[tostring(v555)] - v404.waxData.editableMesh:GetPosition(v555)).Magnitude > 0.1 then
											v472 = false
										end
										v492 = v404.waxData.editableMesh:GetPosition(v555):Lerp(v479, v443)
										v404.waxData.editableMesh:SetPosition(v555, v492)
									end
								end
							end
							if v472 then
								v404.solidify = true
							elseif v404.solidify then
								v404.solidify = false
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
								v404.waxData.mesh:ApplyMesh(v404.waxData.finalMesh)
								if v404.waxData.solidMesh then
									v404.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
								end
							end
							if v404.solidify and v404.waxData.solidMesh then
								v404.waxData.solidMesh.Size = v404.waxData.solidMesh.Size:Lerp(v404.waxData.finalMesh.Size, v443 * 10)
								v404.waxData.mesh.Size = v404.waxData.mesh.Size:Lerp(Vector3.new(0, 0, 0), v443 * 0.01)
							else
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
							end
							if v434 then
								v404.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
								v404.waxData.mesh.Size = v404.waxData.finalMesh.Size
							end
						else
							v469 = v443
							v470 = v442
						end
						if v404.toppingData then
							for v556, v557 in v404.toppingData.model:GetChildren() do
								v493 = v404.toppingData.originalCF[v557]
								if not v493 then
									continue
								end
								v494 = v493.Position
								if v434 then
									v495 = v_u_30.Configs.SQUISH_STRENGTH
									v496 = v_u_12[v403.Name]
									if v496 then
										v496 = v496.squishStyle
									end
									if v496 then
										v495 = v495 * 1.25
									end
									v497 = v_u_30.Configs.SQUISH_RADIUS
									v498 = v404.toppingData.puffOffsets[v557]
									v499 = (Vector2.new(v494.X, v494.Z) - Vector2.new(v432.X, v432.Z)).Magnitude / v497
									v500 = 1 - math.clamp(v499, 0, 1)
									v501 = v494 + (v498 * 0.5 + v498 * 0.5 * v500)
									if v439 then
										v502 = v501.X / v441
										v503 = v502 * 3.141592653589793 * 2 * 1.25 - v440 * 7
										v504 = math.sin(v503) * 0.45
										v505 = v502 * 3.141592653589793 * 0.5
										v506 = v504 * (math.cos(v505) * 0.45 + 0.55)
										v501 = v501 + Vector3.new(0, v506, 0)
									end
									v507 = (v501 - v432).Magnitude / v497
									v508 = v495 * (1 - math.clamp(v507, 0, 1))
									v509 = v501 - Vector3.new(0, v508, 0)
									v510 = v404.mesh.CFrame * (v493.Rotation + v509)
									v511 = (v557:IsA("Model") and v557:GetPivot() or v557.CFrame):Lerp(v510, v470)
								else
									v512 = v404.mesh.CFrame * (v493.Rotation + v494)
									v511 = (v557:IsA("Model") and v557:GetPivot() or v557.CFrame):Lerp(v512, v469)
								end
								v513 = v_u_12[v403.Name]
								if v513 then
									v513 = v513.squishStyle
								end
								if v513 == "Keycap" then
									v514 = v403.Mesh.ButterLabel.Color:Lerp(Color3.fromRGB(90, 90, 90), 0.0025)
									v515 = v403.Mesh.ButterLabel.Color:Lerp(Color3.fromRGB(90, 90, 90), 0.00025)
									v403.Mesh.ButterLabel.Color = v514
									v403.Wax.Mesh.Color = v515
									v403.SolidWax.Mesh.Color = v515
									for v558, v559 in v403.Toppings:GetChildren() do
										v559.SurfaceGui.Frame.TextLabel.TextColor3 = v559.SurfaceGui.Frame.TextLabel.TextColor3:Lerp(Color3.fromRGB(90, 90, 90), 0.0025)
									end
								end
								if v557:IsA("Model") then
									v557:PivotTo(v511)
								else
									v557.CFrame = v511
								end
							end
						end
						if not v434 then
							break
						end
						if v_u_24 >= 2 then
							v_u_369(v404, v423, v370)
						elseif not v370 or os.clock() - (v404.lastMeshBuild or 0) >= 0.1 then
							v404.lastMeshBuild = os.clock()
							v516 = v_u_4:CreateMeshPartAsync(Content.fromObject(v404.editableMesh), {
								["CollisionFidelity"] = Enum.CollisionFidelity.Default,
								["RenderFidelity"] = Enum.RenderFidelity.Precise
							})
							v404.mesh.Size = v516.Size
							v404.mesh:ApplyMesh(v516)
						end
						v517 = os.clock() - v_u_134
						v518 = v_u_299
						v519 = v_u_12[v403.Name]
						if v519 then
							v519 = v519.squishStyle
						end
						if (v518[v519 or ""] or 0.2) >= v517 or (v376.MoveDirection.Magnitude <= 0 or not v423) then
							break
						end
						v_u_134 = os.clock()
						if v_u_20.get("Vibrations") then
							v_u_7:Play()
						end
						if v_u_25 and v_u_26 then
							v520 = v_u_21.getPart(v403, "Wax", 1)
							if v520 then
								v520 = v520:WaitForChild("Mesh", 1)
							end
							if v403:GetAttribute("HasWax") and (not v520 or v520.Transparency <= 0.7) then
								v521 = v_u_25[math.random(#v_u_25)]
							else
								v521 = v_u_26[math.random(#v_u_26)]
							end
							v521.PlaybackSpeed = v_u_27:NextNumber() * 0.8 + 1.2
							v521:Play()
							v_u_323(v403)
						end
						v522 = v_u_12[v403.Name]
						if v522 then
							v522 = v522.squishStyle
						end
						if v522 ~= "Keycap" then
							break
						end
						v523 = Color3.fromHSV(os.clock() / 2 % 1, 1, 1)
						v403.Mesh.ButterLabel.Color = v523
						v403.Wax.Mesh.Color = v523
						v403.SolidWax.Mesh.Color = v523
						if not v403:FindFirstChild("Toppings") then
							break
						end
						for v560, v561 in v403.Toppings:GetChildren() do
							if (Vector2.new(v375.Position.X, v375.Position.Z) - Vector2.new(v561.Position.X, v561.Position.Z)).Magnitude >= v561.Size.Magnitude / 2 then
								continue
							end
							v561.SurfaceGui.Frame.TextLabel.TextColor3 = v523
						end
					else
						v_u_338(v403, v404)
					end
				else
					if not v404.isStacked then
						v406 = v404.wantsEditableMesh
					end
					if not v406 or (v404.editableMesh or v383) then
						continue
					end
					if v404.meshRequestedAt == nil then
						v524 = false
					else
						v524 = os.clock() - v404.meshRequestedAt < 10
					end
					if v524 or (not v_u_30.EditableMeshesAvailable or (v_u_137 > os.clock() or (os.clock() - (v_u_139[v403] or 0) < 2 or not v_u_146(v404.hitbox, v375)))) then
						continue
					end
					v_u_139[v403] = os.clock()
					v404.meshRequestedAt = os.clock()
					v_u_30:initSquishyMesh(v403, nil, true)
				end
			end
		else
			if v404.editableMesh then
				v404.editableMesh:Destroy()
				v404.editableMesh = nil
			end
			if v404.waxData and v404.waxData.editableMesh then
				v404.waxData.editableMesh:Destroy()
				v404.waxData.editableMesh = nil
			end
			local v562 = v404.isStacked
			if v562 then
				v562 = table.find(v_u_30.SquishyStack, v403)
			end
			if v562 then
				table.remove(v_u_30.SquishyStack, v562)
			end
			v_u_29[v403] = nil
			local v563 = v_u_133.FilterDescendantsInstances
			local v564 = table.find(v563, v403)
			if not v564 then
				continue
			end
			table.remove(v563, v564)
			v_u_133.FilterDescendantsInstances = v563
		end
	end
end
local function v_u_590(p_u_566) -- name: onCharacterAdded
	-- upvalues: (copy) v_u_133, (copy) v_u_10, (copy) v_u_21, (copy) v_u_323, (copy) v_u_12, (ref) v_u_25, (ref) v_u_26
	local v567 = p_u_566:WaitForChild("Humanoid")
	local v_u_568 = p_u_566:WaitForChild("HumanoidRootPart")
	v567.Jumping:Connect(function(p569)
		-- upvalues: (copy) p_u_566, (copy) v_u_568, (ref) v_u_133, (ref) v_u_10
		if p569 and p_u_566:FindFirstChild("HumanoidRootPart") then
			if workspace:Raycast(v_u_568.Position, -v_u_568.CFrame.UpVector * 10, v_u_133) then
				local v570 = v_u_10.UnstickSound:Clone()
				v570.PlayOnRemove = true
				v570.Looped = false
				v570.Parent = v_u_568
				v570:Destroy()
				local v571 = v_u_10.SquishyPopSound:Clone()
				v571.PlayOnRemove = true
				v571.Looped = false
				v571.Parent = v_u_568
				v571:Destroy()
			end
		end
	end)
	v567.StateChanged:Connect(function(_, p572)
		-- upvalues: (copy) p_u_566, (copy) v_u_568, (ref) v_u_133, (ref) v_u_10, (ref) v_u_21, (ref) v_u_323, (ref) v_u_12
		if p572 == Enum.HumanoidStateType.Landed or not p_u_566:FindFirstChild("HumanoidRootPart") then
			local v573 = workspace:Raycast(v_u_568.Position, -v_u_568.CFrame.UpVector * 10, v_u_133)
			if v573 and (v573.Instance.Parent and v573.Instance.Parent:HasTag("Squishy")) then
				local v574 = v_u_10.CrackLandingSound
				local v575 = v_u_10.SquishLandingSound
				local v576 = v_u_21.getPart(v573.Instance.Parent, "Wax"):WaitForChild("Mesh")
				if v573.Instance.Parent:GetAttribute("HasWax") and v576.Transparency < 0.7 then
					local v577 = v574:Clone()
					v577.PlayOnRemove = true
					v577.Looped = false
					v577.Parent = v_u_568
					v577:Destroy()
				end
				local v578 = v573.Instance.Parent
				v_u_323(v578)
				local v579 = v_u_12[v578.Name]
				if v579 then
					v579 = v579.squishStyle
				end
				if v579 == "Keycap" then
					local v580 = Color3.fromHSV(os.clock() / 2 % 1, 1, 1)
					v578.Mesh.ButterLabel.Color = v580
					v578.Wax.Mesh.Color = v580
					v578.SolidWax.Mesh.Color = v580
					if v578:FindFirstChild("Toppings") then
						for _, v581 in v578.Toppings:GetChildren() do
							if (Vector2.new(v_u_568.Position.X, v_u_568.Position.Z) - Vector2.new(v581.Position.X, v581.Position.Z)).Magnitude >= v581.Size.Magnitude / 2 then
								continue
							end
							v581.SurfaceGui.Frame.TextLabel.TextColor3 = v580
						end
					end
				end
				local v582 = v575:Clone()
				v582.PlayOnRemove = true
				v582.Looped = false
				v582.Parent = v_u_568
				v582:Destroy()
			end
		end
	end)
	task.wait(2)
	local v583 = v_u_568:FindFirstChild("Running")
	if v583 then
		v583.Volume = 0
	end
	v_u_25 = {}
	for _, v584 in v_u_10:WaitForChild("CrackSounds"):GetChildren() do
		local v585 = v584:Clone()
		v584.Looped = false
		v584.PlayOnRemove = false
		local v586 = v_u_25
		table.insert(v586, v585)
		v585.Parent = v_u_568
	end
	v_u_26 = {}
	for _, v587 in v_u_10:WaitForChild("SquishySounds"):GetChildren() do
		local v588 = v587:Clone()
		v587.Looped = false
		v587.PlayOnRemove = false
		local v589 = v_u_26
		table.insert(v589, v588)
		v588.Parent = v_u_568
	end
end
local v_u_591 = {}
local v_u_592 = 0
local function v_u_598(p593) -- name: takeIncomeSoundSlot
	-- upvalues: (copy) v_u_591, (ref) v_u_592
	local v594 = os.clock()
	for v595 = #v_u_591, 1, -1 do
		if v_u_591[v595] > v594 then
			continue
		end
		table.remove(v_u_591, v595)
	end
	if v594 < v_u_592 or #v_u_591 >= 12 then
		return false
	end
	local v596 = v_u_591
	local v597 = v594 + p593
	table.insert(v596, v597)
	v_u_592 = v594 + p593 / 12
	return true
end
local function v_u_650(p_u_599) -- name: countSquishyStack
	-- upvalues: (copy) v_u_30, (copy) v_u_2, (copy) v_u_13, (copy) v_u_29, (copy) v_u_18, (copy) v_u_28, (copy) v_u_21, (copy) v_u_12, (copy) v_u_598, (copy) v_u_10, (copy) v_u_323, (copy) v_u_17
	if #v_u_30.SquishyStack > 0 then
		task.spawn(function()
			-- upvalues: (ref) v_u_2, (ref) v_u_13, (ref) v_u_30, (ref) v_u_29, (ref) v_u_18, (ref) v_u_28, (ref) v_u_21, (ref) v_u_12, (ref) v_u_598, (ref) v_u_10, (ref) v_u_323, (ref) v_u_17, (copy) p_u_599
			local v_u_600 = v_u_2.Character
			local v_u_601
			if v_u_600 then
				v_u_601 = v_u_600:FindFirstChild("HumanoidRootPart")
			else
				v_u_601 = v_u_600
			end
			if v_u_600 and v_u_601 then
				local v602 = v_u_13.getBest(v_u_30.SquishyStack)
				for v_u_603 = #v_u_30.SquishyStack, 1, -1 do
					local v_u_604 = v_u_30.SquishyStack[v_u_603]
					local v_u_605 = v_u_29[v_u_604]
					if not (v_u_605 and v_u_604) then
						continue
					end
					local v606 = (v_u_603 % 2 - 0.5) * 2
					v_u_605.incomeGui.StudsOffset = Vector3.new(v606, 0, 0)
					local v607 = v_u_13.getButterBase(v_u_604, v602)
					local v608 = v_u_605.incomeGui:FindFirstChild("TextLabel")
					if v608 then
						v608.Text = ("+$%*"):format((v_u_18(v607)))
					end
					task.spawn(function()
						-- upvalues: (ref) v_u_28, (copy) v_u_600, (copy) v_u_604, (copy) v_u_605, (copy) v_u_601, (ref) v_u_21, (ref) v_u_30, (ref) v_u_12, (copy) v_u_603, (ref) v_u_598, (ref) v_u_10, (ref) v_u_323
						v_u_28.FilterDescendantsInstances = { v_u_600 }
						local v609 = v_u_604
						local v610 = v_u_605.hitbox
						local v611, v612
						if v609:FindFirstChild("StepCollider") then
							v611 = v610.CFrame * CFrame.new(0, 1.5, 0)
							v612 = v610.Size + Vector3.new(0, 3, 0)
						else
							v611 = v610.CFrame
							v612 = v610.Size
						end
						local v613 = workspace:GetPartBoundsInBox(v611, v612, v_u_28)
						local v614 = v_u_605.hitbox.CFrame:ToObjectSpace(v_u_601.CFrame).Position
						local _ = v613[1] and (v614.Y >= 0 and v_u_605.canSquish) and true or false
						if v_u_601 then
							local _ = (Vector2.new(v_u_605.hitbox.Position.X, v_u_605.hitbox.Position.Z) - Vector2.new(v_u_601.Position.X, v_u_601.Position.Z)).Magnitude
						end
						v_u_605.incomeSquish = true
						v_u_21.pulse(v_u_604, true)
						if not v_u_605.editableMesh then
							local v615 = v_u_21.getPart(v_u_604, "Mesh", 1)
							if v615 and (v_u_30.EditableMeshesAvailable and v_u_30.PreloadedMeshes.ButterSquishy.squishedMesh) then
								v615:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.squishedMesh)
								v_u_605.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.meshSize
							end
							local v616 = v_u_21.getPart(v_u_604, "Wax", 1)
							if v616 then
								v616 = v616:WaitForChild("Mesh", 1)
							end
							local v617 = v_u_12[v_u_604.Name]
							if v617 then
								v617 = v617.squishStyle
							end
							if v617 == "Keycap" then
								local v618 = Color3.fromHSV(os.clock() / 2 % 1, 1, 1)
								v_u_604.Mesh.ButterLabel.Color = v618
								v_u_604.Wax.Mesh.Color = v618
								v_u_604.SolidWax.Mesh.Color = v618
							end
							if v_u_605.waxData and v_u_30.EditableMeshesAvailable then
								v_u_605.waxData.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.waxMeshSize
								if v616 and (v_u_30.EditableMeshesAvailable and v_u_30.PreloadedMeshes.ButterSquishy.squishedWaxMesh) then
									v616:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.squishedWaxMesh)
								end
							end
							if v_u_605.toppingData then
								for _, v619 in v_u_605.toppingData.model:GetChildren() do
									local v620 = v_u_605.toppingData.originalCF[v619]
									if not v620 then
										continue
									end
									local v621 = v620.Position
									local v622 = v_u_30.Configs.SQUISH_STRENGTH
									local v623 = v_u_30.Configs.SQUISH_RADIUS
									local v624 = v621 + v_u_605.toppingData.puffOffsets[v619] * 0.5
									local v625 = v624.Magnitude / v623
									local v626 = v622 * (1 - math.clamp(v625, 0, 1))
									local v627 = v624 - Vector3.new(0, v626, 0)
									local v628 = v_u_605.mesh.CFrame * (v620.Rotation + v627)
									if v619:IsA("Model") then
										v619:PivotTo(v628)
									else
										v619.CFrame = v628
									end
									local v629 = v_u_12[v_u_604.Name]
									if v629 then
										v629 = v629.squishStyle
									end
									if v629 ~= "Keycap" then
										continue
									end
									v619.SurfaceGui.Frame.TextLabel.TextColor3 = Color3.fromHSV(os.clock() / 2 % 1, 1, 1)
								end
							end
						end
						local v630 = v_u_603 / 25 + 1
						if v_u_598(v_u_10.SquishLandingSound.TimeLength / v630) then
							local v631 = v_u_10.SquishLandingSound:Clone()
							v631.PlayOnRemove = true
							v631.Looped = false
							v631.PlaybackSpeed = v630
							v631.Parent = v_u_605.mesh
							v631:Destroy()
						end
						v_u_323(v_u_604)
						v_u_605.incomeTweenIn:Play()
					end)
					task.wait(1 / #v_u_30.SquishyStack)
				end
				v_u_17:playCollectorIncomeAnimation(p_u_599)
				task.wait(0.5)
				for v632 = #v_u_30.SquishyStack, 1, -1 do
					local v_u_633 = v_u_30.SquishyStack[v632]
					local v_u_634 = v_u_29[v_u_633]
					if not v_u_634 then
						continue
					end
					local v635 = (v632 % 2 - 0.5) * 2
					v_u_634.incomeGui.StudsOffset = Vector3.new(v635, 0, 0)
					task.spawn(function()
						-- upvalues: (ref) v_u_28, (copy) v_u_600, (copy) v_u_633, (copy) v_u_634, (copy) v_u_601, (ref) v_u_21, (ref) v_u_30, (ref) v_u_12
						v_u_28.FilterDescendantsInstances = { v_u_600 }
						local v636 = v_u_633
						local v637 = v_u_634.hitbox
						local v638, v639
						if v636:FindFirstChild("StepCollider") then
							v638 = v637.CFrame * CFrame.new(0, 1.5, 0)
							v639 = v637.Size + Vector3.new(0, 3, 0)
						else
							v638 = v637.CFrame
							v639 = v637.Size
						end
						local v640 = workspace:GetPartBoundsInBox(v638, v639, v_u_28)
						local v641 = v_u_634.hitbox.CFrame:ToObjectSpace(v_u_601.CFrame).Position
						local _ = v640[1] and (v641.Y >= 0 and v_u_634.canSquish) and true or false
						if v_u_601 then
							local _ = (Vector2.new(v_u_634.hitbox.Position.X, v_u_634.hitbox.Position.Z) - Vector2.new(v_u_601.Position.X, v_u_601.Position.Z)).Magnitude
						end
						v_u_634.incomeTweenOut:Play()
						if v_u_601 then
							local _ = (Vector2.new(v_u_634.hitbox.Position.X, v_u_634.hitbox.Position.Z) - Vector2.new(v_u_601.Position.X, v_u_601.Position.Z)).Magnitude
						end
						v_u_634.incomeSquish = false
						v_u_21.pulse(v_u_633, false)
						if not v_u_634.editableMesh then
							local v642 = v_u_21.getPart(v_u_633, "Mesh", 1)
							if v642 and (v_u_30.PreloadedMeshes.ButterSquishy.originalMesh and v_u_30.EditableMeshesAvailable) then
								v642:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalMesh)
								v_u_634.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.meshSize
							end
							local v643 = v_u_21.getPart(v_u_633, "Wax", 1)
							if v643 then
								v643 = v643:WaitForChild("Mesh", 1)
							end
							local v644 = v_u_12[v_u_633.Name]
							if v644 then
								v644 = v644.squishStyle
							end
							if v644 == "Keycap" then
								local v645 = Color3.fromRGB(90, 90, 90)
								v_u_633.Mesh.ButterLabel.Color = v645
								v_u_633.Wax.Mesh.Color = v645
								v_u_633.SolidWax.Mesh.Color = v645
							end
							if v643 and (v_u_634.waxData and (v_u_634.mesh and (v_u_634.mesh.Parent and v_u_30.EditableMeshesAvailable))) then
								v643:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalWaxMesh)
								v_u_634.waxData.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.waxMeshSize
							end
							if v_u_634.toppingData then
								for _, v646 in v_u_634.toppingData.model:GetChildren() do
									local v647 = v_u_634.toppingData.originalCF[v646]
									if not v647 then
										continue
									end
									local v648 = v_u_634.mesh.CFrame * (v647.Rotation + v647.Position)
									if v646:IsA("Model") then
										v646:PivotTo(v648)
									else
										v646.CFrame = v648
									end
									local v649 = v_u_12[v_u_633.Name]
									if v649 then
										v649 = v649.squishStyle
									end
									if v649 ~= "Keycap" then
										continue
									end
									v646.SurfaceGui.Frame.TextLabel.TextColor3 = Color3.fromRGB(90, 90, 90)
								end
							end
						end
					end)
					task.wait()
				end
			end
		end)
	end
end
local function v_u_667(p651, p652, p653, p654, p655) -- name: revealCrate
	-- upvalues: (copy) v_u_9, (copy) v_u_19
	local v656 = v_u_9:WaitForChild("Crates")[p651]:Clone()
	local v657 = p654.CFrame * CFrame.Angles(0, 3.141592653589793, 0)
	v_u_9.ShadowHighlight:Clone().Parent = v656
	v656:ScaleTo(0.8)
	v656.Parent = p653
	local v658 = os.clock()
	local v659 = p655 or 1
	while os.clock() - v658 < 1 * v659 do
		local v660 = (os.clock() - v658) / v659
		local v661 = v656:GetScale()
		local v662 = v660 < 0.1 and 1 or (v660 < 0.6 and 1.3 or 0.001)
		local v663 = v660 < 0.1 and 0.1 or (v660 < 0.6 and 0.05 or 0.4)
		v656:ScaleTo(v661 + (v662 - v661) * v663)
		local v664 = os.clock() * 5
		local v665 = math.sin(v664) * 1 + 2
		v656:PivotTo(v657 + Vector3.new(0, v665, 0))
		task.wait()
	end
	p653:ClearAllChildren()
	local v666 = p654:FindFirstChild((("%*Sound"):format(p652)))
	if v666 then
		v666:Play()
	end
	if p652 == "Mythic" then
		v_u_19.Fireworks.Play({
			["Origin"] = nil,
			["CameraShakeIntensity"] = 0,
			["SoundVolume"] = 0.3,
			["Origin"] = p654
		})
	end
end
local function v_u_674(p668) -- name: playCelestialReveal
	-- upvalues: (copy) v_u_19, (copy) v_u_9
	local v669 = p668:WaitForChild("MythicSound")
	local v670 = p668:WaitForChild("CelestialSound")
	v669:Play()
	v670:Play()
	v_u_19.Fireworks.Play({
		["Origin"] = nil,
		["CameraShakeIntensity"] = 0,
		["SoundVolume"] = 0.3,
		["Origin"] = p668
	})
	local v671 = v_u_9:WaitForChild("CelestialStarfall")
	local v672 = Instance.new("Part")
	v672.Name = "CelestialStarfall"
	v672.Anchored = true
	v672.CanCollide = false
	v672.CanTouch = false
	v672.CanQuery = false
	v672.Transparency = 1
	v672.Size = Vector3.new(30, 1, 14)
	v672.CFrame = p668.CFrame + Vector3.new(0, 16, 0)
	v672.Parent = workspace
	local v673 = v671:Clone()
	v673.Parent = v672
	v673:Emit(v671:GetAttribute("EmitCount") or 45)
	game:GetService("Debris"):AddItem(v672, 5)
end
local function v_u_680(p_u_675) -- name: playDivineReveal
	-- upvalues: (copy) v_u_674, (copy) v_u_9, (copy) v_u_19
	v_u_674(p_u_675)
	p_u_675:WaitForChild("DivineSound"):Play()
	local v676 = v_u_9:WaitForChild("DivineStarfall")
	local v677 = Instance.new("Part")
	v677.Name = "DivineStarfall"
	v677.Anchored = true
	v677.CanCollide = false
	v677.CanTouch = false
	v677.CanQuery = false
	v677.Transparency = 1
	v677.Size = Vector3.new(36, 1, 18)
	v677.CFrame = p_u_675.CFrame + Vector3.new(0, 18, 0)
	v677.Parent = workspace
	local v678 = v676:Clone()
	v678.Parent = v677
	v678:Emit(v676:GetAttribute("EmitCount") or 60)
	game:GetService("Debris"):AddItem(v677, 6)
	task.delay(0.6, function()
		-- upvalues: (ref) v_u_19, (copy) p_u_675
		local v679 = {
			["Origin"] = nil,
			["CameraShakeIntensity"] = 0,
			["SoundVolume"] = 0.3,
			["Origin"] = p_u_675
		}
		v_u_19.Fireworks.Play(v679)
	end)
end
local function v_u_687(p681) -- name: playDreamReveal
	-- upvalues: (copy) v_u_19, (copy) v_u_9
	local v682 = p681:WaitForChild("MythicSound")
	local v683 = p681:WaitForChild("DreamSound")
	v682:Play()
	v683:Play()
	v_u_19.Fireworks.Play({
		["Origin"] = nil,
		["CameraShakeIntensity"] = 0,
		["SoundVolume"] = 0.3,
		["Origin"] = p681
	})
	local v684 = v_u_9:WaitForChild("DreamStarfall")
	local v685 = Instance.new("Part")
	v685.Name = "DreamStarfall"
	v685.Anchored = true
	v685.CanCollide = false
	v685.CanTouch = false
	v685.CanQuery = false
	v685.Transparency = 1
	v685.Size = Vector3.new(36, 1, 18)
	v685.CFrame = p681.CFrame + Vector3.new(0, 18, 0)
	v685.Parent = workspace
	local v686 = v684:Clone()
	v686.Parent = v685
	v686:Emit(v684:GetAttribute("EmitCount") or 60)
	game:GetService("Debris"):AddItem(v685, 6)
end
local function v_u_695(p_u_688) -- name: playSugarRushReveal
	-- upvalues: (copy) v_u_19, (copy) v_u_9
	local v689 = p_u_688:WaitForChild("MythicSound")
	local v690 = p_u_688:WaitForChild("Sugar RushSound")
	v689:Play()
	v690:Play()
	v_u_19.Fireworks.Play({
		["Origin"] = nil,
		["CameraShakeIntensity"] = 0,
		["SoundVolume"] = 0.3,
		["Origin"] = p_u_688
	})
	local v691 = v_u_9:WaitForChild("Sugar RushStarfall")
	local v692 = Instance.new("Part")
	v692.Name = "SugarRushStarfall"
	v692.Anchored = true
	v692.CanCollide = false
	v692.CanTouch = false
	v692.CanQuery = false
	v692.Transparency = 1
	v692.Size = Vector3.new(36, 1, 18)
	v692.CFrame = p_u_688.CFrame + Vector3.new(0, 16, 0)
	v692.Parent = workspace
	local v693 = v691:Clone()
	v693.Parent = v692
	v693:Emit(v691:GetAttribute("EmitCount") or 70)
	game:GetService("Debris"):AddItem(v692, 6)
	task.delay(0.7, function()
		-- upvalues: (ref) v_u_19, (copy) p_u_688
		local v694 = {
			["Origin"] = nil,
			["CameraShakeIntensity"] = 0,
			["SoundVolume"] = 0.3,
			["Origin"] = p_u_688
		}
		v_u_19.Fireworks.Play(v694)
	end)
end
local function v_u_703(p_u_696) -- name: playPicnicReveal
	-- upvalues: (copy) v_u_19, (copy) v_u_9
	local v697 = p_u_696:WaitForChild("MythicSound")
	local v698 = p_u_696:WaitForChild("PicnicSound")
	v697:Play()
	v698:Play()
	v_u_19.Fireworks.Play({
		["Origin"] = nil,
		["CameraShakeIntensity"] = 0,
		["SoundVolume"] = 0.3,
		["Origin"] = p_u_696
	})
	local v699 = v_u_9:WaitForChild("PicnicStarfall")
	local v700 = Instance.new("Part")
	v700.Name = "PicnicStarfall"
	v700.Anchored = true
	v700.CanCollide = false
	v700.CanTouch = false
	v700.CanQuery = false
	v700.Transparency = 1
	v700.Size = Vector3.new(36, 1, 18)
	v700.CFrame = p_u_696.CFrame + Vector3.new(0, 16, 0)
	v700.Parent = workspace
	local v701 = v699:Clone()
	v701.Parent = v700
	v701:Emit(v699:GetAttribute("EmitCount") or 80)
	game:GetService("Debris"):AddItem(v700, 6)
	task.delay(0.6, function()
		-- upvalues: (ref) v_u_19, (copy) p_u_696
		local v702 = {
			["Origin"] = nil,
			["CameraShakeIntensity"] = 0,
			["SoundVolume"] = 0.3,
			["Origin"] = p_u_696
		}
		v_u_19.Fireworks.Play(v702)
	end)
end
local function v_u_711(p_u_704) -- name: playDotonboriReveal
	-- upvalues: (copy) v_u_19, (copy) v_u_9
	local v705 = p_u_704:WaitForChild("MythicSound")
	local v706 = p_u_704:WaitForChild("DotonboriSound")
	v705:Play()
	v706:Play()
	v_u_19.Fireworks.Play({
		["Origin"] = nil,
		["CameraShakeIntensity"] = 0,
		["SoundVolume"] = 0.3,
		["Origin"] = p_u_704
	})
	local v707 = v_u_9:WaitForChild("DotonboriStarfall")
	local v708 = Instance.new("Part")
	v708.Name = "DotonboriStarfall"
	v708.Anchored = true
	v708.CanCollide = false
	v708.CanTouch = false
	v708.CanQuery = false
	v708.Transparency = 1
	v708.Size = Vector3.new(36, 1, 18)
	v708.CFrame = p_u_704.CFrame + Vector3.new(0, 16, 0)
	v708.Parent = workspace
	local v709 = v707:Clone()
	v709.Parent = v708
	v709:Emit(v707:GetAttribute("EmitCount") or 80)
	game:GetService("Debris"):AddItem(v708, 6)
	task.delay(0.6, function()
		-- upvalues: (ref) v_u_19, (copy) p_u_704
		local v710 = {
			["Origin"] = nil,
			["CameraShakeIntensity"] = 0,
			["SoundVolume"] = 0.3,
			["Origin"] = p_u_704
		}
		v_u_19.Fireworks.Play(v710)
	end)
end
local v_u_712 = 0
local function v_u_761(p713, p714) -- name: squishyRollAnimation
	-- upvalues: (copy) v_u_17, (copy) v_u_9, (ref) v_u_712, (copy) v_u_2, (copy) v_u_27, (copy) v_u_12, (copy) v_u_667, (copy) v_u_19, (copy) v_u_674, (copy) v_u_680, (copy) v_u_687, (copy) v_u_695, (copy) v_u_703, (copy) v_u_711
	local v715 = v_u_17.PlotModel
	if v715 then
		local v716 = v_u_9:WaitForChild("Squishies"):GetChildren()
		local v_u_717 = v715:WaitForChild("SquishyShadows")
		local v718 = v715:WaitForChild("RolledSquishyPlaceHolder")
		v_u_712 = v_u_712 + 1
		local v_u_719 = v_u_712
		task.delay(4, function()
			-- upvalues: (ref) v_u_712, (copy) v_u_719, (copy) v_u_717
			if v_u_712 == v_u_719 then
				v_u_717:ClearAllChildren()
			end
		end)
		local v720 = v_u_2:GetAttribute("PetRollSpeed")
		local v721 = typeof(v720) ~= "number" and 0 or v720
		local v722 = 1 - math.clamp(v721, 0, 0.5)
		local v723 = os.clock()
		local v724 = 0
		local v725 = nil
		while os.clock() - v723 < v722 * 1 do
			v724 = v724 + 1
			v725 = v718:WaitForChild("TickSound", 1)
			if v725 then
				v725 = v725:Clone()
				v725.Parent = v718
				v725:Destroy()
			end
			v_u_717:ClearAllChildren()
			local v726 = v716[v_u_27:NextInteger(1, #v716)]:Clone()
			local v727 = 0
			while (v_u_12[v726.Name] == nil or v_u_12[v726.Name].rarity == "Limited") and v727 < 50 do
				v727 = v727 + 1
				v726 = v716[v_u_27:NextInteger(1, #v716)]:Clone()
			end
			local v728 = v726:WaitForChild("Hitbox"):WaitForChild("InfoGui")
			local v729 = v728:WaitForChild("PriceText")
			local v730 = v728:WaitForChild("NameText")
			local v731 = v728:WaitForChild("RarityText")
			v729.Visible = false
			v730.Visible = false
			v731.Visible = true
			v726:WaitForChild("Mesh").Transparency = 0
			if v726:FindFirstChild("Toppings") and v726.Name ~= "MozzarellaButter" then
				for _, v732 in v726:WaitForChild("Toppings"):GetChildren() do
					if v732:IsA("Model") then
						for _, v733 in v732:GetDescendants() do
							if not v733:IsA("BasePart") or v733:GetAttribute("SeeThrough") then
								continue
							end
							v733.Transparency = 0
						end
					else
						v732.Transparency = 0
					end
				end
			end
			v_u_9.ShadowHighlight:Clone().Parent = v726
			v726:ScaleTo(0.8)
			v726.Parent = v_u_717
			local v734 = os.clock()
			while os.clock() - v734 < (v724 * 0.01 + 0.03) * v722 do
				local v735 = v726:GetScale()
				v726:ScaleTo(v735 + (1 - v735) * 0.1)
				local v736 = v718.CFrame
				local v737 = os.clock() * 5
				local v738 = math.sin(v737) * 1 + 2
				v726:PivotTo(v736 + Vector3.new(0, v738, 0))
				task.wait()
			end
		end
		if v725 then
			local v739 = v725:Clone()
			v739.Parent = v718
			v739:Destroy()
		end
		v_u_717:ClearAllChildren()
		if v_u_9:WaitForChild("Crates"):FindFirstChild(p713) then
			v_u_667(p713, p714, v_u_717, v718, v722)
			return
		else
			local v740 = v_u_9.Squishies:FindFirstChild(p713)
			if v740 then
				local v741 = v740:Clone()
				local v742 = v741:WaitForChild("Hitbox"):WaitForChild("InfoGui")
				local v743 = v742:WaitForChild("PriceText")
				local v744 = v742:WaitForChild("NameText")
				local v745 = v742:WaitForChild("RarityText")
				v743.Visible = false
				v744.Visible = false
				v745.Visible = true
				v741:WaitForChild("Mesh").Transparency = 0
				if v741:FindFirstChild("Toppings") and v741.Name ~= "MozzarellaButter" then
					for _, v746 in v741:WaitForChild("Toppings"):GetChildren() do
						if v746:IsA("Model") then
							for _, v747 in v746:GetDescendants() do
								if not v747:IsA("BasePart") or v747:GetAttribute("SeeThrough") then
									continue
								end
								v747.Transparency = 0
							end
						else
							v746.Transparency = 0
						end
					end
				end
				v_u_9.ShadowHighlight:Clone().Parent = v741
				v741:ScaleTo(0.8)
				v741.Parent = v_u_717
				local v748 = os.clock()
				while os.clock() - v748 < v722 * 0.1 do
					local v749 = v741:GetScale()
					v741:ScaleTo(v749 + (1 - v749) * 0.1)
					local v750 = v718.CFrame
					local v751 = os.clock() * 5
					local v752 = math.sin(v751) * 1 + 2
					v741:PivotTo(v750 + Vector3.new(0, v752, 0))
					task.wait()
				end
				while os.clock() - v748 < v722 * 0.6 do
					local v753 = v741:GetScale()
					v741:ScaleTo(v753 + (1.3 - v753) * 0.05)
					local v754 = v718.CFrame
					local v755 = os.clock() * 5
					local v756 = math.sin(v755) * 1 + 2
					v741:PivotTo(v754 + Vector3.new(0, v756, 0))
					task.wait()
				end
				while os.clock() - v748 < v722 * 1 do
					local v757 = v741:GetScale()
					v741:ScaleTo(v757 + (0.001 - v757) * 0.4)
					local v758 = v718.CFrame
					local v759 = os.clock() * 5
					local v760 = math.sin(v759) * 1 + 2
					v741:PivotTo(v758 + Vector3.new(0, v760, 0))
					task.wait()
				end
				v_u_717:ClearAllChildren()
				if p714 == "Common" then
					v718:WaitForChild("CommonSound"):Play()
					return
				elseif p714 == "Rare" then
					v718:WaitForChild("RareSound"):Play()
					return
				elseif p714 == "Epic" then
					v718:WaitForChild("EpicSound"):Play()
					return
				elseif p714 == "Legendary" then
					v718:WaitForChild("LegendarySound"):Play()
					return
				elseif p714 == "Mythic" then
					v718:WaitForChild("MythicSound"):Play()
					v_u_19.Fireworks.Play({
						["Origin"] = nil,
						["CameraShakeIntensity"] = 0,
						["SoundVolume"] = 0.3,
						["Origin"] = v718
					})
					return
				elseif p714 == "Celestial" then
					v_u_674(v718)
					return
				elseif p714 == "Divine" then
					v_u_680(v718)
					return
				elseif p714 == "Dream" then
					v_u_687(v718)
					return
				elseif p714 == "Sugar Rush" then
					v_u_695(v718)
					return
				elseif p714 == "Picnic" then
					v_u_703(v718)
				elseif p714 == "Dotonbori" then
					v_u_711(v718)
				end
			else
				warn("[SquishyHandler] roll reveal: no Assets.Squishies." .. tostring(p713))
				return
			end
		end
	else
		return
	end
end
local function v_u_765(p762) -- name: checkRolledSquishyPrice
	-- upvalues: (copy) v_u_2, (copy) v_u_12
	if p762 and p762:IsA("Model") then
		local v763 = p762:WaitForChild("Hitbox"):WaitForChild("InfoGui"):WaitForChild("PriceText")
		local v764 = v_u_2:WaitForChild("MoneyValue")
		if v_u_12[p762.Name].price > v764.Value then
			v763.TextColor3 = Color3.fromRGB(255, 19, 19)
		else
			v763.TextColor3 = Color3.new(1, 1, 1)
		end
	else
		return
	end
end
local function v_u_773() -- name: updateGivePrompts
	-- upvalues: (copy) v_u_2, (copy) v_u_14, (copy) v_u_1
	local v766 = v_u_2:GetAttribute("SquishyEquipped")
	local v767 = v766 ~= nil
	local v768 = typeof(v766) ~= "string" and 1 or v_u_14.stationsNeeded(v766)
	for _, v769 in v_u_1:GetPlayers() do
		local v770 = v769.Character
		if v770 then
			v770 = v770:FindFirstChild("HumanoidRootPart")
		end
		if v770 then
			v770 = v770:FindFirstChild("GivePrompt")
		end
		if not v770 then
			continue
		end
		local v771 = v769:GetAttribute("WaxStations")
		local v772
		if v767 then
			v772 = not v_u_2:GetAttribute("AtOwnLever")
		else
			v772 = v767
		end
		v770.Enabled = v772
		v770.ObjectText = (typeof(v771) ~= "number" or v771 >= v768) and "" or ("Needs %* wax stations"):format(v768)
	end
end
local function v_u_778(p_u_774, p775) -- name: attachGivePrompt
	-- upvalues: (copy) v_u_9, (copy) v_u_2, (copy) v_u_773, (copy) v_u_1, (copy) v_u_8
	if not p775:FindFirstChild("GivePrompt") then
		local v776 = v_u_9.GivePrompt:Clone()
		v776.Enabled = v_u_2:GetAttribute("SquishyEquipped") ~= nil
		v776.Parent = p775
		v_u_773()
		v776.Triggered:Connect(function(p777)
			-- upvalues: (ref) v_u_2, (copy) p_u_774, (ref) v_u_1, (ref) v_u_8
			if p777 == v_u_2 and (p_u_774 and (p_u_774.Parent and p_u_774.Parent == v_u_1)) then
				v_u_8.GiveSquishy:FireServer(p_u_774)
			end
		end)
	end
end
local v_u_779 = setmetatable({}, {
	["__mode"] = "k"
})
local function v_u_784(p_u_780, p781) -- name: onOtherCharacterAdded
	-- upvalues: (copy) v_u_779, (copy) v_u_778
	if not v_u_779[p781] then
		v_u_779[p781] = true
		local v782 = p781:FindFirstChild("HumanoidRootPart")
		if v782 and v782:IsA("BasePart") then
			v_u_778(p_u_780, v782)
		end
		p781.ChildAdded:Connect(function(p783)
			-- upvalues: (ref) v_u_778, (copy) p_u_780
			if p783.Name == "HumanoidRootPart" and p783:IsA("BasePart") then
				v_u_778(p_u_780, p783)
			end
		end)
	end
end
local function v_u_786(p_u_785) -- name: onOtherPlayerAdded
	-- upvalues: (copy) v_u_2, (copy) v_u_784, (copy) v_u_773
	if p_u_785 ~= v_u_2 then
		if p_u_785.Character then
			v_u_784(p_u_785, p_u_785.Character)
		end
		p_u_785:GetPropertyChangedSignal("Character"):Connect(function()
			-- upvalues: (copy) p_u_785, (ref) v_u_784
			if p_u_785.Character then
				v_u_784(p_u_785, p_u_785.Character)
			end
		end)
		p_u_785:GetAttributeChangedSignal("WaxStations"):Connect(v_u_773)
	end
end
local function v_u_788(_, p787) -- name: markStacked
	-- upvalues: (copy) v_u_30
	p787.isStacked = true
	if p787.editableMesh then
		p787.editableMesh:Destroy()
		p787.editableMesh = nil
		if p787.waxData and p787.waxData.editableMesh then
			p787.waxData.editableMesh:Destroy()
			p787.waxData.editableMesh = nil
		end
	end
	if p787.mesh and (p787.mesh.Parent and v_u_30.EditableMeshesAvailable) then
		p787.mesh:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalMesh)
		p787.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.meshSize
	end
	if p787.waxData.mesh and (p787.waxData.mesh.Parent and v_u_30.EditableMeshesAvailable) then
		p787.waxData.mesh:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalWaxMesh)
		p787.waxData.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.waxMeshSize
		p787.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
	end
end
local function v_u_791(p789) -- name: revealIndexEntry
	-- upvalues: (copy) v_u_3, (copy) v_u_12
	local v790 = v_u_3:WaitForChild("MainGui"):WaitForChild("SquishyIndexGui"):WaitForChild("ScrollingFrame"):WaitForChild(p789)
	v790:WaitForChild("ViewportFrame").ImageColor3 = Color3.new(1, 1, 1)
	v790:WaitForChild("NameLabel").Text = v_u_12[p789].displayName
	v790:WaitForChild("IncomeLabel").Visible = true
end
local function v_u_800(p792)
	-- upvalues: (copy) v_u_12, (copy) v_u_791, (copy) v_u_29, (copy) v_u_788
	local v793 = table.clone(p792)
	local v794 = os.clock()
	local v795 = {}
	for _, v796 in p792 do
		if v795[v796.Name] or not v_u_12[v796.Name] then
			continue
		end
		v795[v796.Name] = true
		task.spawn(v_u_791, v796.Name)
	end
	while #v793 > 0 and os.clock() - v794 < 60 do
		for v797 = #v793, 1, -1 do
			local v798 = v793[v797]
			local v799 = v_u_29[v798]
			if not v799 and v798.Parent then
				continue
			end
			table.remove(v793, v797)
			if not v799 then
				continue
			end
			v_u_788(v798, v799)
		end
		if #v793 <= 0 then
			break
		end
		task.wait(0.5)
	end
end
function v_u_30.init(_) -- name: init
	-- upvalues: (copy) v_u_5, (copy) v_u_565, (copy) v_u_30, (copy) v_u_17, (copy) v_u_2, (copy) v_u_590, (copy) v_u_8, (copy) v_u_650, (copy) v_u_761, (ref) v_u_800, (copy) v_u_3, (copy) v_u_29, (copy) v_u_12, (copy) v_u_765, (copy) v_u_9, (copy) v_u_1, (copy) v_u_786, (copy) v_u_773
	v_u_5.RenderStepped:Connect(v_u_565)
	require(script:WaitForChild("Visiting")).start(v_u_30, function()
		-- upvalues: (ref) v_u_17
		return v_u_17.PlotModel
	end)
	if v_u_2.Character then
		task.spawn(v_u_590, v_u_2.Character)
	end
	v_u_2.CharacterAdded:Connect(v_u_590)
	v_u_8:WaitForChild("CountSquishyStack").OnClientEvent:Connect(v_u_650)
	v_u_8:WaitForChild("SquishyRollAnimation").OnClientEvent:Connect(v_u_761)
	v_u_8:WaitForChild("InitSquishy").OnClientEvent:Connect(function(p801, p802)
		-- upvalues: (ref) v_u_30
		v_u_30:initSquishyMesh(p801, p802)
	end)
	v_u_8:WaitForChild("UpdateSquishyStack").OnClientEvent:Connect(function(p803, p_u_804, p805)
		-- upvalues: (ref) v_u_30, (ref) v_u_800, (ref) v_u_3, (ref) v_u_29, (ref) v_u_12
		v_u_30.SquishyStack = p803
		if p805 then
			task.spawn(v_u_800, p803)
		end
		local v806 = v_u_3:FindFirstChild("MainGui")
		if v806 then
			v806 = v806:FindFirstChild("TeleportGui")
		end
		if v806 then
			v806 = v806:FindFirstChild("StackButton")
		end
		if v806 then
			if #v_u_30.SquishyStack >= 3 then
				v806.Visible = true
			else
				v806.Visible = false
			end
		end
		if p_u_804 then
			repeat
				task.wait(0.5)
				local v807 = v_u_29[p_u_804]
			until v807
			v807.isStacked = true
			if v807.editableMesh then
				v807.editableMesh:Destroy()
				v807.editableMesh = nil
				if v807.waxData and v807.waxData.editableMesh then
					v807.waxData.editableMesh:Destroy()
					v807.waxData.editableMesh = nil
				end
			end
			if v807.mesh and (v807.mesh.Parent and v_u_30.EditableMeshesAvailable) then
				v807.mesh:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalMesh)
				v807.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.meshSize
			end
			if v807.waxData.mesh and (v807.waxData.mesh.Parent and v_u_30.EditableMeshesAvailable) then
				v807.waxData.mesh:ApplyMesh(v_u_30.PreloadedMeshes.ButterSquishy.originalWaxMesh)
				v807.waxData.mesh.Size = v_u_30.PreloadedMeshes.ButterSquishy.waxMeshSize
				v807.waxData.solidMesh.Size = Vector3.new(0, 0, 0)
			end
			task.spawn(function()
				-- upvalues: (ref) v_u_3, (copy) p_u_804, (ref) v_u_12
				local v808 = v_u_3:WaitForChild("MainGui"):WaitForChild("SquishyIndexGui"):WaitForChild("ScrollingFrame"):WaitForChild(p_u_804.Name)
				v808:WaitForChild("ViewportFrame").ImageColor3 = Color3.new(1, 1, 1)
				v808:WaitForChild("NameLabel").Text = v_u_12[p_u_804.Name].displayName
				v808:WaitForChild("IncomeLabel").Visible = true
			end)
		end
	end)
	v_u_2:WaitForChild("MoneyValue").Changed:Connect(function(_)
		-- upvalues: (ref) v_u_17, (ref) v_u_765
		local v809 = v_u_17.PlotModel:WaitForChild("RolledSquishy"):FindFirstChildWhichIsA("Model")
		if v809 then
			v_u_765(v809)
		end
	end)
	task.spawn(function()
		-- upvalues: (ref) v_u_17, (ref) v_u_765, (ref) v_u_9, (ref) v_u_30
		while not v_u_17.PlotModel do
			task.wait()
		end
		v_u_17.PlotModel:WaitForChild("RolledSquishy").ChildAdded:Connect(v_u_765)
		for _, v810 in { "LimitedSquishyPlaceHolder" } do
			local v811 = v_u_17.PlotModel:WaitForChild(v810)
			local v812 = v_u_9.LimitedSquishy[v811:GetAttribute("LimitedSquishy")]:Clone()
			v812:PivotTo(v811.CFrame)
			v812.Mesh.CanCollide = true
			v812.Parent = v811
			v_u_30:initSquishyMesh(v812)
		end
	end)
	for _, v_u_813 in v_u_1:GetChildren() do
		task.spawn(function()
			-- upvalues: (ref) v_u_786, (copy) v_u_813
			v_u_786(v_u_813)
		end)
	end
	v_u_1.PlayerAdded:Connect(v_u_786)
	v_u_2:GetAttributeChangedSignal("SquishyEquipped"):Connect(v_u_773)
	v_u_2:GetAttributeChangedSignal("AtOwnLever"):Connect(v_u_773)
end
return v_u_30