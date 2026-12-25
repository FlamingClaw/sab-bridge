--id:1798205200511
--to:Lightning_God121
local G=getgenv() local T=G.SAB_TEAM
local r=game:GetService("ReplicatedStorage").Remotes.ClanRequest
local ok,a=pcall(function() return r:InvokeServer("state") end)
local s="" for _,x in ipairs(a.data.gw.derby.standings) do s=s..x.tg.."="..x.s.." " end
print(B.me,os.time(),tostring(G.DWDONE),"left:",tostring(G.DWX),tostring(G.DOBS),tostring(T.derbyWax),T.dw and (T.dw.live.." live "..T.dw.sold.." sold") or "", s)
