local v1 = game:GetService("Players")
local v2 = game:GetService("ReplicatedStorage")
local v_u_3 = v1.LocalPlayer
local v_u_4 = require(v2:WaitForChild("Modules"):WaitForChild("BoardHideConfig"))
local v_u_5 = require(script:WaitForChild("Confirm"))
local v_u_18 = {
	["CHOICES"] = { "Shown", "Hidden" },
	["isOn"] = function() -- name: isOn
		-- upvalues: (copy) v_u_3
		return v_u_3:GetAttribute("BoardHideOn") == true
	end,
	["available"] = function() -- name: available
		-- upvalues: (copy) v_u_3, (copy) v_u_18
		return v_u_3:GetAttribute("BoardHideEver") == true and true or v_u_18.isOn()
	end,
	["description"] = function() -- name: description
		-- upvalues: (copy) v_u_18, (copy) v_u_3, (copy) v_u_4
		local v6 = v_u_18.isOn() and "You\'re hidden from Top Stacks and Most Money" or "Take yourself off Top Stacks and Most Money"
		local v7 = v_u_3:GetAttribute("BoardHideAt")
		local v8 = ((typeof(v7) ~= "number" or v7 <= 0) and 0 or v7 + v_u_4.COOLDOWN) - workspace:GetServerTimeNow()
		local v9 = math.max(0, v8)
		if v9 > 0 then
			v6 = v6 .. (" (change in %*)"):format((v_u_4.formatLeft(v9)))
		end
		return v6
	end,
	["tap"] = function() -- name: tap
		-- upvalues: (copy) v_u_3, (copy) v_u_4, (copy) v_u_5, (copy) v_u_18
		local v10 = v_u_3:GetAttribute("BoardHideAt")
		local v11 = ((typeof(v10) ~= "number" or v10 <= 0) and 0 or v10 + v_u_4.COOLDOWN) - workspace:GetServerTimeNow()
		local v12 = math.max(0, v11)
		if v12 > 0 then
			local v13 = v_u_5.notice
			local v14 = v_u_18.isOn()
			local v15 = v_u_3:GetAttribute("BoardHideAt")
			v13(v14, v12, (typeof(v15) ~= "number" or v15 <= 0) and 0 or v15 + v_u_4.COOLDOWN)
		else
			v_u_5.open(not v_u_18.isOn())
		end
	end,
	["init"] = function(p_u_16) -- name: init
		-- upvalues: (copy) v_u_5, (copy) v_u_3
		v_u_5.init()
		for _, v17 in { "BoardHideEver", "BoardHideOn", "BoardHideAt" } do
			v_u_3:GetAttributeChangedSignal(v17):Connect(p_u_16)
		end
		task.spawn(function()
			-- upvalues: (copy) p_u_16
			while true do
				task.wait(30)
				p_u_16()
			end
		end)
		p_u_16()
	end
}
return v_u_18