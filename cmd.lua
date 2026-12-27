--id:1798338052386
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer local S=getgenv().SAB local e,r=T.freeStations()
local ws,c=S.S.plot.WaxStations,{} for _,st in ipairs(ws:GetChildren()) do if st:GetAttribute("HasSquishy") then local n=(T.waxName(st) or "?") local k=T.maybeDerbyWax(n) and "Leg" or n:find("FireNoodles") and "FN" or "other" c[k]=(c[k] or 0)+1 end end
print(B.me,os.date("%H:%M:%S"),"v"..T.version,"run",tostring(S.S.running),"n",T.dw.n,"live",tostring(T.dw.live),"FN",tostring(c.FN),"other",tostring(c.other),"free",e.."/"..r,"held",tostring(LP:GetAttribute("SquishyEquipped")),"stack",tostring(T.fill.inStack).."/"..tostring(T.fill.best),"helps",T.dw.helped,"err",tostring(T.dw.err),"passReady",tostring(LP:GetAttribute("ChristmasPassReady")),"bonus",T.xb and T.xb.got,"snail",tostring(T.snailOn and T.snailOn()),"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()))
for _,l in ipairs(T.log) do l=tostring(l) if l:find("bonus") or l:find("error") or l:find("ERROR") or l:find("Reindeer") or l:find("CHRISTMAS") or l:find("sold") then print("    ",l:sub(1,170)) end end
