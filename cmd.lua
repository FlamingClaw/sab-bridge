--id:1798247633310
--to:o_oFlame3,FlamedYou2
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local ev,why={},{} local c=game:GetService("ReplicatedStorage").Remotes.SquishyRollAnimation.OnClientEvent:Connect(function() ev[#ev+1]=os.clock() end)
local t0=os.clock() local p0,h0=T.dp.pulls,T.hu.pulls local full,n=0,0
while os.clock()-t0<120 do n=n+1 local h=LP:GetAttribute("SquishyEquipped") if h and h~="" then full=full+1 end
 local last=ev[#ev] or t0 if os.clock()-last>1.6 then local p=S.QX.lever() local k=(h and h~="" and "full" or "empty").." busy="..tostring(S.S.busy and S.S.busyText).." lever="..tostring(p and p.Enabled).." paused="..tostring(LP:GetAttribute("AutoRollPaused")).." pad="..(T.padName() and (T.rollWanted(true) and "wanted" or "other") or "nil").." next="..tostring(T.dp.nextAt>os.clock()).." step="..tostring(T.stepName) why[k]=(why[k] or 0)+1 end task.wait(0.1) end c:Disconnect()
print(B.me,os.date("%H:%M:%S"),"rolls/min",#ev/2,"hands full",math.floor(full/n*100).."%","own pulls",T.dp.pulls-p0,"hold pulls",T.hu.pulls-h0,"AR",tostring(LP:GetAttribute("AutoRollOn")),"wax",LP:GetAttribute("WaxingCount"),"team",tostring(S.TM.cur))
local o={} for k,v in pairs(why) do o[#o+1]={k,v} end table.sort(o,function(a,b) return a[2]>b[2] end) for i=1,math.min(9,#o) do print("   ",("%.1fs"):format(o[i][2]/10),o[i][1]) end
