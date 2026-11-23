local v_u_1 = game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild("PetEvent")
local v_u_2 = require(script:WaitForChild("Meadow"))
local v_u_3 = require(script:WaitForChild("PlotPets"))
local v_u_4 = require(script:WaitForChild("Dialog"))
local v_u_5 = require(script:WaitForChild("Panel"))
local v_u_6 = require(script:WaitForChild("Fx"))
local v_u_7 = require(script:WaitForChild("Index"))
local v_u_8 = require(script:WaitForChild("Petting"))
local v_u_9 = require(script:WaitForChild("Naming"))
local v_u_10 = require(script:WaitForChild("HoverCard"))
local v_u_11 = require(script:WaitForChild("Glazes"))
return {
	["init"] = function(_) -- name: init
		-- upvalues: (copy) v_u_6, (copy) v_u_2, (copy) v_u_3, (copy) v_u_4, (copy) v_u_5, (copy) v_u_11, (copy) v_u_7, (copy) v_u_9, (copy) v_u_10, (copy) v_u_1, (copy) v_u_8
		v_u_6.init()
		v_u_2.init()
		v_u_3.init()
		v_u_4.init()
		v_u_5.init()
		v_u_11.init()
		v_u_7.init()
		v_u_9.init()
		v_u_10.init()
		v_u_1.OnClientEvent:Connect(function(p12, ...)
			-- upvalues: (ref) v_u_2, (ref) v_u_4, (ref) v_u_6, (ref) v_u_3, (ref) v_u_8, (ref) v_u_9
			if p12 == "adopted" then
				v_u_2.onAdopted(...)
				v_u_4.onAdopted(...)
				return
			elseif p12 == "shout" then
				v_u_4.onShout(...)
				return
			elseif p12 == "restocked" then
				v_u_4.onRestocked(...)
				return
			elseif p12 == "wished" then
				v_u_4.onWished(...)
				return
			elseif p12 == "wishCredit" then
				v_u_6.alert("That pet\'s wish was already maxed: your Robux wish is saved as a free wish. Use it in Biscuit\'s wish panel!")
				return
			elseif p12 == "stir" then
				v_u_3.onStir(...)
				return
			elseif p12 == "lucky" then
				v_u_3.onLucky(...)
				return
			elseif p12 == "glazed" then
				v_u_3.onGlazed(...)
				return
			elseif p12 == "gift" then
				v_u_3.onGift(...)
				return
			elseif p12 == "headStart" then
				v_u_3.onHeadStart(...)
				return
			elseif p12 == "bestOf" then
				v_u_6.bestOf(...)
				return
			elseif p12 == "pat" then
				v_u_8.showPat(...)
			elseif p12 == "renamed" then
				v_u_9.onRenamed(...)
			end
		end)
	end
}