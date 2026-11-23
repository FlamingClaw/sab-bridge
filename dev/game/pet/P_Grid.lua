local v1 = game:GetService("ReplicatedStorage")
local v_u_2 = require(v1:WaitForChild("Modules"):WaitForChild("PetInfo"))
local v_u_3 = v1:WaitForChild("Assets"):WaitForChild("PetTemplates"):WaitForChild("PetCard")
local v_u_4 = v1:WaitForChild("Assets"):WaitForChild("PetTemplates"):WaitForChild("EmptySlot")
local v5 = script.Parent.Parent
local v_u_6 = require(v5.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_7 = require(v5:WaitForChild("Fx"))
local v_u_8 = require(script.Parent:WaitForChild("Sort"))
local v_u_9 = Color3.fromRGB(255, 190, 60)
local v_u_10 = Color3.fromRGB(214, 186, 152)
local v_u_11 = Color3.fromRGB(80, 190, 80)
local v_u_12 = Color3.fromRGB(30, 100, 35)
local v_u_13 = Color3.fromRGB(150, 130, 110)
local v_u_14 = {}
local v_u_15 = nil
local v_u_16 = nil
local v_u_17 = nil
local v_u_18 = {}
local v_u_19 = nil
local v_u_20 = nil
local v_u_21 = nil
local v_u_22 = {}
local v_u_23 = nil
function v_u_14.title(p24) -- name: title
	-- upvalues: (copy) v_u_2
	local v25 = p24.nickname
	if typeof(v25) == "string" and p24.nickname ~= "" then
		return p24.nickname
	else
		return (p24.variant == "" and "" or ("%* "):format(p24.variant)) .. v_u_2.Pets[p24.name].displayName
	end
end
local function v_u_29(p26) -- name: tint
	-- upvalues: (copy) v_u_7
	local v27 = v_u_7.rarityColor(p26)
	local v28 = Color3.new(1, 1, 1):Lerp(v27, 0.22)
	return ColorSequence.new(Color3.new(1, 1, 1), v28)
end
local function v_u_35(p_u_30) -- name: newCard
	-- upvalues: (copy) v_u_2, (copy) v_u_3, (copy) v_u_29, (copy) v_u_7, (ref) v_u_19, (copy) v_u_6, (ref) v_u_21
	local v31 = v_u_2.Pets[p_u_30.name]
	local v32 = v_u_3:Clone()
	v32.Name = ("Pet%*"):format(p_u_30.id)
	v32:FindFirstChild("RarityGradient").Color = v_u_29(v31.rarity)
	local v33 = v32:FindFirstChild("NameLabel")
	v_u_7.applyRarity(v33, v31.rarity)
	local v34 = v32:FindFirstChild("Variant")
	v34.Visible = p_u_30.variant ~= ""
	v34.Text = string.upper(p_u_30.variant)
	v32.Parent = v_u_19
	v_u_7.showPet(v32:FindFirstChild("Viewport"), p_u_30.name)
	v_u_6.bindTap(v32, function()
		-- upvalues: (ref) v_u_6, (ref) v_u_21, (copy) p_u_30
		v_u_6.click()
		v_u_21(p_u_30.id)
	end)
	return {
		["button"] = nil,
		["border"] = nil,
		["check"] = nil,
		["nameLabel"] = nil,
		["walking"] = nil,
		["maxBadge"] = nil,
		["mark"] = nil,
		["shade"] = nil,
		["equipped"] = false,
		["button"] = v32,
		["border"] = v32:FindFirstChild("Border"),
		["check"] = v32:FindFirstChild("Check"),
		["nameLabel"] = v33,
		["walking"] = v32:FindFirstChild("Walking"),
		["maxBadge"] = v32:FindFirstChild("MaxBadge"),
		["mark"] = v32:FindFirstChild("SelectMark"),
		["shade"] = v32:FindFirstChild("LockShade")
	}
end
local function v_u_40() -- name: fitRow
	-- upvalues: (ref) v_u_16, (ref) v_u_17
	local v36 = 0
	for _, v37 in v_u_16:GetChildren() do
		if not (v37:IsA("GuiObject") and v37.Visible) then
			continue
		end
		v36 = v36 + 1
	end
	local v38 = (1 - (v36 - 1) * 0.02) / math.max(v36, 1)
	local v39 = math.min(0.18, v38)
	v_u_17.CellSize = UDim2.fromScale(v39, v39)
end
local function v_u_47(p41) -- name: fillEmpty
	-- upvalues: (copy) v_u_18, (copy) v_u_4, (ref) v_u_16, (copy) v_u_40
	local v42 = p41.slots - #p41.equipped
	local v43 = math.max(0, v42)
	for v44 = #v_u_18 + 1, v43 do
		local v45 = v_u_4:Clone()
		v45.LayoutOrder = v44 + 900000
		v45.Parent = v_u_16
		v_u_18[v44] = v45
	end
	for v46 = #v_u_18, v43 + 1, -1 do
		v_u_18[v46]:Destroy()
		v_u_18[v46] = nil
	end
	v_u_40()
end
function v_u_14.paint(p48) -- name: paint
	-- upvalues: (copy) v_u_22, (ref) v_u_23, (copy) v_u_11, (copy) v_u_10, (copy) v_u_12, (copy) v_u_13, (copy) v_u_9
	for v49, v50 in v_u_22 do
		if v_u_23 then
			local v51 = v_u_23[v49] == true
			local v52 = v50.border
			local v53
			if v51 then
				v53 = v_u_11
			else
				v53 = v_u_10
			end
			v52.Color = v53
			v50.border.Thickness = v51 and 0.05 or 0.012
			v50.mark.Visible = not v50.equipped
			v50.mark.Text = v51 and "\226\156\147" or ""
			local v54 = v50.mark
			local v55
			if v51 then
				v55 = v_u_11
			else
				v55 = Color3.new(1, 1, 1)
			end
			v54.BackgroundColor3 = v55
			local v56 = v50.mark:FindFirstChildOfClass("UIStroke")
			local v57
			if v51 then
				v57 = v_u_12
			else
				v57 = v_u_13
			end
			v56.Color = v57
			v50.shade.Visible = v50.equipped
		else
			local v58 = v49 == p48
			local v59 = v50.border
			local v60
			if v58 then
				v60 = v_u_9
			else
				v60 = v_u_10
			end
			v59.Color = v60
			v50.border.Thickness = v58 and 0.02 or 0.012
			v50.mark.Visible = false
			v50.shade.Visible = false
		end
	end
end
function v_u_14.setPicking(p61) -- name: setPicking
	-- upvalues: (ref) v_u_23
	v_u_23 = p61
end
function v_u_14.render(p62, p63) -- name: render
	-- upvalues: (copy) v_u_22, (ref) v_u_20, (copy) v_u_2, (copy) v_u_8, (copy) v_u_14, (copy) v_u_35, (ref) v_u_16, (ref) v_u_19, (copy) v_u_47
	local v64 = {}
	for _, v65 in p62.pets do
		v64[v65.id] = true
	end
	for v66, v67 in v_u_22 do
		if v64[v66] then
			continue
		end
		v67.button:Destroy()
		v_u_22[v66] = nil
	end
	v_u_20.Visible = #p62.pets == 0
	local v68 = v_u_2.maxedGroups(p62)
	for v69, v70 in v_u_8.order(p62, v_u_14.title) do
		local v71 = v_u_22[v70.id]
		if not v71 then
			v71 = v_u_35(v70)
			v_u_22[v70.id] = v71
		end
		v71.button.LayoutOrder = v69
		v71.nameLabel.Text = v_u_14.title(v70)
		v71.equipped = table.find(p62.equipped, v70.id) ~= nil
		local v72
		if v71.equipped then
			v72 = v_u_16
		else
			v72 = v_u_19
		end
		if v71.button.Parent ~= v72 then
			v71.button.Parent = v72
		end
		v71.check.Visible = v71.equipped
		v71.walking.Visible = table.find(p62.arriving, v70.id) ~= nil
		v71.maxBadge.Visible = v_u_2.isMaxedFor(p62, v68, v70.name, v70.id)
	end
	v_u_47(p62)
	v_u_14.paint(p63)
end
function v_u_14.init(p73, p74, p75) -- name: init
	-- upvalues: (ref) v_u_15, (ref) v_u_16, (ref) v_u_17, (copy) v_u_40, (ref) v_u_19, (ref) v_u_20, (ref) v_u_21
	v_u_15 = p73
	v_u_16 = p73:WaitForChild("EquippedRow")
	v_u_17 = v_u_16:WaitForChild("UIGridLayout")
	v_u_16:WaitForChild("MoreSpace"):GetPropertyChangedSignal("Visible"):Connect(v_u_40)
	v_u_19 = p73:WaitForChild("PetRow")
	v_u_20 = p74
	v_u_21 = p75
end
return v_u_14