--id:1798409150750
--to:o_oFlame3,trashgame6o9
local T=getgenv().SAB_TEAM local SI=require(game.ReplicatedStorage.Modules.SquishyInfo) SI=SI.Squishies or SI
for i=1,2 do local t=T.DW_TIERS[i] for k,n in pairs(t.keys) do local v=SI[n] or SI[k] print(t.rar,n,v and v.waxDuration) end end
print("speed", T.waxSpeed and tostring(T.waxSpeed()) or "?")
local LP=game.Players.LocalPlayer for k,v in pairs(LP:GetAttributes()) do if tostring(k):lower():find("wax") or tostring(k):lower():find("pour") then print(k,tostring(v):sub(1,80)) end end
