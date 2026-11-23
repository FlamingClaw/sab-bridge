local v_u_1 = game:GetService("Players")
local v_u_2 = v_u_1.LocalPlayer
local v_u_3 = {}
local v_u_4 = false
local v_u_5 = false
local v_u_6 = {}
local v_u_7 = {}
local v_u_8 = {}
local v_u_9 = {}
function v_u_3.isHidden(p10) -- name: isHidden
	-- upvalues: (ref) v_u_4, (copy) v_u_2, (copy) v_u_8
	local v11 = v_u_4
	if v11 then
		if p10 == v_u_2 then
			v11 = false
		else
			v11 = v_u_8[p10.UserId] ~= true
		end
	end
	return v11
end
local function v_u_14(p12, p13) -- name: hide
	if p12:IsA("BasePart") then
		if p13[p12] == nil then
			p13[p12] = p12.LocalTransparencyModifier
		end
		p12.LocalTransparencyModifier = 1
		return
	elseif p12:IsA("Decal") or p12:IsA("Texture") then
		if p13[p12] == nil then
			p13[p12] = p12.Transparency
		end
		p12.Transparency = 1
		return
	elseif p12:IsA("Humanoid") then
		if p13[p12] == nil then
			p13[p12] = p12.DisplayDistanceType
		end
		p12.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		return
	elseif p12:IsA("ProximityPrompt") then
		if p13[p12] == nil then
			p13[p12] = p12.MaxActivationDistance
		end
		p12.MaxActivationDistance = 0
	elseif p12:IsA("BillboardGui") or (p12:IsA("SurfaceGui") or (p12:IsA("ParticleEmitter") or (p12:IsA("Trail") or (p12:IsA("Beam") or (p12:IsA("Light") or (p12:IsA("Fire") or (p12:IsA("Smoke") or (p12:IsA("Sparkles") or p12:IsA("Highlight"))))))))) then
		if p13[p12] == nil then
			p13[p12] = p12.Enabled
		end
		p12.Enabled = false
	end
end
local function v_u_17(p15, p16) -- name: show
	if p15:IsA("BasePart") then
		p15.LocalTransparencyModifier = p16
		return
	elseif p15:IsA("Decal") or p15:IsA("Texture") then
		p15.Transparency = p16
		return
	elseif p15:IsA("Humanoid") then
		p15.DisplayDistanceType = p16
		return
	elseif p15:IsA("ProximityPrompt") then
		p15.MaxActivationDistance = p16
	elseif p15.Enabled == false then
		p15.Enabled = p16
	end
end
local function v_u_24(p_u_18, p_u_19) -- name: watch
	-- upvalues: (copy) v_u_7, (copy) v_u_6, (copy) v_u_3, (copy) v_u_14
	if not v_u_7[p_u_19] then
		v_u_7[p_u_19] = true
		v_u_6[p_u_19] = {}
		p_u_19.DescendantAdded:Connect(function(p20)
			-- upvalues: (ref) v_u_6, (copy) p_u_19, (ref) v_u_3, (copy) p_u_18, (ref) v_u_14
			local v21 = v_u_6[p_u_19]
			if v21 and v_u_3.isHidden(p_u_18) then
				v_u_14(p20, v21)
			end
		end)
		p_u_19.Destroying:Connect(function()
			-- upvalues: (ref) v_u_7, (copy) p_u_19, (ref) v_u_6
			v_u_7[p_u_19] = nil
			v_u_6[p_u_19] = nil
		end)
		if v_u_3.isHidden(p_u_18) then
			local v22 = v_u_6[p_u_19]
			if not v22 then
				return
			end
			for _, v23 in p_u_19:GetDescendants() do
				v_u_14(v23, v22)
			end
		end
	end
