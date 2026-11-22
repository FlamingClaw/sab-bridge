local v_u_1 = game:GetService("RunService")
local v_u_2 = game:GetService("TweenService")
local v3 = {}
local v_u_4 = script.PopupTemplate
local v_u_5 = Random.new()
local function v_u_11(p6, p7, p8, p9) -- name: setText
	for _, v10 in p6:GetDescendants() do
		if not v10:IsA("TextLabel") then
			continue
		end
		v10.Text = p8(p7)
		v10.TextColor3 = p9
	end
end
function v3.Play(p12, p13, p14, p15) -- name: Play
	-- upvalues: (copy) v_u_4, (copy) v_u_5, (copy) v_u_11, (copy) v_u_1, (copy) v_u_2
	local v16 = math.floor(p13 or 0)
	local v17 = math.max(0, v16)
	if v17 > 0 and p12.Parent then
		local v18 = v_u_4.Position
		local v19 = v_u_4.Size
		local v20 = v18.X.Scale
		local v21 = v20 + v_u_5:NextNumber(-0.28, 0.28)
		local v22 = math.clamp(v21, 0.16, 0.84)
		local v_u_23 = UDim2.fromScale(v20, v_u_5:NextNumber(0.72, 0.8))
		local v_u_24 = UDim2.fromScale(v20 + (v22 - v20) * 0.5, v_u_5:NextNumber(0.04, 0.09))
		local v_u_25 = UDim2.fromScale(v20 + (v22 - v20) * 0.7, v_u_5:NextNumber(0.78, 0.86))
		local v_u_26 = UDim2.fromScale(v20, 0.96)
		local v_u_27 = v_u_5:NextNumber(-4, 4)
		local v_u_28 = v_u_5:NextNumber(-6, 6)
		local v_u_29 = v_u_5:NextNumber(-8, 8)
		local v_u_30 = UDim2.fromScale(v19.X.Scale * 0.36, v19.Y.Scale * 0.36)
		local v_u_31 = UDim2.fromScale(v19.X.Scale * 1.05, v19.Y.Scale * 1.05)
		local v_u_32 = UDim2.fromScale(v19.X.Scale * 0.52, v19.Y.Scale * 0.52)
		local v_u_33 = UDim2.fromScale(v19.X.Scale * 0.08, v19.Y.Scale * 0.08)
		local v_u_34 = v_u_4:Clone()
		v_u_34.Name = "StatGainPopup"
		v_u_34.AnchorPoint = Vector2.new(0.5, 0.5)
		v_u_34.Visible = true
		v_u_34.GroupTransparency = 1
		v_u_34.Position = v_u_23
		v_u_34.Size = v_u_30
		v_u_34.Rotation = v_u_27
		v_u_34.Parent = p12
		v_u_11(v_u_34, v17, p14, p15)
		local v_u_35 = os.clock()
		local v_u_36 = nil
		v_u_36 = v_u_1.RenderStepped:Connect(function()
			-- upvalues: (copy) v_u_34, (ref) v_u_36, (copy) v_u_35, (copy) v_u_26, (copy) v_u_33, (copy) v_u_29, (ref) v_u_2, (copy) v_u_23, (copy) v_u_24, (copy) v_u_30, (copy) v_u_31, (copy) v_u_27, (copy) v_u_25, (copy) v_u_32, (copy) v_u_28
			if v_u_34.Parent then
				local v37 = (os.clock() - v_u_35) / 1.18
				local v38 = math.clamp(v37, 0, 1)
				local v39, v40, v41, v42
				if v38 <= 0.32 then
					local v43 = v38 / 0.32
					local v44 = Enum.EasingStyle.Quart
					local v45 = Enum.EasingDirection.Out
					local v46 = v_u_2:GetValue(math.clamp(v43, 0, 1), v44, v45)
					local v47 = v_u_23
					local v48 = v_u_24
					local v49 = UDim2.fromScale
					local v50 = v47.X.Scale
					local v51 = v50 + (v48.X.Scale - v50) * v46
					local v52 = v47.Y.Scale
					v39 = v49(v51, v52 + (v48.Y.Scale - v52) * v46)
					local v53 = v_u_30
					local v54 = v_u_31
					local v55 = UDim2.fromScale
					local v56 = v53.X.Scale
					local v57 = v56 + (v54.X.Scale - v56) * v46
					local v58 = v53.Y.Scale
					v40 = v55(v57, v58 + (v54.Y.Scale - v58) * v46)
					local v59 = v_u_27
					v41 = v59 + (0 - v59) * v46
					v42 = v46 * -1 + 1
				elseif v38 <= 0.66 then
					local v60 = (v38 - 0.32) / 0.34
					local v61 = Enum.EasingStyle.Sine
					local v62 = Enum.EasingDirection.InOut
					local v63 = v_u_2:GetValue(math.clamp(v60, 0, 1), v61, v62)
					local v64 = (v38 - 0.36) / 0.30000000000000004
					local v65 = math.max(v64, 0)
					local v66 = Enum.EasingStyle.Quad
					local v67 = Enum.EasingDirection.Out
					local v68 = v_u_2:GetValue(math.clamp(v65, 0, 1), v66, v67)
					local v69 = v_u_24
					local v70 = v_u_25
					local v71 = UDim2.fromScale
					local v72 = v69.X.Scale
					local v73 = v72 + (v70.X.Scale - v72) * v63
					local v74 = v69.Y.Scale
					v39 = v71(v73, v74 + (v70.Y.Scale - v74) * v63)
					local v75 = v_u_31
					local v76 = v_u_32
					local v77 = UDim2.fromScale
					local v78 = v75.X.Scale
					local v79 = v78 + (v76.X.Scale - v78) * v63
					local v80 = v75.Y.Scale
					v40 = v77(v79, v80 + (v76.Y.Scale - v80) * v63)
					v41 = (v_u_28 - 0) * v63 + 0
					v42 = v68 * 0.72 + 0
				else
					local v81 = (v38 - 0.66) / 0.33999999999999997
					local v82 = Enum.EasingStyle.Quad
					local v83 = Enum.EasingDirection.In
					local v84 = v_u_2:GetValue(math.clamp(v81, 0, 1), v82, v83)
					local v85 = v_u_25
					local v86 = v_u_26
					local v87 = UDim2.fromScale
					local v88 = v85.X.Scale
					local v89 = v88 + (v86.X.Scale - v88) * v84
					local v90 = v85.Y.Scale
					v39 = v87(v89, v90 + (v86.Y.Scale - v90) * v84)
					local v91 = v_u_32
					local v92 = v_u_33
					local v93 = UDim2.fromScale
					local v94 = v91.X.Scale
					local v95 = v94 + (v92.X.Scale - v94) * v84
					local v96 = v91.Y.Scale
					v40 = v93(v95, v96 + (v92.Y.Scale - v96) * v84)
					local v97 = v_u_28
					v41 = v97 + (v_u_29 - v97) * v84
					v42 = v84 * 0.28 + 0.72
				end
				v_u_34.Position = v39
				v_u_34.Size = v40
				v_u_34.Rotation = v41
				v_u_34.GroupTransparency = v42
				if v38 >= 1 then
					v_u_36:Disconnect()
					v_u_34:Destroy()
				end
			else
				v_u_36:Disconnect()
			end
		end)
	end
end
return v3