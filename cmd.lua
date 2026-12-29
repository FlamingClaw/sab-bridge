--id:1798535013371
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer local S=getgenv().SAB
local e,r=T.freeStations() print(B.me,"v"..T.version,"run",tostring(S.S.running),"derby",T.dw.n,"tier",T.dw.tier,"free",tostring(e).."/"..tostring(r),"stack",T.fill.best,"held",tostring(LP:GetAttribute("SquishyEquipped")),"srv",tostring(T.serverKind()))
for _,l in ipairs(T.log) do l=tostring(l) if l:lower():find("error") or l:find("attempt") then print("   ",l:sub(1,200)) end end
if T.role=="main" then local n={} for k in pairs(T.econ.sell or {}) do n[#n+1]=k..":"..#T.econ.sell[k] end print("   sell list",table.concat(n," ")) end
print("    churn uiErrs",S.S.uiErrs,"locks",tostring(S.U.locks and next(S.U.locks)~=nil),"kit",tostring(S.U.kit),"real MB",math.floor(S.PF.memReal or 0),"fps",math.floor(S.PF.fps or 0),"robux",tostring(S.NR and S.NR.n),"root",tostring(S.U.root.Position),"hidden",tostring(S.S.hidden)) for _,l in ipairs(S.logAll or S.S.logAll or {}) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if l:find("ERR") or l:find("attempt") then print("  ",l:sub(1,250)) end end