end
local function v_u_37(p_u_25) -- name: track
	-- upvalues: (copy) v_u_2, (copy) v_u_8, (copy) v_u_9, (copy) v_u_6, (copy) v_u_17, (copy) v_u_24
	if p_u_25 ~= v_u_2 then
		local v_u_26 = p_u_25.UserId
		if v_u_8[v_u_26] == nil and not v_u_9[v_u_26] then
			v_u_9[v_u_26] = true
			task.spawn(function()
				-- upvalues: (ref) v_u_2, (copy) v_u_26, (ref) v_u_9, (ref) v_u_8, (copy) p_u_25, (ref) v_u_6, (ref) v_u_17
				local v27 = v_u_2.IsFriendsWith
				local v28 = v_u_2
				local v29 = v_u_26
				local v30, v31 = pcall(v27, v28, v29)
				v_u_9[v_u_26] = nil
				if v30 then
					v_u_8[v_u_26] = v31 == true
					local v32 = p_u_25.Character
					if v31 == true and v32 then
						local v33 = v_u_6[v32]
						if not v33 then
							return
						end
						for v34, v35 in v33 do
							v_u_17(v34, v35)
						end
						table.clear(v33)
					end
				else
					warn((("[HidePlayers] IsFriendsWith(%*) failed: %*"):format(v_u_26, v31)))
				end
			end)
		end
		p_u_25.CharacterAdded:Connect(function(p36)
			-- upvalues: (ref) v_u_24, (copy) p_u_25
			v_u_24(p_u_25, p36)
		end)
		if p_u_25.Character then
			v_u_24(p_u_25, p_u_25.Character)
		end
	end
end
function v_u_3.set(p38) -- name: set
	-- upvalues: (ref) v_u_5, (copy) v_u_1, (copy) v_u_37, (ref) v_u_4, (copy) v_u_2, (copy) v_u_8, (copy) v_u_9, (copy) v_u_6, (copy) v_u_17, (copy) v_u_24, (copy) v_u_3, (copy) v_u_14
	if not v_u_5 then
		v_u_5 = true
		v_u_1.PlayerAdded:Connect(v_u_37)
		for _, v39 in v_u_1:GetPlayers() do
			v_u_37(v39)
		end
	end
	if p38 == v_u_4 then
		return
	else
		v_u_4 = p38
		if p38 then
			for _, v_u_40 in v_u_1:GetPlayers() do
				local v41
				if v_u_40 == v_u_2 then
					v41 = false
				else
					v41 = v_u_40.Character
				end
				if not v41 then
					continue
				end
				local v_u_42 = v_u_40.UserId
				if v_u_8[v_u_42] == nil and not v_u_9[v_u_42] then
					v_u_9[v_u_42] = true
					task.spawn(function()
						-- upvalues: (ref) v_u_2, (copy) v_u_42, (ref) v_u_9, (ref) v_u_8, (copy) v_u_40, (ref) v_u_6, (ref) v_u_17
						local v43 = v_u_2.IsFriendsWith
						local v44 = v_u_2
						local v45 = v_u_42
						local v46, v47 = pcall(v43, v44, v45)
						v_u_9[v_u_42] = nil
						if v46 then
							v_u_8[v_u_42] = v47 == true
							local v48 = v_u_40.Character
							if v47 == true and v48 then
								local v49 = v_u_6[v48]
								if not v49 then
									return
								end
								for v50, v51 in v49 do
									v_u_17(v50, v51)
								end
								table.clear(v49)
							end
						else
							warn((("[HidePlayers] IsFriendsWith(%*) failed: %*"):format(v_u_42, v47)))
						end
					end)
				end
				v_u_24(v_u_40, v41)
				if not v_u_3.isHidden(v_u_40) then
					continue
				end
				local v52 = v_u_6[v41]
				if not v52 then
					continue
				end
				for _, v53 in v41:GetDescendants() do
					v_u_14(v53, v52)
				end
			end
		else
			for v54 in v_u_6 do
				local v55 = v_u_6[v54]
				if not v55 then
					continue
				end
				for v56, v57 in v55 do
					v_u_17(v56, v57)
				end
				table.clear(v55)
			end
			for _, v58 in v_u_1:GetPlayers() do
				local v59
				if v58 == v_u_2 then
					v59 = false
				else
					v59 = v58.Character
				end
				if not v59 then
					continue
				end
				for _, v60 in v59:GetDescendants() do
					if not v60:IsA("BasePart") or v60.LocalTransparencyModifier < 1 then
						continue
					end
					v60.LocalTransparencyModifier = 0
				end
			end
		end
	end
end
return v_u_3