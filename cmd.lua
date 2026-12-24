--id:1798155683726
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer local H=game:GetService("HttpService") local SAB,T=getgenv().SAB,getgenv().SAB_TEAM
local W,C=getgenv().CORE_W or {},getgenv().CORE_S or {}
local o={me=LP.Name,t=os.time(),W={e=W.e,wall=W.wall,dur=W.t0 and os.clock()-W.t0},C={pad=C.pad,ev=C.ev,st=C.st,fin=C.fin,pb=C.pb,dur=C.dur},gp=LP:GetAttribute("GoldenPulls"),gc=LP:GetAttribute("GlazeCharges"),ips=LP:GetAttribute("IncomePerSecond"),fin=SAB.TM.finished,gl=SAB.TM.glazed,ug=LP:GetAttribute("GuildUpGlaze"),pg=LP:GetAttribute("GuildPerkGlaze")}
local A=RS:FindFirstChild("Assets") local g=A and A:FindFirstChild("GlazeAheadGui",true) if g then o.ga={g:GetFullName()} for _,d in ipairs(g:GetDescendants()) do if d:IsA("TextLabel") then o.ga[#o.ga+1]=d.Text end end end
o.log=SAB.logAll
for _,c in ipairs({W,C}) do for _,x in ipairs(c.cn or {}) do pcall(function() x:Disconnect() end) end end getgenv().CORE_W=nil getgenv().CORE_S=nil
print(H:JSONEncode(o))
