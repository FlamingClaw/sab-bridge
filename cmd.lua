--id:1798523645909
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local PPS=game:GetService("ProximityPromptService") local ev,cs={}, {} local t0=os.clock()
local rolls=0
local function add(x) ev[#ev+1]=("%.2f %s"):format(os.clock()-t0,x) end
local function nm(p) local a=p.Parent and p.Parent:IsA("Attachment") and p.Parent.Parent or p.Parent return tostring(p.ActionText):sub(1,14).."@"..tostring(a and a.Parent and a.Parent.Name)..("(%.1f)"):format(p.HoldDuration) end
local bp=S.S.plot
local function mine(p) return p:IsDescendantOf(bp) and not tostring(p.ActionText):lower():find("roll") and not tostring(p.ActionText):lower():find("pull") end
cs[1]=PPS.PromptTriggered:Connect(function(p,w) if mine(p) then add("TRIG "..nm(p)) end end)
cs[2]=PPS.PromptButtonHoldBegan:Connect(function(p) if mine(p) then add("hold+ "..nm(p)) end end)
cs[3]=LP:GetAttributeChangedSignal("SquishyEquipped"):Connect(function() local v=LP:GetAttribute("SquishyEquipped") add("HAND "..tostring(v)) end)
cs[4]=game:GetService("ReplicatedStorage").Remotes.SquishyRollAnimation.OnClientEvent:Connect(function() rolls=rolls+1 end)
local rs=bp:FindFirstChild("RolledSquishy") if rs then cs[5]=rs.ChildAdded:Connect(function(c) local k=c.Name:lower():gsub("butter$","") if (S.CFG.Targets or {})[k] then add("PAD "..c.Name.." want") end end) end
local n0=#S.logAll local last=S.logAll[#S.logAll]
task.wait(100) for _,c in ipairs(cs) do c:Disconnect() end
print(B.me,"zapFirst",tostring(S.S.zapFirst),"rolls/min",("%.1f"):format(rolls/100*60),"ping",math.floor(LP:GetNetworkPing()*2000),"fps",math.floor(S.PF.fps or 0)) for i=1,math.min(#ev,75) do print(ev[i]) end
print("LOG") local st=1 for i=#S.logAll,1,-1 do if S.logAll[i]==last then st=i+1 break end end local c=0 for i=st,#S.logAll do local l=tostring(S.logAll[i]) if l:find("BOUGHT") or l:find("WAXED") or l:find("TARGET") then c=c+1 if c<=24 then print("L",l:sub(1,90)) end end end
print("MEM",os.date("%H:%M:%S"),math.floor(game:GetService("Stats"):GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.Internal)))
