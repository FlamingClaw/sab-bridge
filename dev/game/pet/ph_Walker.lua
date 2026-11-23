local v_u_1 = game:GetService("Players")
local v2 = game:GetService("RunService")
local v_u_3 = require(script.Parent:WaitForChild("Animator"))
local v_u_4 = {}
v_u_4.__index = v_u_4
local v_u_5 = {}
local v_u_6 = {}
local v_u_7 = RaycastParams.new()
v_u_7.FilterType = Enum.RaycastFilterType.Exclude
v_u_7.RespectCanCollide = true
local v_u_8 = 0
local function v_u_18() -- name: refreshFilter
	-- upvalues: (copy) v_u_1, (copy) v_u_7
	local v9 = {}
	local v10 = workspace:FindFirstChild("PetModels")
	if v10 then
		table.insert(v9, v10)
	end
	local v11 = workspace:FindFirstChild("PetFx")
	if v11 then
		table.insert(v9, v11)
	end
	for _, v12 in v_u_1:GetPlayers() do
		if not v12.Character then
			continue
		end
		local v13 = v12.Character
		table.insert(v9, v13)
	end
	local v14 = workspace:FindFirstChild("Plots")
	if v14 then
		for _, v15 in v14:GetChildren() do
			for _, v16 in {
				"SquishyStack",
				"RolledSquishy",
				"SquishyEquipped",
				"SquishyShadows"
			} do
				local v17 = v15:FindFirstChild(v16)
				if not v17 then
					continue
				end
				table.insert(v9, v17)
			end
		end
	end
	v_u_7.FilterDescendantsInstances = v9
end
function v_u_4.groundAt(p19) -- name: groundAt
	-- upvalues: (copy) v_u_7
	local v20 = workspace:Raycast(p19 + Vector3.new(0, 12, 0), Vector3.new(0, -40, 0), v_u_7)
	if v20 then
		return v20.Position.Y
	else
		return p19.Y
	end
end
function v_u_4.new(p21, p22, p23) -- name: new
	-- upvalues: (copy) v_u_4, (copy) v_u_3, (copy) v_u_5
	local v24 = {
		["model"] = nil,
		["position"] = nil,
		["yaw"] = nil,
		["target"] = nil,
		["speed"] = 6,
		["phase"] = 0,
		["jumpUntil"] = 0,
		["jumpStart"] = 0,
		["jumpHeight"] = 0,
		["groundY"] = nil,
		["nextGround"] = 0,
		["onArrive"] = nil,
		["destroyed"] = false,
		["animation"] = nil,
		["pausedUntil"] = 0,
		["busy"] = false,
		["model"] = p21,
		["position"] = p22,
		["yaw"] = p23 or math.random() * 3.141592653589793 * 2,
		["groundY"] = v_u_4.groundAt(p22),
		["animation"] = v_u_3.attach(p21)
	}
	local v25 = v_u_4
	local v26 = setmetatable(v24, v25)
	v_u_5[v26] = true
	require(script.Parent:WaitForChild("Petting")).attach(v26)
	v26:render(0)
	return v26
end
function v_u_4.isPaused(p27) -- name: isPaused
	return os.clock() < p27.pausedUntil
end
function v_u_4.walkTo(p28, p29, p30, p31) -- name: walkTo
	-- upvalues: (copy) v_u_3
	p28.target = p29
	p28.speed = p30 or 6
	p28.onArrive = p31
	v_u_3.setWalking(p28.animation, true, p28.speed)
end
function v_u_4.stop(p32) -- name: stop
	-- upvalues: (copy) v_u_3
	p32.target = nil
	p32.onArrive = nil
	v_u_3.setWalking(p32.animation, false)
end
function v_u_4.isWalking(p33) -- name: isWalking
	return p33.target ~= nil
end
function v_u_4.jump(p34, p35, p36) -- name: jump
	local v37 = os.clock()
	p34.jumpStart = v37
	p34.jumpUntil = v37 + (p36 or 0.4)
	p34.jumpHeight = p35 or 1.6
