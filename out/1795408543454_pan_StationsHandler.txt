local v_u_1 = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("Stations")
local v_u_2 = require(script.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_3 = require(script:WaitForChild("Finder"))
local v_u_4 = require(script:WaitForChild("PantryEntry"))
local v5 = {}
local v_u_6 = false
local function v_u_14(p7) -- name: pantryAdd
	-- upvalues: (ref) v_u_6, (copy) v_u_2, (copy) v_u_1
	if v_u_6 then
		return
	else
		v_u_6 = true
		local v8 = not p7 and function() end or v_u_2.pending(p7)
		local v9 = v_u_1.InvokeServer
		local v10 = v_u_1
		local v11, v12, v13 = pcall(v9, v10, "pantryAdd")
		v_u_6 = false
		v8()
		if v11 then
			if v12 == true then
				v_u_2.alert("In your Pantry: it waxes as soon as a station is free")
			elseif type(v13) == "string" then
				v_u_2.alert(v13)
			end
		else
			warn((("Pantry add failed: %*"):format(v12)))
			v_u_2.alert("Couldn\'t do that, try again!")
			return
		end
	end
end
function v5.init(_) -- name: init
	-- upvalues: (copy) v_u_3, (copy) v_u_4, (copy) v_u_14
	v_u_3.init()
	v_u_4.init({
		["pantryAdd"] = v_u_14,
		["freeCount"] = v_u_3.freeCount
	})
end
return v5