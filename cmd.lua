--id:1798116817434
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,SAB,LP=G.SAB_TEAM,G.SAB,game.Players.LocalPlayer
local ok,s=pcall(function() return game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/altboot.lua?t="..os.time()) end)
local f=ok and loadstring(s)
local n,t0=0,os.clock() local c=game:GetService("RunService").RenderStepped:Connect(function() n=n+1 end) task.wait(4) c:Disconnect()
local err=0 for _,l in ipairs(T.log) do if l:lower():find("error") then err=err+1 end end
for _,l in ipairs(SAB.logAll or {}) do local t=type(l)=="table" and (l.t or "") or tostring(l) if t:find("ERR") then err=err+1 end end
print(B.me,"team v"..T.version,"churn",tostring(SAB.PF and SAB.TM and debug.info(SAB.TM.current,"a")),"| loader",f and #s or "BAD",ok and s:find("12 do task.wait",1,true) and "new" or "old","| fps",math.floor(n/(os.clock()-t0)+.5),"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),"| guard",G.SAB_NOROBUX.on,"blocked",G.SAB_NOROBUX.n,"| run",tostring(SAB.S.running),"| dice",LP:GetAttribute("DiceTickets"),"presents",LP:GetAttribute("PresentsReady"),"| errors",err,"| $/s",LP:GetAttribute("IncomePerSecond"),"|",T.bankT.msg,"xp",tostring(T.clan.xp))
