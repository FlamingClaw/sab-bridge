local v_u_1 = game:GetService("MarketplaceService")
local v2 = game:GetService("Players")
local v3 = game:GetService("ReplicatedStorage"):WaitForChild("Modules")
local v_u_4 = require(v3:WaitForChild("PetInfo"))
local v_u_5 = require(v3:WaitForChild("ShopProducts"))
local v_u_6 = require(script.Parent.Parent:WaitForChild("Fx"))
local v_u_7 = v2.LocalPlayer
local v_u_29 = {
	["canBuyEquip"] = function() -- name: canBuyEquip
		-- upvalues: (copy) v_u_4, (copy) v_u_7
		return v_u_4.equipBought(v_u_7) < v_u_4.EquipSlots.max
	end,
	["canBuyBag"] = function() -- name: canBuyBag
		-- upvalues: (copy) v_u_4, (copy) v_u_7
		return v_u_4.nextSpacePass(v_u_7, "owned") ~= nil
	end,
	["prompt"] = function(p8) -- name: prompt
		-- upvalues: (copy) v_u_29, (copy) v_u_6, (copy) v_u_1, (copy) v_u_7, (copy) v_u_5, (copy) v_u_4
		if p8 == "equip" then
			if v_u_29.canBuyEquip() then
				local v9 = v_u_1.PromptProductPurchase
				local v10 = v_u_1
				local v11 = v_u_7
				local v12 = v_u_5[v_u_4.EquipSlots.product]
				local v13, v14 = pcall(v9, v10, v11, v12)
				if not v13 then
					print((("Panel.Space: couldn\'t prompt the pet equip product: %*"):format(v14)))
				end
			else
				v_u_6.alert("You have every pet slot!")
			end
		else
			local v15 = v_u_4.nextSpacePass(v_u_7, p8)
			if v15 then
				local v16 = v_u_1.PromptGamePassPurchase
				local v17 = v_u_1
				local v18 = v_u_7
				local v19 = v_u_5[v15.product]
				local v20, v21 = pcall(v16, v17, v18, v19)
				if not v20 then
					print((("Panel.Space: couldn\'t prompt %*: %*"):format(v15.product, v21)))
				end
			else
				v_u_6.alert("Your pet bag is as big as it gets!")
			end
		end
	end,
	["init"] = function() -- name: init
		-- upvalues: (copy) v_u_1, (copy) v_u_7, (copy) v_u_4, (copy) v_u_5, (copy) v_u_6
		v_u_1.PromptGamePassPurchaseFinished:Connect(function(p22, p23, p24)
			-- upvalues: (ref) v_u_7, (ref) v_u_4, (ref) v_u_5, (ref) v_u_6
			if p22 == v_u_7 and p24 then
				for _, v25 in v_u_4.SpacePasses do
					if v_u_5[v25.product] ~= p23 then
						continue
					end
					v_u_6.alert("More room for pets! \240\159\144\190")
					return
				end
			end
		end)
		v_u_1.PromptProductPurchaseFinished:Connect(function(p26, p27, p28)
			-- upvalues: (ref) v_u_7, (ref) v_u_5, (ref) v_u_4, (ref) v_u_6
			if p26 == v_u_7.UserId and (p28 and p27 == v_u_5[v_u_4.EquipSlots.product]) then
				v_u_6.alert("One more pet slot! \240\159\144\190")
			end
		end)
	end
}
return v_u_29