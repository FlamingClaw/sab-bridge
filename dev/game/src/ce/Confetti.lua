local v_u_1 = game:GetService("RunService")
local v2 = {}
local v_u_3 = {}
v_u_3.__index = v_u_3
local v_u_4 = Random.new()
local v_u_5 = {
	Color3.fromRGB(255, 80, 255),
	Color3.fromRGB(80, 203, 255),
	Color3.fromRGB(112, 255, 80),
	Color3.fromRGB(255, 80, 83),
	Color3.fromRGB(255, 220, 80)
}
local function v_u_12(p6) -- name: getRootSize
	if p6:IsA("GuiObject") then
		local v7 = Vector2.new
		local v8 = p6.AbsoluteSize.X
		local v9 = math.max(v8, 1)
		local v10 = p6.AbsoluteSize.Y
		return v7(v9, (math.max(v10, 1)))
	else
		local v11 = workspace.CurrentCamera
		if v11 then
			return v11.ViewportSize
		else
			return Vector2.new(1920, 1080)
		end
	end
end
local function v_u_20(p13, p14) -- name: createPiece
	-- upvalues: (copy) v_u_12, (copy) v_u_4
	local v15 = v_u_12(p13)
	local v16 = v_u_4:NextNumber(p14.MinWidth, p14.MaxWidth) / v15.X
	local v17 = v_u_4:NextNumber(p14.MinHeight, p14.MaxHeight) / v15.Y
	local v18 = Vector2.new(v_u_4:NextNumber(), -0.05)
	local v19 = Instance.new("Frame")
	v19.Name = "ConfettiPiece"
	v19.AnchorPoint = Vector2.new(0.5, 0.5)
	v19.BackgroundColor3 = p14.Colors[v_u_4:NextInteger(1, #p14.Colors)]
	v19.BorderSizePixel = 0
	v19.Position = UDim2.fromScale(v18.X, v18.Y)
	v19.Size = UDim2.fromScale(v16, v17)
	v19.Parent = p13
	return {
		["Frame"] = v19,
		["BaseWidth"] = v16,
		["BaseHeight"] = v17,
		["Rotation"] = v_u_4:NextNumber(0, 360),
		["RotationSpeed"] = v_u_4:NextNumber(-720, 720),
		["Position"] = v18,
		["Velocity"] = Vector2.new(v_u_4:NextNumber(-p14.HorizontalRange, p14.HorizontalRange) / v15.X, v_u_4:NextNumber(p14.MinSpeed, p14.MaxSpeed) * 60 / v15.Y),
		["Gravity"] = 54 / v15.Y,
		["MinScale"] = v_u_4:NextNumber(0.14, 0.26),
		["SwayAmplitude"] = v_u_4:NextNumber(10, 50) / v15.X,
		["SwayFrequency"] = v_u_4:NextNumber(1, 3),
		["SwayOffset"] = v_u_4:NextNumber(0, 6.283185307179586),
		["SwayTime"] = v_u_4:NextNumber(0, 2)
	}
end
function v_u_3._update(p21, p22) -- name: _update
	for v23 = #p21.Pieces, 1, -1 do
		local v24 = p21.Pieces[v23]
		v24.Velocity = v24.Velocity + Vector2.new(0, v24.Gravity * p22)
		v24.SwayTime = v24.SwayTime + p22
		local v25 = v24.SwayAmplitude
		local v26 = v24.SwayFrequency * v24.SwayTime + v24.SwayOffset
		local v27 = v25 * math.sin(v26)
		v24.Position = v24.Position + Vector2.new(v24.Velocity.X + v27, v24.Velocity.Y) * p22
		v24.Rotation = (v24.Rotation + v24.RotationSpeed * p22) % 360
		local v28 = v24.MinScale
		local v29 = 1 - v24.MinScale
		local v30 = v24.Rotation
		local v31 = math.rad(v30)
		local v32 = math.cos(v31)
		local v33 = v28 + v29 * math.abs(v32)
		v24.Frame.Position = UDim2.fromScale(v24.Position.X, v24.Position.Y)
		v24.Frame.Rotation = v24.Rotation
		v24.Frame.Size = UDim2.fromScale(v24.BaseWidth * v33, v24.BaseHeight)
		if v24.Position.Y <= 1.08 then
			continue
		end
		v24.Frame:Destroy()
		table.remove(p21.Pieces, v23)
	end
	if #p21.Pieces == 0 then
		p21:Destroy()
	end
end
function v_u_3.Destroy(p34) -- name: Destroy
	if not p34.Destroyed then
		p34.Destroyed = true
		if p34.Connection then
			p34.Connection:Disconnect()
			p34.Connection = nil
		end
		for _, v35 in p34.Pieces do
			v35.Frame:Destroy()
		end
		table.clear(p34.Pieces)
	end
end
function v2.Play(p36) -- name: Play
	-- upvalues: (copy) v_u_1, (copy) v_u_5, (copy) v_u_3, (copy) v_u_20
	local v37 = v_u_1:IsClient()
	assert(v37, "ClientEffects.Confetti can only run on the client")
	local v38 = typeof(p36) == "table"
	assert(v38, "Confetti.Play expects a config table")
	local v39 = p36.Root or p36.GUI
	local v40
	if v39 then
		v40 = v39:IsA("Instance")
	else
		v40 = v39
	end
	assert(v40, "Confetti.Play requires Root")
	local v41 = {
		["Count"] = p36.Count or 200,
		["HorizontalRange"] = p36.HorizontalRange or 100,
		["MinWidth"] = p36.MinWidth or 15,
		["MaxWidth"] = p36.MaxWidth or 30,
		["MinHeight"] = p36.MinHeight or 8,
		["MaxHeight"] = p36.MaxHeight or 15,
		["MinSpeed"] = p36.MinSpeed or 0.5,
		["MaxSpeed"] = p36.MaxSpeed or 25,
		["Colors"] = p36.Colors or v_u_5
	}
	local v42 = #v41.Colors > 0
	assert(v42, "Confetti.Play requires at least one color")
	local v43 = v_u_3
	local v_u_44 = setmetatable({
		["Pieces"] = nil,
		["Connection"] = nil,
		["Destroyed"] = false,
		["Pieces"] = {}
	}, v43)
	for _ = 1, v41.Count do
		local v45 = v_u_44.Pieces
		local v46 = v_u_20(v39, v41)
		table.insert(v45, v46)
	end
	v_u_44.Connection = v_u_1.RenderStepped:Connect(function(p47)
		-- upvalues: (copy) v_u_44
		v_u_44:_update(p47)
	end)
	return v_u_44
end
return v2