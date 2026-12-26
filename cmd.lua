--id:1798325180516
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer local S=getgenv().SAB local C=S.CFG
local ws,c=S.S.plot.WaxStations,{} for _,st in ipairs(ws:GetChildren()) do if st:GetAttribute("HasSquishy") then local n=(T.waxName(st) or "?"):gsub("Butter$","") c[n]=(c[n] or 0)+1 end end
local o={} for k,v in pairs(c) do o[#o+1]=k.."="..v end table.sort(o)
local e,r=T.freeStations()
print(B.me,os.date("%H:%M:%S"),"v"..T.version,"run",tostring(S.S.running),"n",T.dw.n,"live",tostring(T.dw.live),"free",e.."/"..r,"held",tostring(LP:GetAttribute("SquishyEquipped")),"best",tostring(C.Targets[T.BEST]),"stack",tostring(T.fill.inStack).."/"..tostring(T.fill.best),"placed",T.dw.placed,"helps",T.dw.helped,"err",tostring(T.dw.err),table.concat(o," "))
print("   ",T.dw.msg,"|",tostring(T.mode):sub(1,120)) for i=0,3 do local l=T.log[#T.log-i] if l then print("    ",tostring(l):sub(1,150)) end end
