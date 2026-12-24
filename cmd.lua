--id:1798152095295
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local H=game:GetService("HttpService") local S=getgenv().SAB.S local out={}
for _,x in ipairs(S.plot.WaxStations:GetChildren()) do local ph=x:FindFirstChild("SquishyPlaceHolder") if x:GetAttribute("HasSquishy") and ph then
 local g=ph:FindFirstChild("GlazeAheadGui") local txt={} if g then for _,d in ipairs(g:GetDescendants()) do if d:IsA("TextLabel") then txt[#txt+1]=d.Text elseif d:IsA("ImageLabel") then txt[#txt+1]="img" end end end
 local m for _,c in ipairs(ph:GetChildren()) do if c:IsA("Model") then m=c end end
 out[#out+1]=x.Name..":"..math.floor((getgenv().SAB.TM.left(x) or 0)/60).."m gui="..(g and (tostring(g.Enabled).."["..table.concat(txt,"|").."]") or "none").." m="..H:JSONEncode(m and m:GetAttributes() or {}):sub(1,120) end end
local a={} for _,n in ipairs({"PlacePrompt"}) do end
local kids={} for _,c in ipairs(S.plot.WaxStations["1"].SquishyPlaceHolder:GetChildren()) do kids[#kids+1]=c.Name end
-- log when a glaze-ahead sign shows up, with the pets worn then (passive, 65 min)
local W={t0=os.clock(),wall=os.time(),e={},cn={}} getgenv().CORE_W=W local function t() return math.floor((os.clock()-W.t0)*10)/10 end
local function at() return {LP:GetAttribute("PetGlazeBonus"),LP:GetAttribute("PetGlazeUp"),LP:GetAttribute("GlazeCharges")} end
for _,x in ipairs(S.plot.WaxStations:GetChildren()) do local ph=x:FindFirstChild("SquishyPlaceHolder")
 W.cn[#W.cn+1]=x:GetAttributeChangedSignal("HasSquishy"):Connect(function() W.e[#W.e+1]={t(),x.Name,x:GetAttribute("HasSquishy") and "IN" or "OUT",at()} end)
 if ph then W.cn[#W.cn+1]=ph.ChildAdded:Connect(function(c) if c.Name=="GlazeAheadGui" then local s="" for _,d in ipairs(c:GetDescendants()) do if d:IsA("TextLabel") then s=s..d.Text end end W.e[#W.e+1]={t(),x.Name,"AHEAD "..s,at()} end end) end end
W.cn[#W.cn+1]=S.plot.SquishyStack.ChildAdded:Connect(function(m) task.delay(1,function() W.e[#W.e+1]={t(),"stack",m.Name:gsub("Butter","").."|"..tostring(m:GetAttribute("Glaze") or "")} end) end)
task.delay(3900,function() for _,c in ipairs(W.cn) do pcall(function() c:Disconnect() end) end end)
print(LP.Name,os.time(),"kids",table.concat(kids,","),"\n",table.concat(out,"\n "))
