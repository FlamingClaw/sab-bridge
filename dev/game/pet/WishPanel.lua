local v1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = game:GetService("UserInputService")
local v_u_4 = v1.LocalPlayer
local v5 = v_u_4:WaitForChild("PlayerGui"):WaitForChild("MainGui")
local v6 = v2:WaitForChild("Modules")
local v_u_7 = require(v6:WaitForChild("PetInfo"))
require(v6:WaitForChild("ShopProducts"))
local v_u_8 = require(v6:WaitForChild("PrettyNumber"))
local v_u_9 = v2:WaitForChild("Remotes"):WaitForChild("PetRequest")
local v_u_10 = v2:WaitForChild("Assets"):WaitForChild("PetTemplates"):WaitForChild("PetCard")
local v_u_11 = v2:WaitForChild("PetMeadowSpawns")
local v12 = script.Parent.Parent
local v_u_13 = require(v12.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_14 = require(v12.Parent:WaitForChild("ShopHandler"):WaitForChild("GamepadFocus"))
local v_u_15 = require(v12:WaitForChild("Fx"))
local v_u_16 = require(v12:WaitForChild("Data"))
local v_u_17 = require(script.Parent:WaitForChild("Pen"))
local v_u_18 = v5:WaitForChild("PetWishGui")
local v_u_19 = v_u_18:WaitForChild("Grid")
local v_u_20 = v_u_18:WaitForChild("HintLabel")
local v21 = v_u_18:WaitForChild("Detail")
local v_u_22 = v21:WaitForChild("NameLabel")
local v_u_23 = v21:WaitForChild("RarityLabel")
local v_u_24 = v21:WaitForChild("Viewport")
local v_u_25 = v21:WaitForChild("BoostLabel")
local v_u_26 = v21:WaitForChild("OddsLabel")
local v_u_27 = v21:WaitForChild("NoteLabel")
local v_u_28 = v21:WaitForChild("WishButton")
local v_u_29 = v_u_28:WaitForChild("TextLabel")
local v_u_30 = v_u_28:WaitForChild("UIGradient")
local v_u_31 = v21:WaitForChild("RobuxButton")
local v_u_32 = v_u_31:WaitForChild("TextLabel")
local v_u_33 = v_u_31:WaitForChild("UIGradient")
local v_u_34 = v21:WaitForChild("OddsButton")
local v_u_35 = v21:WaitForChild("OddsPopup")
local v_u_36 = v_u_35:WaitForChild("Text")
local v_u_37 = v_u_4:WaitForChild("MoneyValue")
local v_u_38 = Color3.fromRGB(255, 190, 60)
local v_u_39 = Color3.fromRGB(214, 186, 152)
local v_u_40 = Color3.fromRGB(255, 196, 46)
local v_u_41 = Color3.fromRGB(120, 90, 70)
local v_u_42 = v_u_30.Color
local v_u_43 = v_u_33.Color
local v_u_44 = ColorSequence.new(Color3.fromRGB(205, 205, 205), Color3.fromRGB(150, 150, 150))
local v_u_45 = {
	["position"] = v_u_28.Position,
	["size"] = v_u_28.Size
}
local v46 = v_u_28.Position.X.Scale - v_u_28.Size.X.Scale / 2
local v47 = v_u_31.Position.X.Scale + v_u_31.Size.X.Scale / 2
local v_u_48 = {
	["position"] = UDim2.fromScale((v46 + v47) / 2, v_u_28.Position.Y.Scale),
	["size"] = UDim2.fromScale(v47 - v46, v_u_28.Size.Y.Scale)
}
local v49 = {}
local v_u_50 = nil
local v_u_51 = nil
local v_u_52 = {}
local v_u_53 = false
local v_u_54 = nil
local function v_u_57(p55) -- name: tint
	-- upvalues: (copy) v_u_15
	local v56 = Color3.new(1, 1, 1):Lerp(v_u_15.rarityColor(p55), 0.22)
	return ColorSequence.new(Color3.new(1, 1, 1), v56)
end
local function v_u_66(p58, p59, p60, p61) -- name: oddsDetail
	-- upvalues: (copy) v_u_7, (copy) v_u_17
	local v62 = ("<b>%*</b>\n"):format(not p59 and "???" or v_u_7.Pets[p58].displayName)
	local v63 = ("<font color=\"#8A6A4F\">%*</font> \226\134\146 <font color=\"#E0408A\"><b>%*</b></font>\n"):format(v_u_17.percent(p60), (v_u_17.percent(p61)))
	local v64 = v_u_7.Wish.duration / 60
	local v65 = math.ceil(v64)
	return v62 .. v63 .. ("for %*"):format((("%* min"):format((math.max(1, v65)))))
end
local function v_u_113(p67, p68) -- name: renderDetail
	-- upvalues: (ref) v_u_51, (copy) v_u_35, (copy) v_u_26, (copy) v_u_27, (copy) v_u_28, (copy) v_u_31, (copy) v_u_34, (copy) v_u_23, (copy) v_u_24, (copy) v_u_7, (copy) v_u_22, (copy) v_u_15, (copy) v_u_25, (ref) v_u_54, (copy) v_u_17, (copy) v_u_36, (copy) v_u_66, (copy) v_u_4, (copy) v_u_37, (copy) v_u_29, (copy) v_u_8, (copy) v_u_30, (copy) v_u_42, (copy) v_u_44, (copy) v_u_33, (copy) v_u_43, (copy) v_u_45, (copy) v_u_48, (copy) v_u_32, (copy) v_u_13
	local v69 = v_u_51
	if v69 then
		for _, v70 in {
			v_u_26,
			v_u_27,
			v_u_28,
			v_u_31,
			v_u_34,
			v_u_23,
			v_u_24
		} do
			v70.Visible = true
		end
		local v71 = v_u_7.Pets[v69]
		local v72 = p68[v69] == true
		v_u_22.Text = not v72 and "???" or v71.displayName
		v_u_23.Text = v71.rarity
		v_u_15.applyRarity(v_u_23, v71.rarity)
		v_u_25.Text = not v72 and "A pet you haven\'t found yet!" or v_u_7.describe(v69)
		if v_u_54 ~= v69 then
			v_u_54 = v69
			v_u_15.showPet(v_u_24, v69)
		end
		local v73 = v_u_24
		local v74
		if v72 then
			v74 = Color3.new(1, 1, 1)
		else
			v74 = Color3.new(0, 0, 0)
		end
		v73.ImageColor3 = v74
		local v75 = workspace:GetServerTimeNow()
		local v76 = p67[v69]
		local v77 = v76 ~= nil
		local v78 = v77 and (v_u_17.stacks()[v69] or 1) or 0
		local v79 = v_u_7.Wish.maxStacks
		local v80
		if v77 then
			v80 = v79 <= v78
		else
			v80 = v77
		end
		local v81
		if v76 then
			local v82 = not v72 and "???" or v71.displayName
			local v83 = (v76 - v75) / 60
			local v84 = math.ceil(v83)
			v81 = ("%* (%*)"):format(v82, (("%* min"):format((math.max(1, v84)))))
		else
			v81 = ""
		end
		local v85 = v_u_7.spawnOdds(v_u_17.active())[v69]
		local v86 = v_u_7.spawnOdds(v_u_17.active(v69))[v69]
		local v87
		if v76 then
			local v88 = (v76 - v75) / 60
			local v89 = math.ceil(v88)
			v87 = ("Wished x%*: %* left"):format(v78, (("%* min"):format((math.max(1, v89)))))
		else
			local v90 = v86 / math.max(v85, 1e-9)
			if v90 < 3 then
				local v91 = (v90 - 1) * 100
				v87 = ("+%*%% chance to show up"):format((math.round(v91)))
			else
				v87 = ("%*x more likely to show up"):format((math.round(v90)))
			end
		end
		v_u_26.Text = ("<font color=\"#E0408A\"><b>%*</b></font>"):format(v87)
		v_u_36.Text = v_u_66(v69, v72, v85, v86)
		local v92 = v_u_27
		local v93
		if v80 then
			v93 = ("Max wishes (%*) on %*. Pick another pet!"):format(v79, v81)
		elseif v77 then
			local v94 = v78 + 1
			local v95 = v_u_7.Wish.duration / 60
			local v96 = math.ceil(v95)
			v93 = ("Wish again: %*/%* wishes, timer back to %*."):format(v94, v79, (("%* min"):format((math.max(1, v96)))))
		else
			local v97 = v_u_7.Wish.duration / 60
			local v98 = math.ceil(v97)
			v93 = ("%*, for everyone here. Not a sure thing!"):format((("%* min"):format((math.max(1, v98)))))
		end
		v92.Text = v93
		local v99 = v_u_4:GetAttribute("PetWishCredits")
		local v100
		if typeof(v99) == "number" then
			v100 = v99 > 0
		else
			v100 = false
		end
		local v101 = v_u_7.wishPrice(v69, v78 + 1)
		local v102 = not v80
		if v102 then
			v102 = v100 or v101 <= v_u_37.Value
		end
		local v103 = v_u_29
		local v104
		if v80 then
			v104 = ("Maxed (%*/%*)"):format(v79, v79)
		elseif v100 then
			v104 = ("Free wish (%*)"):format(v99)
		else
			v104 = ("%* $%*"):format(v102 and (v77 and "Wish again" or "Wish") or "Need", (v_u_8(v101)))
		end
		v103.Text = v104
		local v105 = v_u_30
		local v106
		if v102 then
			v106 = v_u_42
		else
			v106 = v_u_44
		end
		v105.Color = v106
		v_u_28.AutoButtonColor = v102
		local v107 = v_u_33
		local v108
		if v80 then
			v108 = v_u_44
		else
			v108 = v_u_43
		end
		v107.Color = v108
		v_u_31.AutoButtonColor = not v80
		local v109 = not v80
		local v110 = v_u_17.canWishRobux(v71.rarity, v77)
		local v111
		if v110 then
			v111 = v_u_45
		else
			v111 = v_u_48
		end
		v_u_31.Visible = v110
		v_u_28.Position = v111.position
		v_u_28.Size = v111.size
		if v110 then
			v_u_32.Text = v109 and (v_u_13.getPrice(v_u_17.wishProduct(v71.rarity, v77)) or "Robux") or "Max"
		end
	else
		v_u_35.Visible = false
		for _, v112 in {
			v_u_26,
			v_u_27,
			v_u_28,
			v_u_31,
			v_u_34,
			v_u_23,
			v_u_24
		} do
			v112.Visible = false
		end
	end
end
local function v_u_127(p114, p115) -- name: renderHint
	-- upvalues: (copy) v_u_17, (copy) v_u_7, (copy) v_u_20
	local v116 = workspace:GetServerTimeNow()
	local v117 = v_u_17.stacks()
	local v118 = {}
	for _, v119 in v_u_7.Order do
		local v120 = p114[v119]
		if not v120 then
			continue
		end
		local v121 = not p115[v119] and "???" or v_u_7.Pets[v119].displayName
		local v122 = v117[v119] or 1
		local v123 = v122 <= 1 and "" or (" x%*"):format(v122)
		local v124 = (v120 - v116) / 60
		local v125 = math.ceil(v124)
		local v126 = ("%*%* (%*)"):format(v121, v123, (("%* min"):format((math.max(1, v125)))))
		table.insert(v118, v126)
	end
	v_u_20.Text = #v118 <= 0 and "Pick a pet. It shows up way more in the pen!" or ("Wish active here: %*"):format((table.concat(v118, ", ")))
end
local function v_u_140(p128, p129) -- name: paint
	-- upvalues: (copy) v_u_17, (copy) v_u_52, (ref) v_u_51, (copy) v_u_7, (copy) v_u_15, (copy) v_u_41, (copy) v_u_38, (copy) v_u_39
	local v130 = v_u_17.stacks()
	for v131, v132 in v_u_52 do
		local v133 = p129[v131] == true
		local v134 = v131 == v_u_51
		local v135 = v132.viewport
		local v136
		if v133 then
			v136 = Color3.new(1, 1, 1)
		else
			v136 = Color3.new(0, 0, 0)
		end
		v135.ImageColor3 = v136
		if v133 then
			v132.nameLabel.Text = v_u_7.Pets[v131].displayName
			v_u_15.applyRarity(v132.nameLabel, v_u_7.Pets[v131].rarity)
		else
			v132.nameLabel.Text = "???"
			v132.nameLabel.TextColor3 = v_u_41
			local v137 = v132.nameLabel:FindFirstChild("RarityGradient")
			if v137 then
				v137:Destroy()
			end
		end
		local v138 = v132.border
		local v139
		if v134 then
			v139 = v_u_38
		else
			v139 = v_u_39
		end
		v138.Color = v139
		v132.border.Thickness = v134 and 0.02 or 0.012
		v132.star.Visible = p128[v131] ~= nil
		v132.star.Text = (v130[v131] or 1) <= 1 and "\226\152\133" or ("\226\152\133%*"):format(v130[v131])
	end
end
local function v_u_145() -- name: render
	-- upvalues: (ref) v_u_50, (copy) v_u_17, (copy) v_u_16, (copy) v_u_4, (ref) v_u_51, (copy) v_u_7, (copy) v_u_140, (copy) v_u_113, (copy) v_u_127
	if v_u_50 and v_u_50.isOpen() then
		local v141 = v_u_17.wishes()
		local v142 = {}
		for _, v143 in v_u_16.get(v_u_4).discovered do
			v142[v143] = true
		end
		if not (v_u_51 and v_u_7.Pets[v_u_51]) then
			v_u_51 = v_u_7.Order[1]
			for _, v144 in v_u_7.Order do
				if not v142[v144] then
					continue
				end
				v_u_51 = v144
			end
		end
		v_u_140(v141, v142)
		v_u_113(v141, v142)
		v_u_127(v141, v142)
	end
end
local function v_u_154() -- name: buildCards
	-- upvalues: (copy) v_u_7, (copy) v_u_10, (copy) v_u_57, (copy) v_u_40, (copy) v_u_19, (copy) v_u_15, (copy) v_u_13, (ref) v_u_51, (copy) v_u_35, (copy) v_u_145, (copy) v_u_52
	for v146, v_u_147 in v_u_7.Order do
		local v148 = v_u_7.Pets[v_u_147]
		local v149 = v_u_10:Clone()
		v149.Name = v_u_147
		v149.LayoutOrder = v146
		v149:FindFirstChild("RarityGradient").Color = v_u_57(v148.rarity)
		for _, v150 in { "Variant", "Walking", "MaxBadge" } do
			v149:FindFirstChild(v150).Visible = false
		end
		local v151 = v149:FindFirstChild("Check")
		v151.Text = "\226\152\133"
		v151.TextColor3 = v_u_40
		v151.Visible = false
		local v152 = v149:FindFirstChild("Viewport")
		v149.Parent = v_u_19
		v_u_15.showPet(v152, v_u_147)
		v_u_13.bindTap(v149, function()
			-- upvalues: (ref) v_u_13, (copy) v_u_147, (ref) v_u_51, (ref) v_u_35, (ref) v_u_145
			v_u_13.click()
			local v153 = v_u_147
			if v153 ~= v_u_51 then
				v_u_51 = v153
				v_u_35.Visible = false
				v_u_145()
			end
		end)
		v_u_52[v_u_147] = {
			["button"] = v149,
			["border"] = v149:FindFirstChild("Border"),
			["star"] = v151,
			["nameLabel"] = v149:FindFirstChild("NameLabel"),
			["viewport"] = v152
		}
	end
end
local function v_u_161(p155) -- name: buy
	-- upvalues: (ref) v_u_51, (ref) v_u_53, (copy) v_u_17, (copy) v_u_7, (copy) v_u_15, (copy) v_u_9
	local v156 = v_u_51
	if v_u_53 or not v156 or p155 == "wishRobux" and not v_u_17.canWishRobux(v_u_7.Pets[v156].rarity, v_u_17.wishes()[v156] ~= nil) then
		v_u_15.play("FailedSound")
		return
	else
		v_u_53 = true
		local v157 = v_u_9.InvokeServer
		local v158 = v_u_9
		local v159, v160 = pcall(v157, v158, p155, v156)
		v_u_53 = false
		if v159 then
			if typeof(v160) ~= "table" or not v160.ok then
				v_u_15.play("FailedSound")
				if typeof(v160) == "table" and v160.reason then
					v_u_15.alert(v160.reason)
				end
			end
		else
			warn((("[PetHandler.Dialog.WishPanel] wish failed: %*"):format(v160)))
			v_u_15.play("FailedSound")
		end
	end
end
function v49.isOpen() -- name: isOpen
	-- upvalues: (ref) v_u_50
	local v162
	if v_u_50 == nil then
		v162 = false
	else
		v162 = v_u_50.isOpen()
	end
	return v162
end
function v49.close() -- name: close
	-- upvalues: (ref) v_u_50, (copy) v_u_35
	if v_u_50 then
		v_u_35.Visible = false
		v_u_50.close()
	end
end
function v49.open() -- name: open
	-- upvalues: (ref) v_u_50, (copy) v_u_52, (copy) v_u_154, (copy) v_u_35, (copy) v_u_145
	if v_u_50 and not v_u_50.isOpen() then
		if next(v_u_52) == nil then
			v_u_154()
		end
		v_u_35.Visible = false
		v_u_50.open()
		v_u_145()
	end
end
function v49.init() -- name: init
	-- upvalues: (ref) v_u_50, (copy) v_u_13, (copy) v_u_18, (copy) v_u_35, (copy) v_u_28, (copy) v_u_4, (copy) v_u_161, (copy) v_u_31, (copy) v_u_34, (copy) v_u_14, (copy) v_u_3, (copy) v_u_37, (copy) v_u_145, (copy) v_u_11
	v_u_50 = v_u_13.newPanel("PetWish", v_u_18)
	v_u_35.Visible = false
	v_u_28.Activated:Connect(function()
		-- upvalues: (ref) v_u_13, (ref) v_u_4, (ref) v_u_161
		v_u_13.click()
		local v163 = v_u_4:GetAttribute("PetWishCredits")
		v_u_161(typeof(v163) == "number" and v163 > 0 and "wishCredit" or "wish")
	end)
	v_u_31.Activated:Connect(function()
		-- upvalues: (ref) v_u_13, (ref) v_u_161
		v_u_13.click()
		v_u_161("wishRobux")
	end)
	v_u_34.Activated:Connect(function()
		-- upvalues: (ref) v_u_13, (ref) v_u_35
		v_u_13.click()
		v_u_35.Visible = not v_u_35.Visible
	end)
	v_u_35.Activated:Connect(function()
		-- upvalues: (ref) v_u_35
		v_u_35.Visible = false
	end)
	local v164 = {
		["parent"] = v_u_18
	}
	v_u_14.watch(v_u_35, function()
		-- upvalues: (ref) v_u_35
		v_u_35.Visible = false
	end, v164)
	v_u_3.InputBegan:Connect(function(p165)
		-- upvalues: (ref) v_u_35, (ref) v_u_13, (ref) v_u_34
		if v_u_35.Visible then
			local v166 = v_u_13.pressPoint(p165)
			if v166 then
				for _, v167 in { v_u_35, v_u_34 } do
					local v168 = v167.AbsolutePosition
					local v169 = v167.AbsoluteSize
					if v166.X < v168.X or (v166.Y < v168.Y or (v166.X > v168.X + v169.X or v166.Y > v168.Y + v169.Y)) then
						continue
					end
					return
				end
				v_u_35.Visible = false
			end
		else
			return
		end
	end)
	v_u_37.Changed:Connect(v_u_145)
	v_u_11:GetAttributeChangedSignal("Wishes"):Connect(v_u_145)
	v_u_11:GetAttributeChangedSignal("WishStacks"):Connect(v_u_145)
	v_u_4:GetAttributeChangedSignal("PetsData"):Connect(v_u_145)
	v_u_4:GetAttributeChangedSignal("PetWishCredits"):Connect(v_u_145)
	task.spawn(function()
		-- upvalues: (ref) v_u_145
		while true do
			task.wait(15)
			v_u_145()
		end
	end)
end
return v49