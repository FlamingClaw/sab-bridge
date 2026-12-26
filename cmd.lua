--id:1798246116702
--to:o_oFlame3,Trashgame6o9o
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local ev={} local c=game:GetService("ReplicatedStorage").Remotes.SquishyRollAnimation.OnClientEvent:Connect(function(...) ev[#ev+1]=os.clock() end)
local t0=os.clock() local st={} while os.clock()-t0<120 do local last=ev[#ev] or t0 if os.clock()-last>2.2 then local a=S.S.busy and ("busy:"..tostring(S.S.busyText)) or "idle" local k=a:sub(1,40).." | pad "..tostring(T.padName()).." | crate "..tostring(S.CRATE and S.CRATE.waiting or LP:GetAttribute("CrateOpen")).." | "..tostring(S.S.status or S.S.text or ""):sub(1,60) st[k]=(st[k] or 0)+1 end task.wait(0.2) end c:Disconnect()
local g={} for i=2,#ev do g[#g+1]=ev[i]-ev[i-1] end table.sort(g) local function q(x) return ("%.2f"):format(g[math.max(1,math.floor(#g*x))] or 0) end
print(B.me,"rolls",#ev,"gap p10",q(.1),"p50",q(.5),"p75",q(.75),"p90",q(.9),"max",q(1),"AutoRollOn",tostring(LP:GetAttribute("AutoRollOn")),"PetRollSpeed",tostring(LP:GetAttribute("PetRollSpeed")),"team",tostring(S.TM.cur),"seated",tostring(LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") and LP.Character:FindFirstChildOfClass("Humanoid").Sit))
local o={} for k,v in pairs(st) do o[#o+1]={k,v} end table.sort(o,function(a,b) return a[2]>b[2] end) for i=1,math.min(7,#o) do print("   ",("%.0fs"):format(o[i][2]/5),o[i][1]) end
