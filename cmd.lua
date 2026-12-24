--id:1798119803261
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local H=game:GetService("HttpService") local SAB,T=getgenv().SAB,getgenv().SAB_TEAM local S=SAB.S
local W,C=getgenv().CORE_W,getgenv().CORE_S
local o={me=LP.Name,t=os.time(),clk=os.clock(),range=LP:GetAttribute("LuckRange"),gp=LP:GetAttribute("GoldenPulls"),gc=LP:GetAttribute("GlazeCharges"),ips=LP:GetAttribute("IncomePerSecond"),placed=S.placed,bought=S.bought,gifts=T.gifts,mode=T.mode,dp=T.dp.pulls}
if W then o.W={t0=W.t0,wall=W.wall,g=W.g,fin=W.fin,gp=W.gp,r=W.r,pb=W.pb,tw=W.tw} end
if C then o.C={t0=C.t0,wall=C.wall,pad=C.pad,ev=C.ev,rs=C.rs,st=C.st,dur=C.dur} end
o.need={} for k in pairs(SAB.IX.need or {}) do o.need[#o.need+1]=k end
local ok,d=pcall(function() return game:GetService("ReplicatedStorage").Remotes.GetSquishiesDiscovered:InvokeServer() end)
o.disc={} for _,k in ipairs({"RainbowBeltButter","SmoresButter","FruityCerealButter","DinoNuggetButter","FrostedAnimalCookieButter"}) do o.disc[k]=ok and type(d)=="table" and (d[k]==true or table.find(d,k)~=nil) end
o.w={} for _,x in ipairs(S.plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy") then local n="?" for _,c in ipairs(x.SquishyPlaceHolder:GetChildren()) do if c:IsA("Model") then n=c.Name:gsub("Butter","") end end o.w[n]=(o.w[n] or 0)+1 end end
local ok2,v=pcall(function() return game:GetService("ReplicatedStorage").Remotes.EditStack:InvokeServer("State",nil) end) local st=ok2 and v and v.state or {}
o.stk={} for _,e in ipairs(st.entries or {}) do local k=e.name:gsub("Butter","").."|"..(e.glaze or "") o.stk[k]=(o.stk[k] or 0)+1 end
o.log=SAB.logAll
print(H:JSONEncode(o))
