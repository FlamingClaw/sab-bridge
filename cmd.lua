--id:1798409734662
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer local S=getgenv().SAB
local e,r=T.freeStations() print(B.me,"v"..T.version,"run",tostring(S.S.running),"derby",T.dw.n,"tier",T.dw.tier,"free",tostring(e).."/"..tostring(r),"stack",T.fill.best,"held",tostring(LP:GetAttribute("SquishyEquipped")),"srv",tostring(T.serverKind()))
for _,l in ipairs(T.log) do l=tostring(l) if l:lower():find("error") or l:find("attempt") then print("   ",l:sub(1,200)) end end
if T.role=="main" then local n={} for k in pairs(T.econ.sell or {}) do n[#n+1]=k..":"..#T.econ.sell[k] end print("   sell list",table.concat(n," ")) end
