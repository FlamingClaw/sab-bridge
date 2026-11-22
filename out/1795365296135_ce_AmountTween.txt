local v_u_1 = game:GetService("TweenService")
local v_u_2 = {}
v_u_2.__index = v_u_2
local v_u_3 = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local function v_u_8(p4) -- name: defaultFormatter
	local v5 = tonumber(p4) or 0
	local v6 = math.floor(v5)
	local v7 = math.max(0, v6)
	return tostring(v7)
end
function v_u_2.new(p9, p10, p11) -- name: new
	-- upvalues: (copy) v_u_2, (copy) v_u_8
	local v12 = v_u_2
	local v_u_13 = setmetatable({}, v12)
	v_u_13.Label = p9
	v_u_13.Formatter = p10 or v_u_8
	v_u_13.ValueObject = Instance.new("NumberValue")
	v_u_13.AnimationToken = 0
	v_u_13.ActiveTween = nil
	v_u_13.ValueConnection = v_u_13.ValueObject.Changed:Connect(function(p14)
		-- upvalues: (copy) v_u_13
		if v_u_13.Label.Parent then
			local v15 = v_u_13.Label
			local v16 = v_u_13.Formatter
			local v17 = tonumber(p14) or 0
			local v18 = math.floor(v17)
			v15.Text = v16((math.max(0, v18)))
		end
	end)
	v_u_13:Set(p11)
	return v_u_13
end
function v_u_2._cancelActiveTween(p19) -- name: _cancelActiveTween
	if p19.ActiveTween then
		p19.ActiveTween:Cancel()
		p19.ActiveTween = nil
	end
end
function v_u_2.Set(p20, p21) -- name: Set
	p20.AnimationToken = p20.AnimationToken + 1
	p20:_cancelActiveTween()
	local v22 = p20.ValueObject
	local v23 = tonumber(p21) or 0
	local v24 = math.floor(v23)
	v22.Value = math.max(0, v24)
	p20.Label.Text = p20.Formatter(p20.ValueObject.Value)
end
function v_u_2.TweenGain(p_u_25, p26, p27) -- name: TweenGain
	-- upvalues: (copy) v_u_1, (copy) v_u_3
	p_u_25.AnimationToken = p_u_25.AnimationToken + 1
	p_u_25:_cancelActiveTween()
	local v_u_28 = p_u_25.AnimationToken
	local v29 = tonumber(p26) or 0
	local v30 = math.floor(v29)
	local v31 = math.max(0, v30)
	local v32 = tonumber(p27) or 0
	local v33 = math.floor(v32)
	local v_u_34 = math.max(0, v33)
	p_u_25.ValueObject.Value = v31
	p_u_25.Label.Text = p_u_25.Formatter(v31)
	task.delay(0.5, function()
		-- upvalues: (copy) v_u_28, (copy) p_u_25, (ref) v_u_1, (ref) v_u_3, (copy) v_u_34
		if v_u_28 == p_u_25.AnimationToken and p_u_25.Label.Parent then
			local v35 = {
				["Value"] = v_u_34
			}
			p_u_25.ActiveTween = v_u_1:Create(p_u_25.ValueObject, v_u_3, v35)
			p_u_25.ActiveTween:Play()
			p_u_25.ActiveTween.Completed:Once(function()
				-- upvalues: (ref) v_u_28, (ref) p_u_25, (ref) v_u_34
				if v_u_28 == p_u_25.AnimationToken then
					p_u_25.ActiveTween = nil
					p_u_25.ValueObject.Value = v_u_34
					p_u_25.Label.Text = p_u_25.Formatter(v_u_34)
				end
			end)
		end
	end)
end
function v_u_2.TweenTo(p_u_36, p37) -- name: TweenTo
	-- upvalues: (copy) v_u_1, (copy) v_u_3
	p_u_36.AnimationToken = p_u_36.AnimationToken + 1
	p_u_36:_cancelActiveTween()
	local v_u_38 = p_u_36.AnimationToken
	local v39 = tonumber(p37) or 0
	local v40 = math.floor(v39)
	local v_u_41 = math.max(0, v40)
	p_u_36.ActiveTween = v_u_1:Create(p_u_36.ValueObject, v_u_3, {
		["Value"] = v_u_41
	})
	p_u_36.ActiveTween:Play()
	p_u_36.ActiveTween.Completed:Once(function()
		-- upvalues: (copy) v_u_38, (copy) p_u_36, (copy) v_u_41
		if v_u_38 == p_u_36.AnimationToken then
			p_u_36.ActiveTween = nil
			p_u_36.ValueObject.Value = v_u_41
			p_u_36.Label.Text = p_u_36.Formatter(v_u_41)
		end
	end)
end
function v_u_2.Destroy(p42) -- name: Destroy
	p42.AnimationToken = p42.AnimationToken + 1
	p42:_cancelActiveTween()
	p42.ValueConnection:Disconnect()
	p42.ValueObject:Destroy()
end
return v_u_2