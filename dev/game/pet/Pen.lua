local v_u_1 = game:GetService("HttpService")
local v2 = game:GetService("ReplicatedStorage")
local v3 = v2:WaitForChild("Modules")
local v_u_4 = require(v3:WaitForChild("PetInfo"))
local v_u_5 = require(v3:WaitForChild("ShopProducts"))
local v_u_6 = v2:WaitForChild("PetMeadowSpawns")
local v_u_7 = v2:WaitForChild("Remotes"):WaitForChild("PetRequest")
local v_u_8 = require(script.Parent.Parent.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_9 = require(script.Parent:WaitForChild("Lines"))
local v_u_63 = {
	["wishes"] = function() -- name: wishes
		-- upvalues: (copy) v_u_6, (copy) v_u_1, (copy) v_u_4
		local v10 = v_u_6:GetAttribute("Wishes")
		if typeof(v10) ~= "string" then
			return {}
		end
		local v11 = v_u_1.JSONDecode
		local v12 = v_u_1
		local v13, v14 = pcall(v11, v12, v10)
		if not v13 or typeof(v14) ~= "table" then
			warn((("[PetHandler.Dialog.Pen] bad Wishes attribute: %*"):format(v14)))
			return {}
		end
		local v15 = workspace:GetServerTimeNow()
		local v16 = {}
		for v17, v18 in v14 do
			if typeof(v18) ~= "number" or (v15 >= v18 or not v_u_4.Pets[v17]) then
				continue
			end
			v16[v17] = v18
		end
		return v16
	end,
	["stacks"] = function() -- name: stacks
		-- upvalues: (copy) v_u_6, (copy) v_u_1, (copy) v_u_63
		local v19 = v_u_6:GetAttribute("WishStacks")
		local v20 = {}
		if typeof(v19) == "string" then
			local v21 = v_u_1.JSONDecode
			local v22 = v_u_1
			local v23, v24 = pcall(v21, v22, v19)
			if v23 and typeof(v24) == "table" then
				v20 = v24
			else
				warn((("[PetHandler.Dialog.Pen] bad WishStacks attribute: %*"):format(v24)))
			end
		end
		local v25 = {}
		for v26 in v_u_63.wishes() do
			local v27 = v20[v26]
			v25[v26] = typeof(v27) ~= "number" and 1 or v20[v26]
		end
		return v25
	end,
	["active"] = function(p28) -- name: active
		-- upvalues: (copy) v_u_63
		local v29 = v_u_63.stacks()
		if p28 then
			v29[p28] = (v29[p28] or 0) + 1
		end
		return v29
	end,
	["percent"] = function(p30) -- name: percent
		local v31 = p30 * 100
		if v31 >= 10 then
			return ("%*%%"):format((math.round(v31)))
		elseif v31 >= 1 then
			local v32 = v31 * 10
			return ("%*%%"):format(math.round(v32) / 10)
		else
			local v33 = v31 * 100
			return ("%*%%"):format(math.round(v33) / 100)
		end
	end,
	["every"] = function(p34) -- name: every
		-- upvalues: (copy) v_u_4
		local v35 = (v_u_4.Spawn.intervalMin + v_u_4.Spawn.intervalMax) / 2 / math.max(p34, 1e-6)
		if v35 < 5400 then
			local v36 = v35 / 60
			local v37 = math.round(v36)
			return ("every ~%* min"):format((math.max(1, v37)))
		elseif v35 < 172800 then
			local v38 = v35 / 3600
			return ("every ~%* h"):format((math.round(v38)))
		else
			local v39 = v35 / 86400
			return ("every ~%* days"):format((math.round(v39)))
		end
	end,
	["rarityOdds"] = function() -- name: rarityOdds
		-- upvalues: (copy) v_u_4, (copy) v_u_63
		local v40 = {}
		for v41, v42 in v_u_4.spawnOdds(v_u_63.active()) do
			local v43 = v_u_4.Pets[v41].rarity
			v40[v43] = (v40[v43] or 0) + v42
		end
		return v40
	end,
	["canRestock"] = function() -- name: canRestock
		-- upvalues: (copy) v_u_5, (copy) v_u_8
		local v44 = v_u_5.PetRestock
		local v45
		if typeof(v44) == "number" then
			v45 = v44 ~= 0
		else
			v45 = false
		end
		if v45 then
			v45 = not v_u_8.paidRandomRestricted()
		end
		return v45
	end,
	["canWish"] = function() -- name: canWish
		return true
	end,
	["wishProduct"] = function(p46, p47) -- name: wishProduct
		-- upvalues: (copy) v_u_5
		if not p47 then
			return v_u_5.PetWishRarity[p46]
		end
		local v48 = v_u_5.PetWishStackRarity
		if v48 then
			v48 = v48[p46]
		end
		return v48
	end,
	["canWishRobux"] = function(p49, p50) -- name: canWishRobux
		-- upvalues: (copy) v_u_63, (copy) v_u_8
		local v51 = v_u_63.wishProduct(p49, p50)
		local v52
		if typeof(v51) == "number" then
			v52 = v51 ~= 0
		else
			v52 = false
		end
		if v52 then
			v52 = not v_u_8.paidRandomRestricted()
		end
		return v52
	end,
	["restock"] = function(p53, p54) -- name: restock
		-- upvalues: (copy) v_u_8, (copy) v_u_5, (copy) v_u_9, (copy) v_u_63, (copy) v_u_7
		local v55 = v_u_8.getPrice(v_u_5.PetRestock)
		local v56
		if v55 then
			v56 = ("%* %*"):format(v_u_9.CHOICE_RESTOCK_BUY, v55)
		else
			v56 = v_u_9.CHOICE_RESTOCK_BUY
		end
		p54(v_u_63.rarityOdds())
		local v57 = p53(v_u_9.RESTOCK_LINE, { v56, v_u_9.CHOICE_BACK })
		p54(nil)
		if v57 == 1 then
			local v58 = v_u_7.InvokeServer
			local v59 = v_u_7
			local v60, v61 = pcall(v58, v59, "restock")
			if v60 then
				local v62
				if typeof(v61) == "table" then
					v62 = v61.ok == true
				else
					v62 = false
				end
				return v62
			else
				warn((("[PetHandler.Dialog.Pen] restock failed: %*"):format(v61)))
				return false
			end
		else
			return false
		end
	end
}
return v_u_63