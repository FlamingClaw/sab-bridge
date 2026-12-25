--id:1798203045086
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
-- passive recorder (read-only listeners), ends itself after 3 h
local G=getgenv() local LP=game.Players.LocalPlayer local RS=game:GetService("ReplicatedStorage")
local SAB,T=G.SAB,G.SAB_TEAM local plot=SAB.S.plot
if G.UBO then for _,c in ipairs(G.UBO.c) do pcall(function() c:Disconnect() end) end end
local O={c={},t0=os.time(),n=0,by={},min={},gold={},gp={},st={},alive=true} G.UBO=O
local function gp() return tonumber(LP:GetAttribute("GoldenPulls")) or 0 end
O.c[1]=plot.RolledSquishy.ChildAdded:Connect(function(m)
  local n=tostring(m.Name):gsub("Butter$","") O.n=O.n+1 O.by[n]=(O.by[n] or 0)+1
  local k=tostring(math.floor(os.time()/60)) local w=O.min[k] if not w then w={n=0} O.min[k]=w end
  w.n=w.n+1
  for _,s in ipairs({"RainbowBelt","Smores","FruityCereal","DinoNugget","FrostedAnimalCookie"}) do if n==s then w[s:sub(1,2)]=(w[s:sub(1,2)] or 0)+1 end end
  if RS:GetAttribute("CurrentWeather") then w.w=tostring(RS:GetAttribute("CurrentWeather")) end
  local pl=tonumber(LP:GetAttribute("GuildPerkLuck")) if pl and pl>workspace:GetServerTimeNow() then w.l=1 end
  task.defer(function() if m:GetAttribute("GoldenRoll") then O.gold[#O.gold+1]=os.date("%H:%M:%S").." "..n end end)
end)
O.c[2]=LP:GetAttributeChangedSignal("GoldenPulls"):Connect(function() O.gp[#O.gp+1]=os.date("%H:%M:%S").." "..gp() end)
for _,x in ipairs(plot.WaxStations:GetChildren()) do
  O.c[#O.c+1]=x:GetAttributeChangedSignal("HasSquishy"):Connect(function()
    task.wait(0.5)
    local on=x:GetAttribute("HasSquishy")==true local nm="" 
    if on then local ph=x:FindFirstChild("SquishyPlaceHolder") for _,c in ipairs(ph and ph:GetChildren() or {}) do if c:IsA("Model") then nm=c.Name:gsub("Butter$","") end end end
    if #O.st<300 then O.st[#O.st+1]=("%d %s %s %s %d"):format(os.time(),x.Name,on and "ON" or "OFF",nm,on and ((x:GetAttribute("PourEnd") or 0)-workspace:GetServerTimeNow()) or 0) end
  end)
end
local id=O task.delay(10800,function() for _,c in ipairs(id.c) do pcall(function() c:Disconnect() end) end id.alive=false end)
local a={} for k,v in pairs(LP:GetAttributes()) do if k:find("GuildPerk") or k:find("Wax") or k:find("Pour") or k:find("Boost") and #tostring(v)<60 then a[#a+1]=k.."="..tostring(v) end end table.sort(a)
print(LP.Name,os.time(),os.date("%H:%M:%S"),table.concat(a," ; "))
local lv=plot:FindFirstChild("Lever") print("lever",game:GetService("HttpService"):JSONEncode(lv and lv:GetAttributes() or {}),"gp",gp(),"worn",(function() local d=SAB.PX.data() or {} local by={} for _,p in ipairs(d.pets or {}) do by[tostring(p.id)]=(p.variant or "").." "..p.name end local o={} for _,i in ipairs(d.equipped or {}) do o[#o+1]=by[tostring(i)] or "?" end return table.concat(o,"+") end)())
local w={} for _,x in ipairs(plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy") then w[#w+1]=x.Name..":"..math.floor(((x:GetAttribute("PourEnd") or 0)-workspace:GetServerTimeNow())/60) end end print("wax",#w,table.concat(w," "))
if LP.Name=="o_oFlame3" then local l={} for i=math.max(1,#T.log-60),#T.log do l[#l+1]=T.log[i] end print(table.concat(l,"\n")) local m={} for _,s in ipairs(SAB.logAll) do if s:find("QUEST") or s:find("uto Roll") or s:find("lever") then m[#m+1]=s end end print("CHURN",table.concat(m,"\n",math.max(1,#m-25))) end
