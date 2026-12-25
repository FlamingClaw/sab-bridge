--id:1798205349997
--to:o_oFlame3,trashgame6o9,Lightning_God121
local G=getgenv() local TM=G.SAB.TM
print(os.date("%H:%M:%S"),"fin",TM.finished,"glcount",TM.glazed,"hot",tostring(TM._gt0~=nil)) local n,g,c=TM.glazeCount() local k={} for a,b in pairs(g or {}) do k[#k+1]=a.."="..b end print("glazed",n,table.concat(k," "),c,"waxing",game.Players.LocalPlayer:GetAttribute("WaxingCount"))
