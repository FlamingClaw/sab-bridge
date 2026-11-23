local v_u_1 = game:GetService("TweenService")
local v_u_2 = game:GetService("MarketplaceService")
local v3 = game:GetService("Players")
local v4 = game:GetService("ReplicatedStorage")
local v_u_5 = v3.LocalPlayer
local v6 = v4:WaitForChild("Modules")
local v_u_7 = require(v6:WaitForChild("PetInfo"))
local v_u_8 = require(v6:WaitForChild("ShopProducts"))
local v_u_9 = require(v4:WaitForChild("Packages"):WaitForChild("ClientEffects"))
local v_u_10 = v4:WaitForChild("Assets"):WaitForChild("PetTemplates"):WaitForChild("PetCard")
local v11 = script.Parent.Parent
local v_u_12 = require(v11.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_13 = require(v11.Parent:WaitForChild("ShopHandler"):WaitForChild("Gift"))
local v_u_14 = require(v11:WaitForChild("Fx"))
local v_u_15 = require(v11:WaitForChild("Data"))
local v_u_16 = require(script.Parent:WaitForChild("Grid"))
local v_u_17 = v_u_7.FuseNeed.pro
local v_u_18 = v_u_7.FuseNeed.regular
local v_u_19 = Color3.fromRGB(255, 190, 60)
local v_u_20 = Color3.fromRGB(214, 186, 152)
local v_u_21 = ColorSequence.new(Color3.fromRGB(205, 200, 195), Color3.fromRGB(150, 145, 140))
local v_u_22 = Color3.fromRGB(95, 90, 85)
local v_u_23 = Color3.fromRGB(205, 75, 60)
local v_u_24 = {
	Color3.fromRGB(255, 225, 110),
	Color3.fromRGB(130, 225, 150),
	Color3.fromRGB(120, 195, 255),
	Color3.fromRGB(255, 170, 120),
	Color3.fromRGB(255, 255, 255)
}
local v_u_25 = {}
local v_u_26 = nil
local v_u_27 = nil
local v_u_28 = nil
local v_u_29 = nil
local v_u_30 = nil
local v_u_31 = nil
local v_u_32 = nil
local v_u_33 = nil
local v_u_34 = nil
local v_u_35 = nil
local v_u_36 = nil
local v_u_37 = nil
local v_u_38 = nil
local v_u_39 = nil
local v_u_40 = nil
local v_u_41 = nil
local v_u_42 = nil
local v_u_43 = nil
local v_u_44 = nil
local v_u_45 = nil
local v_u_46 = nil
local v_u_47 = nil
local v_u_48 = nil
local v_u_49 = nil
local v_u_50 = {}
local v_u_51 = nil
local v_u_52 = ""
local v_u_53 = {}
local v_u_54 = nil
local v_u_55 = false
local v_u_56 = false
local v_u_57 = nil
local v_u_58 = 0
local function v_u_62(p59) -- name: fusable
	-- upvalues: (copy) v_u_7
	local v60 = {}
	for _, v61 in p59.pets do
		if not v_u_7.fuseResult(v61.variant) or (not v_u_7.Pets[v61.name] or table.find(p59.arriving, v61.id)) then
			continue
		end
		table.insert(v60, v61)
	end
	return v60
end
local function v_u_77() -- name: paintMachine
	-- upvalues: (ref) v_u_53, (ref) v_u_51, (copy) v_u_7, (copy) v_u_5, (ref) v_u_52, (ref) v_u_37, (ref) v_u_35, (ref) v_u_33, (ref) v_u_39, (ref) v_u_40, (ref) v_u_42, (ref) v_u_41, (ref) v_u_44, (ref) v_u_43, (ref) v_u_29, (ref) v_u_38, (ref) v_u_54, (copy) v_u_14, (ref) v_u_36, (ref) v_u_57, (copy) v_u_23, (ref) v_u_46, (ref) v_u_47, (ref) v_u_49, (copy) v_u_21, (ref) v_u_48, (copy) v_u_22
	local v63 = #v_u_53
	local v64
	if v_u_51 == nil then
		v64 = false
	else
		v64 = v63 > 0
	end
	local v65
	if v64 then
		v65 = v63 == v_u_7.fuseNeed(v_u_5, v_u_52)
	else
		v65 = v64
	end
	local v66 = v_u_7.fuseNeed(v_u_5, v_u_52) - v63
	v_u_37.Visible = not v64
	v_u_35.Visible = not v64
	v_u_33.Visible = v64
	v_u_39.Visible = v64
	v_u_40.Visible = false
	local v67 = v_u_5:GetAttribute("FusePass") == true and true or v_u_5:GetAttribute("FusePass4") == true
	local v68 = v67 or v_u_5:GetAttribute("FusePass5") == true
	v_u_42.Text = v68 and "Owned" or "Buy"
	v_u_41.AutoButtonColor = not v68
	v_u_44.Text = v67 and "Owned" or "Buy"
	v_u_43.AutoButtonColor = not v67
	local v69 = v_u_29
	local v70
	if v_u_52 == "Big" then
		v70 = ("Pick %* of the same Big pet to fuse them into one Huge pet! The pets you pick are used up."):format((v_u_7.fuseNeed(v_u_5, v_u_52)))
	else
		v70 = ("Pick %* of the same pet to fuse them into one Big pet (or Bigs into a Huge)! The pets you pick are used up."):format((v_u_7.fuseNeed(v_u_5, v_u_52)))
	end
	v69.Text = v70
	v_u_37.Text = ("Tap %* of the same pet on the right"):format((v_u_7.fuseNeed(v_u_5, v_u_52)))
	v_u_38.Text = "Big ?"
	if v64 then
		local v71 = v_u_51
		if v_u_54 ~= v71 then
			v_u_54 = v71
			v_u_14.showPet(v_u_33, v71)
		end
		v_u_38.Text = ("%* %*"):format(v_u_7.fuseResult(v_u_52) or "Big", v_u_7.Pets[v71].displayName)
		v_u_39.Text = v66 <= 0 and "Ready to fuse!" or ("Tap %* more %*%*"):format(v66, v_u_52 == "" and "" or ("%* "):format(v_u_52), v_u_7.Pets[v71].displayName)
	end
	local v72
	if v64 then
		v72 = v_u_39
	else
		v72 = v_u_37
	end
	v_u_39.TextColor3 = v_u_36
	v_u_37.TextColor3 = v_u_36
	if v_u_57 then
		v72.Text = v_u_57
		v72.TextColor3 = v_u_23
	end
	v_u_46.Text = v65 and "Fuse!" or ("Fuse (%*/%*)"):format(v63, (v_u_7.fuseNeed(v_u_5, v_u_52)))
	local v73 = v_u_47
	local v74
	if v65 then
		v74 = v_u_49.gradient
	else
		v74 = v_u_21
	end
	v73.Color = v74
	local v75 = v_u_48
	local v76
	if v65 then
		v76 = v_u_49.stroke
	else
		v76 = v_u_22
	end
	v75.Color = v76
end
local function v_u_83(p78) -- name: onTap
	-- upvalues: (ref) v_u_55, (copy) v_u_12, (ref) v_u_53, (ref) v_u_51, (ref) v_u_52, (copy) v_u_7, (copy) v_u_5, (ref) v_u_57, (ref) v_u_58, (copy) v_u_77, (ref) v_u_56, (copy) v_u_25, (copy) v_u_15
	if not v_u_55 then
		v_u_12.click()
		local v79 = table.find(v_u_53, p78.id)
		if v79 then
			table.remove(v_u_53, v79)
			if #v_u_53 == 0 then
				v_u_51 = nil
				v_u_52 = ""
			end
		elseif v_u_51 == p78.name and v_u_52 == p78.variant then
			if #v_u_53 >= v_u_7.fuseNeed(v_u_5, v_u_52) then
				v_u_57 = ("You only need %* pets!"):format((v_u_7.fuseNeed(v_u_5, v_u_52)))
				v_u_58 = v_u_58 + 1
				local v_u_80 = v_u_58
				v_u_77()
				task.delay(2, function()
					-- upvalues: (ref) v_u_58, (copy) v_u_80, (ref) v_u_56, (ref) v_u_57, (ref) v_u_77
					if v_u_58 == v_u_80 and not v_u_56 then
						v_u_57 = nil
						v_u_77()
					end
				end)
				return
			end
			local v81 = v_u_53
			local v82 = p78.id
			table.insert(v81, v82)
		else
			v_u_51 = p78.name
			v_u_52 = p78.variant
			v_u_53 = { p78.id }
		end
		v_u_57 = nil
		v_u_25.render(v_u_15.get(v_u_5))
	end
end
local function v_u_89(p_u_84) -- name: newCard
	-- upvalues: (copy) v_u_7, (copy) v_u_10, (copy) v_u_14, (ref) v_u_27, (copy) v_u_12, (copy) v_u_83
	local v85 = v_u_7.Pets[p_u_84.name]
	local v86 = v_u_10:Clone()
	v86.Name = ("Pet%*"):format(p_u_84.id)
	local v87 = v86:FindFirstChild("NameLabel")
	v_u_14.applyRarity(v87, v85.rarity)
	v86:FindFirstChild("Variant").Visible = false
	v86:FindFirstChild("Walking").Visible = false
	v86:FindFirstChild("MaxBadge").Visible = false
	local v88 = Color3.new(1, 1, 1):Lerp(v_u_14.rarityColor(v85.rarity), 0.22)
	v86:FindFirstChild("RarityGradient").Color = ColorSequence.new(Color3.new(1, 1, 1), v88)
	v86.Parent = v_u_27
	v_u_14.showPet(v86:FindFirstChild("Viewport"), p_u_84.name)
	v_u_12.bindTap(v86, function()
		-- upvalues: (ref) v_u_83, (copy) p_u_84
		v_u_83(p_u_84)
	end)
	return {
		["button"] = v86,
		["border"] = v86:FindFirstChild("Border"),
		["nameLabel"] = v87,
		["check"] = v86:FindFirstChild("Check")
	}
end
function v_u_25.render(p90) -- name: render
	-- upvalues: (ref) v_u_26, (ref) v_u_56, (copy) v_u_62, (ref) v_u_55, (ref) v_u_53, (copy) v_u_7, (copy) v_u_5, (ref) v_u_52, (ref) v_u_51, (copy) v_u_50, (copy) v_u_89, (copy) v_u_16, (copy) v_u_19, (copy) v_u_20, (ref) v_u_28, (copy) v_u_77
	if v_u_26.Visible and not v_u_56 then
		local v91 = v_u_62(p90)
		local v92 = {}
		for _, v93 in v91 do
			v92[v93.id] = true
		end
		if not v_u_55 then
			for v94 = #v_u_53, 1, -1 do
				if v92[v_u_53[v94]] and v_u_7.fuseNeed(v_u_5, v_u_52) >= v94 then
					continue
				end
				table.remove(v_u_53, v94)
			end
			if #v_u_53 == 0 then
				v_u_51 = nil
				v_u_52 = ""
			end
		end
		for v95, v96 in v_u_50 do
			if v92[v95] then
				continue
			end
			v96.button:Destroy()
			v_u_50[v95] = nil
		end
		local v97 = {}
		for _, v98 in v91 do
			if v_u_51 == nil or v98.name == v_u_51 and v98.variant == v_u_52 then
				table.insert(v97, v98)
			else
				if not v_u_50[v98.id] then
					continue
				end
				v_u_50[v98.id].button.Visible = false
			end
		end
		table.sort(v97, function(p99, p100)
			-- upvalues: (ref) v_u_53, (ref) v_u_7
			local v101 = table.find(v_u_53, p99.id) ~= nil
			if v101 ~= (table.find(v_u_53, p100.id) ~= nil) then
				return v101
			end
			local v102 = v_u_7.rarityRank(v_u_7.Pets[p99.name].rarity)
			local v103 = v_u_7.rarityRank(v_u_7.Pets[p100.name].rarity)
			if v102 ~= v103 then
				return v103 < v102
			end
			if p99.name ~= p100.name then
				return p99.name < p100.name
			end
			local v104 = p99.id
			local v105 = tonumber(v104) or 0
			local v106 = p100.id
			return v105 < (tonumber(v106) or 0)
		end)
		for v107, v108 in v97 do
			local v109 = v_u_50[v108.id]
			if not v109 then
				v109 = v_u_89(v108)
				v_u_50[v108.id] = v109
			end
			local v110 = table.find(v_u_53, v108.id) ~= nil
			v109.button.Visible = true
			v109.button.LayoutOrder = v107
			v109.nameLabel.Text = v_u_16.title(v108)
			v109.check.Visible = v110
			local v111 = v109.border
			local v112
			if v110 then
				v112 = v_u_19
			else
				v112 = v_u_20
			end
			v111.Color = v112
			v109.border.Thickness = v110 and 0.03 or 0.012
		end
		v_u_28.Visible = #v91 == 0
		v_u_77()
	end
end
local function v_u_121() -- name: onFuse
	-- upvalues: (ref) v_u_55, (copy) v_u_12, (ref) v_u_51, (copy) v_u_7, (copy) v_u_5, (ref) v_u_52, (ref) v_u_57, (ref) v_u_58, (copy) v_u_77, (ref) v_u_56, (ref) v_u_53, (ref) v_u_32, (ref) v_u_38, (ref) v_u_39, (ref) v_u_46, (ref) v_u_33, (ref) v_u_34, (copy) v_u_1, (copy) v_u_9, (ref) v_u_26, (copy) v_u_24, (copy) v_u_14, (copy) v_u_25
	if v_u_55 then
		return
	else
		v_u_12.click()
		if v_u_51 then
			if #v_u_53 == v_u_7.fuseNeed(v_u_5, v_u_52) then
				local v113 = v_u_51
				local v114 = v_u_7.fuseResult(v_u_52) or "Big"
				v_u_55 = true
				local v115 = v_u_32.request("fuse", {
					["ids"] = table.clone(v_u_53)
				})
				if v115 and v115.ok then
					local v116 = v115.id
					if typeof(v116) == "string" then
						v_u_56 = true
						v_u_57 = nil
						v_u_77()
						v_u_38.Text = ("It\'s a %* %*!"):format(v114, v_u_7.Pets[v113].displayName)
						v_u_39.Text = "Fused!"
						v_u_46.Text = "Fused!"
						v_u_33.Size = UDim2.new(v_u_34.X.Scale * 0.4, 0, v_u_34.Y.Scale * 0.4, 0)
						v_u_1:Create(v_u_33, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
							["Size"] = UDim2.new(v_u_34.X.Scale * 1.08, 0, v_u_34.Y.Scale * 1.08, 0)
						}):Play()
						local v117 = {
							["Root"] = nil,
							["Count"] = 120,
							["Colors"] = nil,
							["Root"] = v_u_26,
							["Colors"] = v_u_24
						}
						for _, v118 in v_u_9.Confetti.Play(v117).Pieces do
							v118.Frame.ZIndex = 80
						end
						v_u_14.play("SquishyPopSound", 1.2, 0.3)
						v_u_14.play("PetPurr", 1, 0.3)
						v_u_14.play("ConfettiSound", 1, 0.2)
						task.wait(1.6)
						v_u_56 = false
						v_u_55 = false
						v_u_33.Size = v_u_34
						v_u_25.close()
						v_u_32.select(v115.id)
						return
					end
				end
				v_u_55 = false
				v_u_77()
			else
				v_u_57 = ("Tap %* more first!"):format(v_u_7.fuseNeed(v_u_5, v_u_52) - #v_u_53)
				v_u_58 = v_u_58 + 1
				local v_u_119 = v_u_58
				v_u_77()
				task.delay(2, function()
					-- upvalues: (ref) v_u_58, (copy) v_u_119, (ref) v_u_56, (ref) v_u_57, (ref) v_u_77
					if v_u_58 == v_u_119 and not v_u_56 then
						v_u_57 = nil
						v_u_77()
					end
				end)
			end
		else
			v_u_57 = ("Tap %* of the same pet first!"):format((v_u_7.fuseNeed(v_u_5, v_u_52)))
			v_u_58 = v_u_58 + 1
			local v_u_120 = v_u_58
			v_u_77()
			task.delay(2, function()
				-- upvalues: (ref) v_u_58, (copy) v_u_120, (ref) v_u_56, (ref) v_u_57, (ref) v_u_77
				if v_u_58 == v_u_120 and not v_u_56 then
					v_u_57 = nil
					v_u_77()
				end
			end)
			return
		end
	end
end
local function v_u_122() -- name: onPass
	-- upvalues: (copy) v_u_12, (copy) v_u_5, (copy) v_u_14, (copy) v_u_2, (copy) v_u_8
	v_u_12.click()
	if v_u_5:GetAttribute("FusePass5") == true then
		v_u_14.alert("You already own this!")
		return
	elseif v_u_5:GetAttribute("FusePass") == true and true or v_u_5:GetAttribute("FusePass4") == true then
		v_u_14.alert("Your Fuse Pass Pro is even better!")
	else
		v_u_2:PromptGamePassPurchase(v_u_5, v_u_8.FusePass5)
	end
end
local function v_u_123() -- name: onProPass
	-- upvalues: (copy) v_u_12, (copy) v_u_5, (copy) v_u_14, (copy) v_u_2, (copy) v_u_8
	v_u_12.click()
	if v_u_5:GetAttribute("FusePass") == true and true or v_u_5:GetAttribute("FusePass4") == true then
		v_u_14.alert("You already own this!")
	else
		v_u_2:PromptGamePassPurchase(v_u_5, v_u_8.FusePass)
	end
end
function v_u_25.isOpen() -- name: isOpen
	-- upvalues: (ref) v_u_26
	return v_u_26.Visible
end
function v_u_25.open() -- name: open
	-- upvalues: (ref) v_u_51, (ref) v_u_52, (ref) v_u_53, (ref) v_u_57, (ref) v_u_26, (ref) v_u_31, (copy) v_u_25, (copy) v_u_15, (copy) v_u_5, (copy) v_u_12, (ref) v_u_30
	v_u_51 = nil
	v_u_52 = ""
	table.clear(v_u_53)
	v_u_57 = nil
	v_u_26.Visible = true
	v_u_31.Visible = false
	v_u_25.render(v_u_15.get(v_u_5))
	v_u_12.focusGamepad(v_u_30)
end
function v_u_25.close() -- name: close
	-- upvalues: (ref) v_u_26, (ref) v_u_55, (ref) v_u_51, (ref) v_u_52, (ref) v_u_53, (ref) v_u_57, (ref) v_u_31, (copy) v_u_12
	if v_u_26.Visible and not v_u_55 then
		v_u_51 = nil
		v_u_52 = ""
		table.clear(v_u_53)
		v_u_57 = nil
		v_u_26.Visible = false
		v_u_31.Visible = true
		v_u_12.releaseGamepad(v_u_26)
	end
end
function v_u_25.init(p_u_124, p125) -- name: init
	-- upvalues: (ref) v_u_32, (ref) v_u_26, (ref) v_u_27, (ref) v_u_28, (ref) v_u_29, (ref) v_u_30, (ref) v_u_31, (ref) v_u_33, (ref) v_u_34, (ref) v_u_35, (ref) v_u_37, (ref) v_u_36, (ref) v_u_38, (ref) v_u_39, (ref) v_u_40, (ref) v_u_41, (ref) v_u_42, (ref) v_u_45, (ref) v_u_46, (ref) v_u_47, (ref) v_u_48, (ref) v_u_49, (copy) v_u_18, (copy) v_u_17, (ref) v_u_43, (ref) v_u_44, (copy) v_u_12, (copy) v_u_25, (copy) v_u_121, (copy) v_u_122, (copy) v_u_123, (copy) v_u_13, (copy) v_u_5, (copy) v_u_15
	v_u_32 = p125
	v_u_26 = p_u_124:WaitForChild("FuseOverlay")
	local v126 = v_u_26:WaitForChild("Card")
	v_u_27 = v126:WaitForChild("List")
	v_u_28 = v126:WaitForChild("EmptyLabel")
	v_u_29 = v126:WaitForChild("Hint")
	v_u_30 = v126:WaitForChild("CloseButton")
	v_u_31 = p_u_124:WaitForChild("ExitButton")
	local v127 = v126:WaitForChild("Machine")
	v_u_33 = v127:WaitForChild("Viewport")
	v_u_34 = v_u_33.Size
	v_u_35 = v127:WaitForChild("Mystery")
	v_u_37 = v127:WaitForChild("PickLabel")
	v_u_36 = v_u_37.TextColor3
	v_u_38 = v127:WaitForChild("NameLabel")
	v_u_39 = v127:WaitForChild("CountLabel")
	v_u_40 = v127:WaitForChild("PassLabel")
	v_u_41 = v_u_26:WaitForChild("PassCard"):WaitForChild("BuyButton")
	v_u_42 = v_u_41:WaitForChild("Face"):WaitForChild("PriceLabel")
	v_u_45 = v127:WaitForChild("FuseButton")
	v_u_46 = v_u_45:WaitForChild("TextLabel")
	v_u_47 = v_u_45:FindFirstChildOfClass("UIGradient")
	v_u_48 = v_u_45:FindFirstChildOfClass("UIStroke")
	v_u_49 = {
		["gradient"] = v_u_47.Color,
		["stroke"] = v_u_48.Color
	}
	local v128 = v_u_26:WaitForChild("PassCard")
	local v129 = v_u_26:WaitForChild("PassCardPro")
	v128:WaitForChild("Title").Text = "Fuse Pass"
	v128:WaitForChild("Desc").Text = ("Only %* needed!"):format(v_u_18)
	v129:WaitForChild("Title").Text = "Fuse Pass Pro"
	v129:WaitForChild("Desc").Text = ("Only %* needed!"):format(v_u_17)
	v_u_43 = v129:WaitForChild("BuyButton")
	v_u_44 = v_u_43:WaitForChild("Face"):WaitForChild("PriceLabel")
	v_u_26.Visible = false
	v_u_30.Activated:Connect(function()
		-- upvalues: (ref) v_u_12, (ref) v_u_25
		v_u_12.click()
		v_u_25.close()
	end)
	v_u_45.Activated:Connect(v_u_121)
	v_u_41.Activated:Connect(v_u_122)
	v_u_43.Activated:Connect(v_u_123)
	local v_u_130 = v_u_13.attach(v_u_26)
	for v131, v_u_132 in {
		[v128] = "FusePass5",
		[v129] = "FusePass"
	} do
		v_u_12.bindTap(v131:WaitForChild("GiftButton"), function()
			-- upvalues: (ref) v_u_12, (copy) v_u_130, (copy) v_u_132
			v_u_12.click()
			v_u_130(v_u_132)
		end)
	end
	for _, v133 in { "FusePass", "FusePass4", "FusePass5" } do
		v_u_5:GetAttributeChangedSignal(v133):Connect(function()
			-- upvalues: (ref) v_u_25, (ref) v_u_15, (ref) v_u_5
			v_u_25.render(v_u_15.get(v_u_5))
		end)
	end
	p_u_124:GetPropertyChangedSignal("Visible"):Connect(function()
		-- upvalues: (copy) p_u_124, (ref) v_u_25
		if not p_u_124.Visible then
			v_u_25.close()
		end
	end)
end
return v_u_25