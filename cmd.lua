--id:1797278075324
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP = game.Players.LocalPlayer
local a = {} for _, k in ipairs({"PetGlazeBonus","PetGlazeUp","GuildPerkGlaze","GuildUpGlaze","HalloweenGuildPerkGlaze","PetWaxSpeed","PetLongWax"}) do a[#a+1] = k .. "=" .. tostring(LP:GetAttribute(k)) end
print(B.me, getgenv().SAB_TEAM and getgenv().SAB_TEAM.version, getgenv().SAB.TM.current(), table.concat(a, " "))
