local v1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = v1.LocalPlayer
local v4 = v2:WaitForChild("Modules")
local v_u_5 = require(v4:WaitForChild("PetInfo"))
require(v4:WaitForChild("PrettyNumber"))
local v_u_6 = require(v4:WaitForChild("Abbreviate"))
local v7 = script.Parent.Parent
local v_u_8 = require(v7.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_9 = require(v7:WaitForChild("Fx"))
local v_u_10 = require(v7:WaitForChild("Data"))
local v_u_11 = require(v7:WaitForChild("Naming"))
local v_u_12 = require(script.Parent:WaitForChild("Grid"))
local v_u_13 = require(script.Parent:WaitForChild("SellConfirm"))
local v_u_14 = require(v7:WaitForChild("Petting"):WaitForChild("Love"))
local v_u_15 = ColorSequence.new(Color3.fromRGB(205, 200, 195), Color3.fromRGB(150, 145, 140))
local v_u_16 = Color3.fromRGB(95, 90, 85)
local v17 = {}
local v_u_18 = nil
local v_u_19 = nil
local v_u_20 = nil
local v_u_21 = nil
local v_u_22 = nil
local v_u_23 = nil
function v17.render(p24, p25) -- name: render
	-- upvalues: (copy) v_u_10, (ref) v_u_18, (copy) v_u_14, (copy) v_u_5, (ref) v_u_20, (copy) v_u_9, (copy) v_u_12, (copy) v_u_11, (copy) v_u_6, (ref) v_u_21, (copy) v_u_15, (ref) v_u_23, (ref) v_u_22, (copy) v_u_16
	local v26
	if p25 then
		v26 = v_u_10.find(p24, p25)
	else
		v26 = nil
	end
	local v27 = v_u_18:FindFirstChild("PickLabel")
	for _, v28 in v_u_18:GetChildren() do
		if not v28:IsA("GuiObject") or v28 == v27 then
			continue
		end
		v28.Visible = v26 ~= nil
	end
	v27.Visible = v26 == nil
	local v29 = v_u_14.renderBar
	local v30 = v_u_18:WaitForChild("LoveBar")
	local v31
	if v26 then
		v31 = v26.id
	else
		v31 = nil
	end
	v29(v30, v31)
	if v26 then
		local v32 = v_u_5.Pets[v26.name]
		local v33 = table.find(p24.equipped, v26.id) ~= nil
		local v34 = table.find(p24.arriving, v26.id) ~= nil
		if v_u_20 ~= v26.id then
			v_u_20 = v26.id
			v_u_9.showPet(v_u_18:FindFirstChild("Viewport"), v26.name)
			local v35 = v_u_18:FindFirstChild("RarityLabel")
			v35.Text = v32.rarity
			v_u_9.applyRarity(v35, v32.rarity)
		end
		v_u_18:FindFirstChild("NameLabel").Text = v_u_12.title(v26)
		v_u_18:FindFirstChild("SubLabel").Text = ("%* \194\183 Age %*"):format(v_u_11.speciesLine(v26.name, v26.gender), (v_u_5.age(v26.ageSeconds)))
		local v36 = v_u_18:FindFirstChild("BoostLabel")
		local v37
		if v26.variant == "Huge" then
			v37 = v_u_5.hugeLine(v26.name)
		else
			v37 = nil
		end
		v36.Text = v_u_5.describe(v26.name, v26.variant) .. (not v37 and "" or ("\n%*"):format(v37)) .. (v34 and "\n(on the way!)" or "")
		local v38 = #v36.Text > 30
		v36.Size = UDim2.fromScale(0.92, v38 and 0.12 or 0.075)
		v36.Position = UDim2.fromScale(0.5, v38 and 0.667 or 0.66)
		local v39 = v_u_5.capGroup(v26.name)
		local v40 = v_u_18:FindFirstChild("MaxLabel")
		v40.Visible = v_u_5.isMaxedFor(p24, v_u_5.maxedGroups(p24), v26.name, v26.id)
		v40.Text = v_u_5.capText(v39, p24)
		v_u_18:FindFirstChild("EquipButton"):FindFirstChild("TextLabel").Text = v33 and "Unequip" or "Equip"
		v_u_18:FindFirstChild("RenameButton"):FindFirstChild("TextLabel").Text = v26.named and "Rename" or "Name it"
		local v41 = v_u_18:FindFirstChild("SellButton"):FindFirstChild("TextLabel")
		local v42 = v32.price * v_u_5.SellShare
		v41.Text = v33 and "Equipped" or ("Sell $%*"):format((v_u_6((math.floor(v42)))))
		local v43 = v_u_21
		local v44
		if v33 then
			v44 = v_u_15
		else
			v44 = v_u_23.gradient
		end
		v43.Color = v44
		local v45 = v_u_22
		local v46
		if v33 then
			v46 = v_u_16
		else
			v46 = v_u_23.stroke
		end
		v45.Color = v46
	end
end
function v17.disarm() -- name: disarm
	-- upvalues: (copy) v_u_13
	v_u_13.close()
end
function v17.init(p47, p48) -- name: init
	-- upvalues: (ref) v_u_18, (ref) v_u_19, (ref) v_u_21, (ref) v_u_22, (ref) v_u_23, (copy) v_u_13, (copy) v_u_8, (copy) v_u_10, (copy) v_u_3, (copy) v_u_5, (copy) v_u_9, (copy) v_u_11, (copy) v_u_12, (copy) v_u_6
	v_u_18 = p47
	v_u_19 = p48
	local v49 = v_u_18:WaitForChild("SellButton")
	v_u_21 = v49:FindFirstChildOfClass("UIGradient")
	v_u_22 = v49:FindFirstChildOfClass("UIStroke")
	v_u_23 = {
		["gradient"] = v_u_21.Color,
		["stroke"] = v_u_22.Color
	}
	v_u_13.init(v_u_18.Parent)
	v_u_18:WaitForChild("EquipButton").Activated:Connect(function()
		-- upvalues: (ref) v_u_19, (ref) v_u_8, (ref) v_u_10, (ref) v_u_3, (ref) v_u_5, (ref) v_u_9
		local v50 = v_u_19.selected()
		if v50 then
			v_u_8.click()
			local v51 = v_u_10.get(v_u_3)
			local v52 = table.find(v51.equipped, v50) ~= nil
			local v53 = v_u_10.find(v51, v50)
			local v54
			if v53 then
				v54 = v_u_5.capGroup(v53.name)
			else
				v54 = v53
			end
			local v55 = not v52
			if v55 then
				if v54 == nil or #v51.equipped >= v51.slots then
					v55 = false
				else
					v55 = v_u_5.isMaxedFor(v51, v_u_5.maxedGroups(v51), v53.name, v53.id)
				end
			end
			v_u_19.request(v52 and "unequip" or "equip", v50)
			v_u_19.changed()
			if v55 and v54 then
				v_u_9.alert((("%*! This one won\'t add more."):format((v_u_5.capText(v54, v51)))))
			end
		end
	end)
	v_u_18:WaitForChild("RenameButton").Activated:Connect(function()
		-- upvalues: (ref) v_u_19, (ref) v_u_8, (ref) v_u_11
		local v56 = v_u_19.selected()
		if v56 then
			v_u_8.click()
			v_u_11.open(v56)
		end
	end)
	v_u_18:WaitForChild("SellButton").Activated:Connect(function()
		-- upvalues: (ref) v_u_19, (ref) v_u_8, (ref) v_u_10, (ref) v_u_3, (ref) v_u_9, (ref) v_u_12, (ref) v_u_5, (ref) v_u_6, (ref) v_u_13
		local v_u_57 = v_u_19.selected()
		if v_u_57 then
			v_u_8.click()
			local v58 = v_u_10.get(v_u_3)
			local v59 = v_u_10.find(v58, v_u_57)
			if v59 then
				if table.find(v58.equipped, v_u_57) then
					v_u_9.play("FailedSound")
					v_u_9.alert((("Unequip %* first to sell it."):format((v_u_12.title(v59)))))
				else
					local v60 = v_u_5.Pets[v59.name]
					local v61
					if v59.variant == "" then
						v61 = v60.rarity
					else
						v61 = ("%* %*"):format(v59.variant, v60.rarity)
					end
					local v62 = v_u_6
					local v63 = v60.price * v_u_5.SellShare
					local v64 = ("$%*"):format((v62((math.floor(v63)))))
					v_u_13.ask(v_u_12.title(v59), v61, v_u_9.rarityColor(v60.rarity), v64, function()
						-- upvalues: (ref) v_u_19, (copy) v_u_57
						v_u_19.request("sell", v_u_57)
						v_u_19.changed()
					end)
				end
			else
				return
			end
		else
			return
		end
	end)
end
return v17