--id:1798523291932
--to:o_oFlame3
-- read only: the game's own text for the long-wax rule
local I=require(game.ReplicatedStorage.Modules.PetInfo)
for k,v in pairs(I) do print(k,type(v),type(v)~="table" and type(v)~="function" and tostring(v) or "") end
for _,n in ipairs({"Snail","Elephant","Eagle"}) do local p=I.Pets[n] for k,v in pairs(p) do if type(v)~="table" then print("  ",n,k,tostring(v):sub(1,140)) end end end
