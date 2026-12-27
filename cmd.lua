--id:1798413344923
--to:trashgame6o9
local S,T=getgenv().SAB,getgenv().SAB_TEAM
for i,w in ipairs(S.TM.list or {}) do if i<8 then print(i,tostring(w.name),tostring(T.isDerbyWax(w.name)),T.BEST) end end
local U=S.U print("legend",U.pages and "p") print(S.PX.buyMsg,"|",S.PX.wishMsg)
local RI=require(game.ReplicatedStorage.Modules:FindFirstChild("CrateInfo")) for k,v in pairs(RI) do if type(v)=="table" then print(k,tostring(v.price),tostring(v.rarity)) end end
