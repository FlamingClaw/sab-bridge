--id:1798115795497
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB local LP=game.Players.LocalPlayer
local n,t0=0,os.clock() local c=game:GetService("RunService").RenderStepped:Connect(function() n=n+1 end) task.wait(4) c:Disconnect()
local NR=G.SAB_NOROBUX or {}
local reel=0 for _ in pairs(SAB and SAB.PF.reel or {}) do reel=reel+1 end
print(B.me,"v"..tostring(T and T.version),tostring(G.R96),"| fps",math.floor(n/(os.clock()-t0)+.5),"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),"| guard on",tostring(NR.on),"err",tostring(NR.err),"blocked",tostring(NR.n),"hideErr",tostring(SAB and SAB.S.hideErr),"| reel",reel,"| run",tostring(SAB and SAB.S.running),"| team",tostring(SAB and SAB.TM.cur),"want",tostring(SAB and SAB.TM.want),"sw",tostring(SAB and SAB.TM.switches),"| adv",T and T.adv.msg,"| x11",T and T.x11.msg,"| bank",T and T.bankT.msg,"| extras",tostring(LP:GetAttribute("PresentsExtras")),"dice",tostring(LP:GetAttribute("DiceTickets")),"saved",tostring(LP:GetAttribute("SavedBoosts")),"| $/s",tostring(LP:GetAttribute("IncomePerSecond")),"| mode",tostring(T and T.mode):sub(1,90))
for i=math.max(1,#T.log-22),#T.log do print("  ",T.log[i]:sub(1,210)) end
for _,l in ipairs(SAB.logAll or {}) do local t=type(l)=="table" and (l.t or "") or tostring(l) if t:find("ERR") or t:find("GUARD") then print("  CERR",t:sub(1,200)) end end
