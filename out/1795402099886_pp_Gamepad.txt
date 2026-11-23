local v_u_1 = game:GetService("ContextActionService")
local v_u_2 = game:GetService("GuiService")
local v3 = script.Parent
local v_u_4 = require(v3.Parent.Parent:WaitForChild("ShopHandler"):WaitForChild("GamepadFocus"))
local v_u_5 = require(v3:WaitForChild("SellConfirm"))
local v_u_6 = require(v3:WaitForChild("Teams"))
local v_u_7 = require(v3:WaitForChild("Fuse"))
local v_u_8 = require(v3:WaitForChild("MultiSell"))
return {
	["init"] = function(p_u_9) -- name: init
		-- upvalues: (copy) v_u_5, (copy) v_u_6, (copy) v_u_7, (copy) v_u_4, (copy) v_u_1, (copy) v_u_8, (copy) v_u_2
		local v_u_10 = {
			[p_u_9:WaitForChild("SellOverlay")] = v_u_5.close,
			[p_u_9:WaitForChild("TeamsOverlay")] = v_u_6.close,
			[p_u_9:WaitForChild("FuseOverlay")] = v_u_7.close
		}
		for v11, v12 in v_u_10 do
			v_u_4.watch(v11, v12, {
				["parent"] = p_u_9
			})
		end
		v_u_1:BindActionAtPriority("PetsGamepadBack", function(_, p13)
			-- upvalues: (copy) p_u_9, (ref) v_u_8, (copy) v_u_10, (ref) v_u_2
			if p13 ~= Enum.UserInputState.Begin or not (p_u_9.Visible and v_u_8.active()) then
				return Enum.ContextActionResult.Pass
			end
			for v14 in v_u_10 do
				if not v14.Visible then
					continue
				end
				return Enum.ContextActionResult.Pass
			end
			local v15 = v_u_2.SelectedObject
			if v15 and not v15:IsDescendantOf(p_u_9) then
				return Enum.ContextActionResult.Pass
			end
			v_u_8.stop()
			return Enum.ContextActionResult.Sink
		end, false, Enum.ContextActionPriority.Medium.Value + 1, Enum.KeyCode.ButtonB)
	end
}