local v_u_1 = game:GetService("RunService")
local v_u_2 = game:GetService("TweenService")
local v_u_3 = require(script.Popup)
local v4 = {}
local v_u_5 = Vector2.new(36, 36)
local v_u_6 = TweenInfo.new(0.09, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local v_u_7 = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local v_u_8 = Random.new()
local v_u_9 = 0
local v_u_10 = setmetatable({}, {
	["__mode"] = "k"
})
local function v_u_19(p11) -- name: getRootBounds
	if p11:IsA("GuiObject") then
		local v12 = p11.AbsolutePosition
		local v13 = Vector2.new
		local v14 = p11.AbsoluteSize.X
		local v15 = math.max(v14, 1)
		local v16 = p11.AbsoluteSize.Y
		return v12, v13(v15, (math.max(v16, 1)))
	else
		local v17 = workspace.CurrentCamera
		local v18 = Vector2.zero
		if v17 then
			return v18, v17.ViewportSize
		else
			return v18, Vector2.new(1920, 1080)
		end
	end
end
local function v_u_26(p_u_20) -- name: pulseTarget
	-- upvalues: (copy) v_u_10, (copy) v_u_2, (copy) v_u_6, (copy) v_u_7
	local v_u_21 = p_u_20:FindFirstChildOfClass("UIScale")
	if v_u_21 then
		local v22 = v_u_10[p_u_20]
		if v22 then
			v22:Cancel()
		end
		local v23 = v_u_21.Scale
		v_u_21.Scale = math.max(v23, 1)
		local v24 = v_u_2:Create(v_u_21, v_u_6, {
			["Scale"] = 1.18
		})
		v_u_10[p_u_20] = v24
		v24:Play()
		v24.Completed:Once(function()
			-- upvalues: (ref) v_u_2, (copy) v_u_21, (ref) v_u_7, (ref) v_u_10, (copy) p_u_20
			local v25 = v_u_2:Create(v_u_21, v_u_7, {
				["Scale"] = 1
			})
			v_u_10[p_u_20] = v25
			v25:Play()
		end)
	end
end
local function v_u_32(p27, p28) -- name: playOneShot
	-- upvalues: (copy) v_u_8
	if p27 then
		local v_u_29 = p27:Clone()
		v_u_29.PlaybackSpeed = v_u_29.PlaybackSpeed * v_u_8:NextNumber(0.96, 1.06)
		v_u_29.Parent = p28
		v_u_29:Play()
		v_u_29.Ended:Once(function()
			-- upvalues: (copy) v_u_29
			v_u_29:Destroy()
		end)
		local v30 = task.delay
		local v31 = v_u_29.TimeLength
		v30(math.max(v31, 1) + 0.25, function()
			-- upvalues: (copy) v_u_29
			if v_u_29.Parent then
				v_u_29:Destroy()
			end
		end)
	end
end
local function v_u_66(p33, p_u_34, p_u_35) -- name: animateIcon
	-- upvalues: (copy) v_u_8, (copy) v_u_19, (copy) v_u_5, (copy) v_u_1, (ref) v_u_9, (copy) v_u_2, (copy) v_u_26
	local v_u_36 = p33.Root
	local v_u_37 = p33.TargetIcon
	local v_u_38 = (p_u_34 + p_u_35) * 0.5 + Vector2.new(v_u_8:NextNumber(-90, 90), -170 - v_u_8:NextNumber(0, 80))
	local v_u_39 = v_u_37:Clone()
	v_u_39.Name = "StatGainBurstIcon"
	v_u_39.Image = p33.BurstImage or v_u_37.Image
	v_u_39.ImageColor3 = p33.BurstColor or v_u_37.ImageColor3
	v_u_39.AnchorPoint = Vector2.new(0.5, 0.5)
	local _, v40 = v_u_19(v_u_36)
	v_u_39.Position = UDim2.fromScale(p_u_34.X / v40.X, p_u_34.Y / v40.Y)
	local v41 = v_u_5
	local _, v42 = v_u_19(v_u_36)
	v_u_39.Size = UDim2.fromScale(v41.X / v42.X, v41.Y / v42.Y)
	v_u_39.BackgroundTransparency = 1
	v_u_39.ImageTransparency = 0
	local v43 = v_u_37.ZIndex + 20
	v_u_39.ZIndex = math.max(v43, 50)
	v_u_39.Parent = v_u_36
	local v_u_44 = v_u_8:NextNumber(-25, 25)
	local v_u_45 = v_u_8:NextNumber(-10, 10)
	local v_u_46 = os.clock()
	local v_u_47 = nil
	v_u_47 = v_u_1.RenderStepped:Connect(function()
		-- upvalues: (copy) v_u_39, (ref) v_u_47, (ref) v_u_9, (copy) v_u_46, (ref) v_u_2, (copy) v_u_36, (copy) p_u_34, (copy) v_u_38, (copy) p_u_35, (ref) v_u_19, (copy) v_u_44, (copy) v_u_45, (ref) v_u_5, (ref) v_u_26, (copy) v_u_37
		if v_u_39.Parent then
			local v48 = (os.clock() - v_u_46) / 0.72
			local v49 = math.clamp(v48, 0, 1)
			local v50 = v_u_2:GetValue(v49, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut)
			local v51 = v_u_39
			local v52 = v_u_36
			local v53 = v_u_38
			local v54 = p_u_35
			local v55 = p_u_34:Lerp(v53, v50):Lerp(v53:Lerp(v54, v50), v50)
			local _, v56 = v_u_19(v52)
			v51.Position = UDim2.fromScale(v55.X / v56.X, v55.Y / v56.Y)
			local v57 = v_u_44
			v_u_39.Rotation = v57 + (v_u_45 - v57) * v50
			v_u_39.ImageTransparency = v49 <= 0.82 and 0 or (v49 - 0.82) / 0.18 * 1 + 0
			local v58 = v_u_39
			local v59 = v_u_36
			local v60 = v_u_5
			local v61 = v49 - 0.7
			local v62 = v60 * (math.max(v61, 0) / 0.3 * -0.55 + 1)
			local _, v63 = v_u_19(v59)
			v58.Size = UDim2.fromScale(v62.X / v63.X, v62.Y / v63.Y)
			if v49 >= 1 then
				v_u_47:Disconnect()
				v_u_39:Destroy()
				local v64 = v_u_9 - 1
				v_u_9 = math.max(v64, 0)
				v_u_26(v_u_37)
			end
		else
			v_u_47:Disconnect()
			local v65 = v_u_9 - 1
			v_u_9 = math.max(v65, 0)
		end
	end)
end
function v4.Play(p_u_67) -- name: Play
	-- upvalues: (copy) v_u_32, (copy) v_u_3, (ref) v_u_9, (copy) v_u_19, (copy) v_u_8, (copy) v_u_66
	local v68 = p_u_67.Amount or 0
	local v69 = math.floor(v68)
	local v70 = math.max(0, v69)
	if v70 <= 0 or not (p_u_67.Root.Parent and p_u_67.TargetIcon.Parent) then
		return
	else
		v_u_32(p_u_67.Sound, p_u_67.Root)
		v_u_3.Play(p_u_67.Root, v70, p_u_67.PopupFormatter, p_u_67.PopupColor)
		local v71 = math.max(v70, 0) + 1
		local v72 = math.log(v71) / 2.302585092994046 * 3 * 1.35
		local v73 = math.ceil(v72)
		local v74 = math.clamp(v73, 3, 60)
		local v75 = 72 - v_u_9
		local v76 = math.min(v74, v75)
		if v76 > 0 then
			local v77, v78 = v_u_19(p_u_67.Root)
			local v_u_79 = p_u_67.TargetIcon.AbsolutePosition + p_u_67.TargetIcon.AbsoluteSize * 0.5 - v77
			local v_u_80 = Vector2.new(v78.X * 0.5, v78.Y * 0.82)
			for v81 = 1, v76 do
				v_u_9 = v_u_9 + 1
				task.delay((v81 - 1) * 0.018, function()
					-- upvalues: (copy) p_u_67, (ref) v_u_9, (copy) v_u_80, (ref) v_u_8, (ref) v_u_66, (copy) v_u_79
					if p_u_67.Root.Parent and p_u_67.TargetIcon.Parent then
						v_u_66(p_u_67, v_u_80 + Vector2.new(v_u_8:NextNumber(-72, 72), v_u_8:NextNumber(-18, 34)), v_u_79)
					else
						local v82 = v_u_9 - 1
						v_u_9 = math.max(v82, 0)
					end
				end)
			end
		end
	end
end
return v4