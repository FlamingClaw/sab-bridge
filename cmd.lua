--id:1798157206389
--to:o_oFlame3,FlamedYou2,PINKYSAYSG,trashgame6o9
local G=getgenv() local T,LP,R=G.SAB_TEAM,game.Players.LocalPlayer,G.GPR
local ok,v=pcall(function() return game:GetService("ReplicatedStorage").Remotes.AdventAction:InvokeServer("state") end)
local lim={} if B.me=="o_oFlame3" then local e=game:GetService("ReplicatedStorage").Remotes.EditStack:InvokeServer("State",nil) for _,x in ipairs(e.state.entries) do if x.limited then lim[#lim+1]=x.name end end end
print(B.me,os.date("%H:%M"),"| adv",T.adv.msg,"butter",ok and tostring(v.butter),"ready",ok and tostring(v.butterReady),"| held",tostring(LP:GetAttribute("SquishyEquipped")),"gold",tostring(LP:GetAttribute("GoldenPulls")),"wax",LP:GetAttribute("WaxingCount"),"fill",T.fill.best,"run",tostring(G.SAB.S.running),"mode",tostring(T.mode):sub(1,70),"| lim",table.concat(lim,","))
for i=math.max(1,#T.log-9),#T.log do print("   ",T.log[i]:sub(1,170)) end
local L=G.SAB.logAll or {} for i=1,#L do local l=L[i] local t=(type(l)=="table" and (l.t or "") or tostring(l)) if t:find("Christmas") or t:find("Gingerbread") or t:find("House") then print("   C",t:sub(1,150)) end end
