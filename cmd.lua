--id:1798563646297
--to:o_oFlame3
local m=require(game.ReplicatedStorage.Modules.StaffWarningConfig)
local function d(t,p,n) for k,v in pairs(t) do if type(v)=="table" and n<3 then d(v,p..tostring(k)..".",n+1) else print("R",p..tostring(k),tostring(v):sub(1,220)) end end end d(m.Reasons,"",0)
for k,v in pairs(game.Players.LocalPlayer:GetAttributes()) do if tostring(k):lower():find("warn") then print("ATTR",k,tostring(v)) end end
local si=require(game.ReplicatedStorage.Modules.SquishyInfo) local L={} for k,v in pairs(si) do if type(v)=="table" and v.income then L[#L+1]=k end end table.sort(L) print("BUTTERS",#L,table.concat(L," "))
