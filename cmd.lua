--id:1798204915790
--to:o_oFlame3
local G=getgenv() local SAB,T,LP=G.SAB,G.SAB_TEAM,game.Players.LocalPlayer local TM=SAB.TM
print(B.me,os.date("%H:%M:%S"),"v"..tostring(T.version),"hot patched:",tostring(TM._gt0~=nil),"tail",tostring(TM.tail~=nil),"GP",tostring(G.SAB_GLAZEPLACE),"fin",TM.finished,"gl",TM.glazed,"cur",tostring(TM.cur),"want",tostring(TM.want),"waxing",tostring(LP:GetAttribute("WaxingCount")))
local n,g,c,cap=TM.glazeCount() local k={} for a,b in pairs(g or {}) do k[#k+1]=a.."="..b end print("stack glazed",n,table.concat(k," "),c,cap)
local l={} for i,w in ipairs(TM.waxes()) do l[#l+1]=math.floor(w.ends-SAB.PX.srv()) end print("ends",table.concat(l," "))
