local v_u_1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v3 = game:GetService("RunService")
local v4 = v2:WaitForChild("Modules")
local v_u_5 = require(v4:WaitForChild("PetAnimations"))
local v_u_6 = require(v4:WaitForChild("PetInfo"))
local v7 = {}
local v_u_8 = {}
local v_u_9 = {}
local function v_u_37(p10) -- name: decode
	local v11 = {
		["length"] = p10.length,
		["times"] = {},
		["poses"] = {}
	}
	local v12 = #p10.bones
	local v13 = {}
	for v14, v15 in p10.moving do
		v13[v15] = v14
	end
	for _, v16 in p10.bones do
		v11.poses[v16] = {}
	end
	for _, v17 in p10.frames do
		local v18 = v11.times
		local v19 = v17[1]
		table.insert(v18, v19)
		local v20 = v17[2]
		for v21, v22 in p10.bones do
			local v23 = (v21 - 1) * 3
			local v24 = v20[v23 + 1]
			local v25 = v20[v23 + 2]
			local v26 = v20[v23 + 3]
			local v27 = 1 - v24 * v24 - v25 * v25 - v26 * v26
			local v28 = math.max(0, v27)
			local v29 = math.sqrt(v28)
			local v30 = v13[v22]
			local v31, v32, v33
			if v30 then
				local v34 = v12 * 3 + (v30 - 1) * 3
				v31 = v20[v34 + 1]
				v32 = v20[v34 + 2]
				v33 = v20[v34 + 3]
			else
				v31 = 0
				v32 = 0
				v33 = 0
			end
			local v35 = v11.poses[v22]
			local v36 = CFrame.new
			table.insert(v35, v36(v31, v32, v33, v24, v25, v26, v29))
		end
	end
	return v11
end
local function v_u_48(p38, p39, p40) -- name: sample
	local v41 = p38.poses[p39]
	if not v41 then
		return nil
	end
	local v42 = p38.times
	local v43 = #v42
	local v44 = p40 % p38.length
	local v45 = 1
	while v45 < v43 and v42[v45 + 1] <= v44 do
		v45 = v45 + 1
	end
	if v43 <= v45 then
		return v41[v43]
	end
	local v46 = v42[v45 + 1] - v42[v45]
	local v47 = v46 <= 0 and 0 or (v44 - v42[v45]) / v46
	return v41[v45]:Lerp(v41[v45 + 1], v47)
end
function v7.attach(p49, p50) -- name: attach
	-- upvalues: (copy) v_u_6, (copy) v_u_8, (copy) v_u_37, (copy) v_u_5, (copy) v_u_9
	local v51 = v_u_6.Rigs[p50 or p49.Name] or "FourLegs"
	local v52 = v_u_6.StillBones[p50 or p49.Name]
	local v53 = {}
	for _, v54 in p49:GetDescendants() do
		if not v54:IsA("Bone") or v52 and table.find(v52, v54.Name) then
			continue
		end
		v53[v54.Name] = v54
	end
	local v55 = {}
	for _, v56 in p49:GetChildren() do
		local v57 = v56:GetAttribute("FollowBone")
		local v58
		if typeof(v57) == "string" then
			v58 = v53[v57]
		else
			v58 = false
		end
		if not (v56:IsA("BasePart") and v58) then
			continue
		end
		local v59 = {
			["part"] = v56,
			["bone"] = v58,
			["offset"] = v58.TransformedWorldCFrame:ToObjectSpace(v56.CFrame)
		}
		table.insert(v55, v59)
	end
	local v60 = {
		["model"] = nil,
		["bones"] = nil,
		["followers"] = nil,
		["idle"] = nil,
		["walk"] = nil,
		["scale"] = nil,
		["clock"] = nil,
		["blend"] = 0,
		["walking"] = false,
		["rate"] = 1,
		["range"] = nil,
		["model"] = p49,
		["bones"] = v53,
		["followers"] = v55
	}
	local v61 = ("%*_Idle"):format(v51)
	local v62 = v_u_8[v61]
	if not v62 then
		v62 = v_u_37(v_u_5[v61])
		v_u_8[v61] = v62
	end
	v60.idle = v62
	local v63 = ("%*_Walk"):format(v51)
	local v64 = v_u_8[v63]
	if not v64 then
		v64 = v_u_37(v_u_5[v63])
		v_u_8[v63] = v64
	end
	v60.walk = v64
	v60.scale = p49:GetScale()
	v60.clock = math.random() * 3
	v_u_9[p49] = v60
	return v60
end
function v7.setWalking(p65, p66, p67) -- name: setWalking
	p65.walking = p66
	local v68
	if p66 and p67 then
		local v69 = p67 / 4.5
		v68 = math.clamp(v69, 0.7, 2.4)
	else
		v68 = 1
	end
	p65.rate = v68
end
function v7.detach(p70) -- name: detach
	-- upvalues: (copy) v_u_9
	v_u_9[p70] = nil
end
local function v_u_84(p71, p72) -- name: update
	-- upvalues: (copy) v_u_48
	local v73 = p71.walking and 1 or 0
	local v74 = p71.blend
	local v75 = v73 - p71.blend
	local v76 = -p72 * 6
	local v77 = p72 * 6
	p71.blend = v74 + math.clamp(v75, v76, v77)
	p71.clock = p71.clock + p72 * (not p71.walking and 1 or p71.rate)
	local v78 = p71.blend
	local v79 = p71.scale
	for v80, v81 in p71.bones do
		local v82
		if v78 <= 0.001 then
			v82 = v_u_48(p71.idle, v80, p71.clock)
		elseif v78 >= 0.999 then
			v82 = v_u_48(p71.walk, v80, p71.clock)
		else
			v82 = (v_u_48(p71.idle, v80, p71.clock) or CFrame.identity):Lerp(v_u_48(p71.walk, v80, p71.clock) or CFrame.identity, v78)
		end
		if not v82 then
			continue
		end
		v81.Transform = v82 - v82.Position + v82.Position * v79
	end
	for _, v83 in p71.followers do
		v83.part.CFrame = v83.bone.TransformedWorldCFrame * v83.offset
	end
end
local v_u_85 = false
local v_u_86 = 0
v3.PreRender:Connect(function(p87)
	-- upvalues: (copy) v_u_1, (ref) v_u_85, (ref) v_u_86, (copy) v_u_9, (copy) v_u_84
	local v88 = workspace.CurrentCamera
	local v89 = not v88 and Vector3.new(0, 0, 0) or v88.CFrame.Position
	local v90 = v_u_1.LocalPlayer:GetAttribute("GraphicsLow") == true
	local v91 = v90 and 60 or 140
	if v90 then
		v_u_85 = not v_u_85
		v_u_86 = v_u_86 + p87
		if v_u_85 then
			return
		end
		p87 = v_u_86
	end
	v_u_86 = 0
	for v92, v93 in v_u_9 do
		if v92.Parent then
			if (v92:GetPivot().Position - v89).Magnitude > (v93.range or v91) then
				continue
			end
			v_u_84(v93, p87)
		else
			v_u_9[v92] = nil
		end
	end
end)
return v7