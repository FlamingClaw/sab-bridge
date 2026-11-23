local v1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = v1.LocalPlayer
local v4 = v_u_3:WaitForChild("PlayerGui"):WaitForChild("MainGui")
local v_u_5 = v2:WaitForChild("Remotes"):WaitForChild("PetRequest")
local v_u_6 = require(script.Parent.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_7 = require(script.Parent:WaitForChild("Fx"))
local v_u_8 = require(script.Parent:WaitForChild("Data"))
local v_u_9 = require(script:WaitForChild("Grid"))
local v_u_10 = require(script:WaitForChild("Detail"))
local v_u_11 = require(script:WaitForChild("Space"))
local v_u_12 = require(script:WaitForChild("Teams"))
local v_u_13 = require(script:WaitForChild("Fuse"))
local v_u_14 = require(script:WaitForChild("MultiSell"))
local v_u_15 = require(script:WaitForChild("Sort"))
local v_u_16 = v4:WaitForChild("PetsGui")
local v_u_17 = v_u_16:WaitForChild("Grid")
local v_u_18 = v_u_17:WaitForChild("EquippedRow"):WaitForChild("MoreSpace")
local v_u_19 = v_u_16:WaitForChild("EmptyLabel")
local v_u_20 = v_u_16:WaitForChild("Detail")
local v21 = v_u_16:WaitForChild("BagPill")
local v_u_22 = v21:WaitForChild("CountLabel")
local v_u_23 = v21:WaitForChild("MoreBagButton")
local v_u_24 = v_u_17:WaitForChild("EquippedLabel")
local v_u_25 = v_u_16:WaitForChild("EquipBestButton")
local v_u_26 = v_u_16:WaitForChild("TeamsButton")
local v_u_27 = v_u_26:WaitForChild("TextLabel")
local v_u_28 = v_u_16:WaitForChild("FuseButton")
local v_u_29 = v4:WaitForChild("PetsButton")
local v_u_30 = {}
local v_u_31 = nil
local v_u_32 = nil
local v_u_33 = false
local function v_u_34()
	return nil
end
local function v_u_43(p35, p36) -- name: request
	-- upvalues: (ref) v_u_33, (ref) v_u_34, (copy) v_u_6, (copy) v_u_5, (copy) v_u_7
	if v_u_33 then
		return nil
	else
		v_u_33 = true
		local v37 = v_u_34()
		local v38 = not v37 and function() end or v_u_6.pending(v37)
		local v39 = v_u_5.InvokeServer
		local v40 = v_u_5
		local v41, v42 = pcall(v39, v40, p35, p36)
		v_u_33 = false
		v38()
		if not v41 then
			warn((("Pet %* failed: %*"):format(p35, v42)))
			v42 = {
				["ok"] = false,
				["reason"] = "Couldn\'t do that, try again!"
			}
		end
		if typeof(v42) == "table" and v42.ok then
			if v42.text then
				v_u_7.alert(v42.text)
			end
			return v42
		else
			v_u_7.play("FailedSound")
			if typeof(v42) == "table" and v42.reason then
				v_u_7.alert(v42.reason)
			end
			if typeof(v42) == "table" then
				return v42
			else
				return nil
			end
		end
	end
end
local function v_u_46(p44) -- name: renderCounts
	-- upvalues: (copy) v_u_18, (copy) v_u_11, (copy) v_u_24, (copy) v_u_12, (copy) v_u_27, (copy) v_u_22, (copy) v_u_23
	v_u_18.Visible = v_u_11.canBuyEquip()
	v_u_24.Text = ("Equipped (%*/%*)"):format(#p44.equipped, p44.slots)
	local _, v45 = v_u_12.current(p44)
	v_u_27.Text = v45 or "Teams"
	v_u_22.Text = ("Pets %*/%*"):format(#p44.pets, p44.maxOwned)
	v_u_23.Visible = v_u_11.canBuyBag()
end
v_u_30.promptSpace = v_u_11.prompt
local function v_u_48(p47) -- name: select
	-- upvalues: (copy) v_u_14, (ref) v_u_32, (copy) v_u_10, (copy) v_u_9, (copy) v_u_8, (copy) v_u_3
	if v_u_14.active() then
		v_u_14.toggle(p47)
		return
	elseif p47 ~= v_u_32 then
		v_u_32 = p47
		v_u_10.disarm()
		v_u_9.paint(v_u_32)
		v_u_10.render(v_u_8.get(v_u_3), v_u_32)
	end
end
function v_u_30.render() -- name: render
	-- upvalues: (ref) v_u_31, (copy) v_u_8, (copy) v_u_3, (ref) v_u_32, (copy) v_u_46, (copy) v_u_14, (copy) v_u_9, (copy) v_u_10, (copy) v_u_12, (copy) v_u_13
	if v_u_31 and v_u_31.isOpen() then
		local v49 = v_u_8.get(v_u_3)
		if v_u_32 and not v_u_8.find(v49, v_u_32) then
			v_u_32 = nil
		end
		v_u_46(v49)
		v_u_14.render(v49)
		v_u_9.render(v49, v_u_32)
		v_u_10.render(v49, v_u_32)
		v_u_12.render(v49)
		v_u_13.render(v49)
	end
end
function v_u_30.open() -- name: open
	-- upvalues: (ref) v_u_31, (copy) v_u_30
	if v_u_31 and not v_u_31.isOpen() then
		v_u_31.open()
		v_u_30.render()
	end
end
function v_u_30.init() -- name: init
	-- upvalues: (ref) v_u_31, (copy) v_u_6, (copy) v_u_16, (ref) v_u_34, (copy) v_u_9, (copy) v_u_17, (copy) v_u_19, (copy) v_u_48, (copy) v_u_15, (copy) v_u_30, (copy) v_u_11, (copy) v_u_12, (copy) v_u_43, (copy) v_u_10, (copy) v_u_20, (ref) v_u_32, (copy) v_u_14, (copy) v_u_13, (copy) v_u_29, (copy) v_u_8, (copy) v_u_3, (copy) v_u_25, (copy) v_u_26, (copy) v_u_28, (copy) v_u_18, (copy) v_u_23, (copy) v_u_22
	v_u_31 = v_u_6.newPanel("Pets", v_u_16)
	v_u_34 = v_u_6.pressTracker(v_u_16)
	v_u_9.init(v_u_17, v_u_19, v_u_48)
	v_u_15.init(v_u_16:WaitForChild("SortButton"), v_u_30.render)
	v_u_11.init()
	local v50 = {
		["request"] = v_u_43,
		["changed"] = function() -- name: changed
			-- upvalues: (ref) v_u_30
			v_u_30.render()
		end
	}
	v_u_12.init(v_u_16, v50)
	v_u_10.init(v_u_20, {
		["selected"] = function() -- name: selected
			-- upvalues: (ref) v_u_32
			return v_u_32
		end,
		["request"] = v_u_43,
		["changed"] = v_u_30.render
	})
	local v51 = {
		["request"] = v_u_43,
		["changed"] = function() -- name: changed
			-- upvalues: (ref) v_u_30
			v_u_30.render()
		end
	}
	v_u_14.init(v_u_16, v51)
	local v53 = {
		["request"] = v_u_43,
		["select"] = function(p52) -- name: select
			-- upvalues: (ref) v_u_48, (ref) v_u_30
			v_u_48(p52)
			v_u_30.render()
		end
	}
	v_u_13.init(v_u_16, v53)
	require(script:WaitForChild("Gamepad")).init(v_u_16)
	v_u_29.Activated:Connect(function()
		-- upvalues: (ref) v_u_6, (ref) v_u_31, (ref) v_u_30
		v_u_6.click()
		v_u_31.toggle()
		v_u_30.render()
	end)
	v_u_16:GetPropertyChangedSignal("Visible"):Connect(function()
		-- upvalues: (ref) v_u_16, (ref) v_u_10, (ref) v_u_32, (ref) v_u_8, (ref) v_u_3, (ref) v_u_30, (ref) v_u_14
		if v_u_16.Visible then
			v_u_10.disarm()
			if not v_u_32 then
				local v54 = v_u_8.get(v_u_3)
				local v55
				if #v54.pets > 0 then
					v55 = v54.equipped[1] or v54.pets[1].id
				else
					v55 = nil
				end
				v_u_32 = v55
			end
			v_u_30.render()
		else
			v_u_14.stop()
		end
	end)
	v_u_3:GetAttributeChangedSignal("PetsData"):Connect(function()
		-- upvalues: (ref) v_u_30
		v_u_30.render()
	end)
	v_u_25.Activated:Connect(function()
		-- upvalues: (ref) v_u_6, (ref) v_u_43, (ref) v_u_30
		v_u_6.click()
		v_u_43("equipBest")
		v_u_30.render()
	end)
	v_u_26.Activated:Connect(function()
		-- upvalues: (ref) v_u_6, (ref) v_u_10, (ref) v_u_14, (ref) v_u_12
		v_u_6.click()
		v_u_10.disarm()
		v_u_14.stop()
		v_u_12.open()
	end)
	v_u_28.Activated:Connect(function()
		-- upvalues: (ref) v_u_6, (ref) v_u_10, (ref) v_u_14, (ref) v_u_13
		v_u_6.click()
		v_u_10.disarm()
		v_u_14.stop()
		v_u_13.open()
	end)
	v_u_18.Activated:Connect(function()
		-- upvalues: (ref) v_u_6, (ref) v_u_30
		v_u_6.click()
		v_u_30.promptSpace("equip")
	end)
	v_u_23.Activated:Connect(function()
		-- upvalues: (ref) v_u_6, (ref) v_u_30
		v_u_6.click()
		v_u_30.promptSpace("owned")
	end)
	v_u_6.bindTap(v_u_22, function()
		-- upvalues: (ref) v_u_6, (ref) v_u_30
		v_u_6.click()
		v_u_30.promptSpace("owned")
	end)
end
return v_u_30