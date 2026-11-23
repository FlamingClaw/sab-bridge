local v_u_1 = game:GetService("GuiService")
local v2 = script.Parent.Parent
local v_u_3 = require(v2.Parent:WaitForChild("ShopHandler"):WaitForChild("Util"))
local v_u_4 = {}
local v_u_5 = nil
local v_u_6 = nil
local v_u_7 = nil
local v_u_8 = nil
local v_u_9 = {
	["text"] = "",
	["color"] = nil,
	["color"] = Color3.new()
}
local v_u_10 = Color3.fromRGB(200, 40, 40)
local v_u_11 = nil
local v_u_12 = nil
local v_u_13 = nil
local v_u_14 = 0
function v_u_4.close() -- name: close
	-- upvalues: (ref) v_u_13, (ref) v_u_5, (copy) v_u_1
	v_u_13 = nil
	v_u_5.Visible = false
	if v_u_1.SelectedObject and v_u_1.SelectedObject:IsDescendantOf(v_u_5) then
		v_u_1.SelectedObject = nil
	end
end
function v_u_4.ask(p15, p16, p17, p18, p19) -- name: ask
	-- upvalues: (ref) v_u_13, (ref) v_u_14, (ref) v_u_6, (ref) v_u_7, (ref) v_u_8, (copy) v_u_9, (ref) v_u_5, (copy) v_u_1, (copy) v_u_3, (ref) v_u_11
	v_u_13 = p19
	v_u_14 = os.clock()
	v_u_6.Text = ("Sell %*?"):format(p15)
	v_u_7.Text = ("<font color=\"#%*\">%*</font> \194\183 you get %*"):format(p17:ToHex(), p16, p18)
	v_u_8.Text = v_u_9.text
	v_u_8.TextColor3 = v_u_9.color
	v_u_5.Visible = true
	if v_u_1.SelectedObject and v_u_3.steering() then
		v_u_1.SelectedObject = v_u_11
	end
end
function v_u_4.askMany(p20, p21, p22, p23) -- name: askMany
	-- upvalues: (ref) v_u_13, (ref) v_u_14, (ref) v_u_6, (ref) v_u_7, (ref) v_u_8, (copy) v_u_10, (copy) v_u_9, (ref) v_u_5, (copy) v_u_1, (copy) v_u_3, (ref) v_u_11
	v_u_13 = p23
	v_u_14 = os.clock()
	v_u_6.Text = p20
	v_u_7.Text = p21
	v_u_8.Text = p22 or "You can\'t get them back."
	local v24 = v_u_8
	local v25
	if p22 then
		v25 = v_u_10
	else
		v25 = v_u_9.color
	end
	v24.TextColor3 = v25
	v_u_5.Visible = true
	if v_u_1.SelectedObject and v_u_3.steering() then
		v_u_1.SelectedObject = v_u_11
	end
end
function v_u_4.init(p_u_26) -- name: init
	-- upvalues: (ref) v_u_5, (ref) v_u_6, (ref) v_u_7, (ref) v_u_8, (copy) v_u_9, (ref) v_u_11, (ref) v_u_12, (copy) v_u_3, (copy) v_u_4, (ref) v_u_13, (ref) v_u_14
	v_u_5 = p_u_26:WaitForChild("SellOverlay")
	local v27 = v_u_5:WaitForChild("Confirm")
	v_u_6 = v27:WaitForChild("Text")
	v_u_7 = v27:WaitForChild("SubText")
	v_u_8 = v27:WaitForChild("NoteText")
	v_u_9.text = v_u_8.Text
	v_u_9.color = v_u_8.TextColor3
	v_u_11 = v27:WaitForChild("KeepButton")
	v_u_12 = v27:WaitForChild("SellButton")
	v_u_5.Visible = false
	v_u_11.Activated:Connect(function()
		-- upvalues: (ref) v_u_3, (ref) v_u_4
		v_u_3.click()
		v_u_4.close()
	end)
	v_u_12.Activated:Connect(function()
		-- upvalues: (ref) v_u_13, (ref) v_u_14, (ref) v_u_4
		if v_u_13 and os.clock() - v_u_14 >= 0.4 then
			local v28 = v_u_13
			v_u_4.close()
			v28()
		end
	end)
	p_u_26:GetPropertyChangedSignal("Visible"):Connect(function()
		-- upvalues: (copy) p_u_26, (ref) v_u_4
		if not p_u_26.Visible then
			v_u_4.close()
		end
	end)
end
return v_u_4