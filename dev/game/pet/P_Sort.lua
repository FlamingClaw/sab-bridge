local v1 = game:GetService("Players")
local v_u_2 = game:GetService("HttpService")
local v3 = game:GetService("ReplicatedStorage")
local v_u_4 = v1.LocalPlayer
local v_u_5 = require(v3:WaitForChild("Modules"):WaitForChild("PetInfo"))
local v_u_6 = v3:WaitForChild("Remotes"):WaitForChild("SaveSetting")
local v_u_7 = require(script.Parent.Parent.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_8 = {
	["MODES"] = {
		"Rarity",
		"Newest",
		"Type",
		"Name"
	}
}
local v_u_9 = v_u_8.MODES[1]
local v_u_10 = nil
local v_u_11 = false
function v_u_8.order(p12, p_u_13) -- name: order
	-- upvalues: (copy) v_u_5, (ref) v_u_9
	local v14 = table.clone(p12.pets)
	local v_u_15 = {}
	local v_u_16 = {}
	for v17, v18 in p12.pets do
		v_u_15[v18.id] = v17
	end
	for _, v19 in p12.equipped do
		v_u_16[v19] = true
	end
	table.sort(v14, function(p20, p21)
		-- upvalues: (copy) v_u_16, (ref) v_u_9, (copy) v_u_15, (ref) v_u_5, (copy) p_u_13
		local v22 = v_u_16[p20.id] == true
		if v22 == (v_u_16[p21.id] == true) then
			if v_u_9 == "Newest" then
				return v_u_15[p20.id] > v_u_15[p21.id]
			else
				if v_u_9 == "Type" then
					local v23 = v_u_5.Pets[p20.name]
					local v24 = not v23 and "" or v23.boost.kind
					local v25 = v_u_5.Pets[p21.name]
					local v26 = not v25 and "" or v25.boost.kind
					if v24 ~= v26 then
						return v24 < v26
					end
				elseif v_u_9 == "Name" then
					local v27 = string.lower(p_u_13(p20))
					local v28 = string.lower(p_u_13(p21))
					if v27 ~= v28 then
						return v27 < v28
					end
				end
				local v29 = v_u_5.Pets[p20.name]
				local v30 = not v29 and 0 or v_u_5.rarityRank(v29.rarity)
				local v31 = v_u_5.Pets[p21.name]
				local v32 = not v31 and 0 or v_u_5.rarityRank(v31.rarity)
				local v33
				if v30 == v32 then
					v33 = p20.variant ~= ""
					if v33 == (p21.variant ~= "") then
						v33 = nil
					end
				else
					v33 = v32 < v30
				end
				if v33 == nil then
					return v_u_15[p20.id] < v_u_15[p21.id]
				else
					return v33
				end
			end
		else
			return v22
		end
	end)
	return v14
end
local function v_u_40(p34) -- name: loadSaved
	-- upvalues: (copy) v_u_4, (ref) v_u_11, (copy) v_u_2, (copy) v_u_8, (ref) v_u_9, (ref) v_u_10
	local v35 = v_u_4:GetAttribute("SavedSettings")
	if v_u_11 or typeof(v35) ~= "string" then
		return
	else
		local v36 = v_u_2.JSONDecode
		local v37 = v_u_2
		local v38, v39 = pcall(v36, v37, v35)
		if v38 then
			if typeof(v39) == "table" and (table.find(v_u_8.MODES, v39.PetSort) and v39.PetSort ~= v_u_9) then
				v_u_9 = v39.PetSort
				v_u_10.Text = ("Sort: %*"):format(v_u_9)
				p34()
			end
		else
			warn((("[PetHandler.Panel.Sort] couldn\'t read saved settings: %*"):format(v39)))
		end
	end
end
function v_u_8.init(p41, p_u_42) -- name: init
	-- upvalues: (ref) v_u_10, (ref) v_u_9, (copy) v_u_40, (copy) v_u_4, (copy) v_u_7, (copy) v_u_8, (ref) v_u_11, (copy) v_u_6
	v_u_10 = p41:WaitForChild("TextLabel")
	v_u_10.Text = ("Sort: %*"):format(v_u_9)
	v_u_40(p_u_42)
	v_u_4:GetAttributeChangedSignal("SavedSettings"):Connect(function()
		-- upvalues: (ref) v_u_40, (copy) p_u_42
		v_u_40(p_u_42)
	end)
	p41.Activated:Connect(function()
		-- upvalues: (ref) v_u_7, (ref) v_u_8, (ref) v_u_9, (ref) v_u_11, (ref) v_u_10, (ref) v_u_6, (copy) p_u_42
		v_u_7.click()
		local v43 = table.find(v_u_8.MODES, v_u_9) or 0
		v_u_9 = v_u_8.MODES[v43 % #v_u_8.MODES + 1]
		v_u_11 = true
		v_u_10.Text = ("Sort: %*"):format(v_u_9)
		v_u_6:FireServer("PetSort", v_u_9)
		p_u_42()
	end)
end
return v_u_8