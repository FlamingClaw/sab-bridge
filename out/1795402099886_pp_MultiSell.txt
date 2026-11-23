local v1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = v1.LocalPlayer
local v4 = v2:WaitForChild("Modules")
local v_u_5 = require(v4:WaitForChild("PetInfo"))
local v_u_6 = require(v4:WaitForChild("Abbreviate"))
local v7 = script.Parent.Parent
local v_u_8 = require(v7.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_9 = require(v7:WaitForChild("Fx"))
local v_u_10 = require(v7:WaitForChild("Data"))
local v_u_11 = require(script.Parent:WaitForChild("Grid"))
local v_u_12 = require(script.Parent:WaitForChild("SellConfirm"))
local v_u_13 = v_u_5.rarityRank("Legendary")
local v_u_14 = ColorSequence.new(Color3.fromRGB(205, 200, 195), Color3.fromRGB(150, 145, 140))
local v_u_15 = Color3.fromRGB(95, 90, 85)
local v_u_16 = {}
local v_u_17 = nil
local v_u_18 = nil
local v_u_19 = 0
local v_u_20 = nil
local v_u_21 = nil
local v_u_22 = nil
local v_u_23 = nil
local v_u_24 = nil
local v_u_25 = nil
local v_u_26 = nil
local v_u_27 = nil
local v_u_28 = nil
local function v_u_32(p29) -- name: picked
	-- upvalues: (ref) v_u_28
	local v30 = {}
	for _, v31 in p29.pets do
		if not (v_u_28 and v_u_28[v31.id]) or table.find(p29.equipped, v31.id) ~= nil then
			continue
		end
		table.insert(v30, v31)
	end
	return v30
end
function v_u_16.active() -- name: active
	-- upvalues: (ref) v_u_28
	return v_u_28 ~= nil
end
function v_u_16.render(p33) -- name: render
	-- upvalues: (ref) v_u_28, (copy) v_u_32, (copy) v_u_5, (ref) v_u_24, (copy) v_u_6, (ref) v_u_25, (ref) v_u_26, (copy) v_u_14, (ref) v_u_27, (copy) v_u_15
	if v_u_28 then
		local v34 = v_u_32(p33)
		table.clear(v_u_28)
		local v35 = 0
		for _, v36 in v34 do
			v_u_28[v36.id] = true
			local v37 = v_u_5.Pets[v36.name].price * v_u_5.SellShare
			v35 = v35 + math.floor(v37)
		end
		local v38 = 0
		for _, v39 in p33.pets do
			if table.find(p33.equipped, v39.id) ~= nil then
				continue
			end
			v38 = v38 + 1
		end
		v_u_24.Text = #v34 == 0 and "Tap pets to pick them" or ("<b>%*</b> selected \194\183 Sell for <b>$%*</b>"):format(#v34, (v_u_6(v35)))
		v_u_25.Text = v38 > 0 and #v34 == v38 and "None" or "All"
		local v40 = v_u_26:FindFirstChildOfClass("UIGradient")
		local v41 = v_u_26:FindFirstChildOfClass("UIStroke")
		local v42
		if #v34 == 0 then
			v42 = v_u_14
		else
			v42 = v_u_27.gradient
		end
		v40.Color = v42
		local v43
		if #v34 == 0 then
			v43 = v_u_15
		else
			v43 = v_u_27.stroke
		end
		v41.Color = v43
	end
end
local function v_u_50(p44) -- name: setActive
	-- upvalues: (ref) v_u_28, (copy) v_u_11, (ref) v_u_23, (ref) v_u_18, (ref) v_u_19, (ref) v_u_21, (ref) v_u_22, (copy) v_u_12, (ref) v_u_17
	v_u_28 = p44 and {} or nil
	v_u_11.setPicking(v_u_28)
	v_u_23.Visible = p44
	local v45 = v_u_18
	local v46 = UDim2.new
	local v47 = v_u_18.Size.X
	local v48 = UDim.new
	local v49
	if p44 then
		v49 = v_u_19 - v_u_23.Size.Y.Scale - 0.01
	else
		v49 = v_u_19
	end
	v45.Size = v46(v47, v48(v49, 0))
	v_u_21.Visible = not p44
	v_u_22.Visible = p44
	if not p44 then
		v_u_12.close()
	end
	v_u_17.changed()
end
function v_u_16.stop() -- name: stop
	-- upvalues: (ref) v_u_28, (copy) v_u_50
	if v_u_28 then
		v_u_50(false)
	end
end
function v_u_16.toggle(p51) -- name: toggle
	-- upvalues: (ref) v_u_28, (copy) v_u_10, (copy) v_u_3, (copy) v_u_9, (ref) v_u_17
	if v_u_28 then
		local v52 = v_u_10.get(v_u_3)
		local v53 = v_u_10.find(v52, p51)
		if v53 then
			if table.find(v52.equipped, v53.id) == nil then
				v_u_28[p51] = not v_u_28[p51] and true or nil
				v_u_17.changed()
			else
				v_u_9.play("FailedSound")
				v_u_9.alert("Unequip a pet to sell it.")
			end
		else
			return
		end
	else
		return
	end
end
local function v_u_57() -- name: pickAll
	-- upvalues: (ref) v_u_28, (copy) v_u_10, (copy) v_u_3, (ref) v_u_25, (ref) v_u_17
	if v_u_28 then
		local v54 = v_u_10.get(v_u_3)
		local v55 = v_u_25.Text == "All"
		table.clear(v_u_28)
		if v55 then
			for _, v56 in v54.pets do
				if table.find(v54.equipped, v56.id) ~= nil then
					continue
				end
				v_u_28[v56.id] = true
			end
		end
		v_u_17.changed()
	end
end
local function v_u_79() -- name: sell
	-- upvalues: (ref) v_u_28, (copy) v_u_10, (copy) v_u_3, (copy) v_u_32, (copy) v_u_9, (copy) v_u_5, (copy) v_u_13, (copy) v_u_12, (copy) v_u_6, (ref) v_u_17, (copy) v_u_50
	if v_u_28 then
		local v58 = v_u_10.get(v_u_3)
		local v59 = v_u_32(v58)
		if #v59 == 0 then
			v_u_9.play("FailedSound")
			v_u_9.alert("Tap the pets you want to sell first.")
		else
			local v60 = {}
			local v_u_61 = {}
			local v62 = 0
			local v63 = 0
			local v64 = 0
			local v65 = 0
			for _, v66 in v58.teams do
				for _, v67 in v66.pets do
					v60[v67] = true
				end
			end
			for _, v68 in v59 do
				local v69 = v68.id
				table.insert(v_u_61, v69)
				local v70 = v_u_5.Pets[v68.name].price * v_u_5.SellShare
				v62 = v62 + math.floor(v70)
				v64 = v64 + (v68.variant == "" and 0 or 1)
				v65 = v65 + (v_u_13 <= v_u_5.rarityRank(v_u_5.Pets[v68.name].rarity) and 1 or 0)
				v63 = v63 + (v60[v68.id] and 1 or 0)
			end
			local v71 = {}
			if v64 > 0 then
				local v72 = ("%* Big"):format(v64)
				table.insert(v71, v72)
			end
			if v65 > 0 then
				local v73 = ("%* Legendary or rarer"):format(v65)
				table.insert(v71, v73)
			end
			if v63 > 0 then
				local v74 = ("%* in saved teams"):format(v63)
				table.insert(v71, v74)
			end
			local v75
			if #v71 > 0 then
				v75 = ("Includes %*!"):format((table.concat(v71, ", ")))
			else
				v75 = nil
			end
			local v76 = #v59 == 1 and "1 pet" or ("%* pets"):format(#v59)
			v_u_12.askMany(("Sell %*?"):format(v76), ("you get $%*"):format((v_u_6(v62))), v75, function()
				-- upvalues: (ref) v_u_17, (copy) v_u_61, (ref) v_u_50
				local v77 = {
					["ids"] = v_u_61
				}
				local v78 = v_u_17.request("sellMany", v77)
				if v78 and v78.ok then
					v_u_50(false)
				else
					v_u_17.changed()
				end
			end)
		end
	else
		return
	end
end
function v_u_16.init(p80, p81) -- name: init
	-- upvalues: (ref) v_u_17, (ref) v_u_18, (ref) v_u_19, (ref) v_u_20, (ref) v_u_21, (ref) v_u_22, (ref) v_u_23, (ref) v_u_24, (ref) v_u_25, (ref) v_u_26, (ref) v_u_27, (copy) v_u_8, (copy) v_u_50, (ref) v_u_28, (copy) v_u_57, (copy) v_u_16, (copy) v_u_79
	v_u_17 = p81
	v_u_18 = p80:WaitForChild("Grid")
	v_u_19 = v_u_18.Size.Y.Scale
	v_u_20 = p80:WaitForChild("SelectButton")
	v_u_21 = v_u_20:WaitForChild("Icon")
	v_u_22 = v_u_20:WaitForChild("TextLabel")
	v_u_23 = p80:WaitForChild("SelectBar")
	v_u_24 = v_u_23:WaitForChild("InfoLabel")
	local v82 = v_u_23:WaitForChild("AllButton")
	v_u_25 = v82:WaitForChild("TextLabel")
	v_u_26 = v_u_23:WaitForChild("SellButton")
	v_u_27 = {
		["gradient"] = v_u_26:FindFirstChildOfClass("UIGradient").Color,
		["stroke"] = v_u_26:FindFirstChildOfClass("UIStroke").Color
	}
	v_u_23.Visible = false
	v_u_20.Activated:Connect(function()
		-- upvalues: (ref) v_u_8, (ref) v_u_50, (ref) v_u_28
		v_u_8.click()
		v_u_50(v_u_28 == nil)
	end)
	v82.Activated:Connect(function()
		-- upvalues: (ref) v_u_8, (ref) v_u_57
		v_u_8.click()
		v_u_57()
	end)
	v_u_23:WaitForChild("CancelButton").Activated:Connect(function()
		-- upvalues: (ref) v_u_8, (ref) v_u_16
		v_u_8.click()
		v_u_16.stop()
	end)
	v_u_26.Activated:Connect(function()
		-- upvalues: (ref) v_u_8, (ref) v_u_79
		v_u_8.click()
		v_u_79()
	end)
end
return v_u_16