end
function v_u_4.face(p38, p39) -- name: face
	local v40 = p39 - p38.position
	if v40.Magnitude > 0.05 then
		local v41 = -v40.X
		local v42 = -v40.Z
		p38.yaw = math.atan2(v41, v42)
	end
end
function v_u_4.teleport(p43, p44) -- name: teleport
	-- upvalues: (copy) v_u_4
	p43.position = p44
	p43.groundY = v_u_4.groundAt(p44)
end
function v_u_4.render(p45, p46) -- name: render
	local v47 = p45.position.X
	local v48 = p45.groundY + p46
	local v49 = p45.position.Z
	local v50 = Vector3.new(v47, v48, v49)
	p45.model:PivotTo(CFrame.new(v50) * CFrame.Angles(0, p45.yaw, 0))
end
function v_u_4.update(p51, p52, p53) -- name: update
	-- upvalues: (copy) v_u_3, (copy) v_u_4
	local v54 = 0
	if p51.target then
		local v55 = p51.target.X - p51.position.X
		local v56 = p51.target.Z - p51.position.Z
		local v57 = Vector3.new(v55, 0, v56)
		local v58 = v57.Magnitude
		local v59 = p51.speed * p52
		if v58 <= v59 or v58 < 0.05 then
			local v60 = p51.target.X
			local v61 = p51.position.Y
			local v62 = p51.target.Z
			p51.position = Vector3.new(v60, v61, v62)
			p51.target = nil
			v_u_3.setWalking(p51.animation, false)
			local v63 = p51.onArrive
			p51.onArrive = nil
			if v63 then
				task.spawn(v63)
			end
		else
			local v64 = v57.Unit
			p51.position = p51.position + v64 * v59
			local v65 = -v64.X
			local v66 = -v64.Z
			local v67 = (math.atan2(v65, v66) - p51.yaw + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
			local v68 = p51.yaw
			local v69 = p52 * 10
			p51.yaw = v68 + v67 * math.min(1, v69)
			p51.phase = p51.phase + v59 * 0.45 * 3.141592653589793
			local v70 = p51.phase
			local v71 = math.sin(v70)
			v54 = math.abs(v71) * 0.12
		end
		if p51.nextGround <= p53 then
			p51.nextGround = p53 + 0.12
			p51.groundY = v_u_4.groundAt(p51.position)
		end
	else
		p51.phase = 0
	end
	if p53 < p51.jumpUntil then
		local v72 = (p53 - p51.jumpStart) / (p51.jumpUntil - p51.jumpStart) * 3.141592653589793
		local v73 = math.sin(v72) * p51.jumpHeight
		v54 = math.max(v54, v73)
	end
	p51:render(v54)
end
function v_u_4.destroy(p74) -- name: destroy
	-- upvalues: (copy) v_u_5, (copy) v_u_6, (copy) v_u_3
	p74.destroyed = true
	v_u_5[p74] = nil
	v_u_6[p74] = nil
	v_u_3.detach(p74.model)
end
local v_u_75 = 0
v2.Heartbeat:Connect(function(p76)
	-- upvalues: (ref) v_u_8, (copy) v_u_18, (copy) v_u_1, (ref) v_u_75, (copy) v_u_5, (copy) v_u_6
	local v77 = os.clock()
	if v_u_8 <= v77 then
		v_u_8 = v77 + 2
		v_u_18()
	end
	local v78 = v_u_1.LocalPlayer:GetAttribute("GraphicsLow") == true
	local v79 = workspace.CurrentCamera.CFrame.Position
	v_u_75 = v_u_75 + 1
	for v80 in v_u_5 do
		if v80.model.Parent then
			local v81 = p76 + (v_u_6[v80] or 0)
			if v78 and (v_u_75 % 3 ~= 0 and (v80.position - v79).Magnitude > 120) then
				v_u_6[v80] = v81
			else
				v_u_6[v80] = nil
				v80:update(v81, v77)
			end
		else
			v_u_5[v80] = nil
			v_u_6[v80] = nil
		end
	end
end)
return v_u_4