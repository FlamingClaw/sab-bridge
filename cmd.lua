--id:1798114729010
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local SAB,T=getgenv().SAB,getgenv().SAB_TEAM
local W={t0=os.clock(),ev={}} getgenv().__gw3=W
local mv=LP:FindFirstChild("MoneyValue")
task.spawn(function()
  local m,h=mv.Value,SAB.HX.n
  while os.clock()-W.t0<540 and #W.ev<80 do task.wait(0.2)
    local m2,h2=mv.Value,SAB.HX.n
    if m2~=m or h2~=h then W.ev[#W.ev+1]=("%.1f:%+.4g h%d b=%s"):format(os.clock()-W.t0,m2-m,h2,tostring(SAB.S.busyText):sub(1,18)) end
    m,h=m2,h2 end W.done=true end)
local at={} for _,st in ipairs(SAB.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") then at[#at+1]=st.Name..":"..tostring(math.floor((st:GetAttribute("PourEnd") or 0)-workspace:GetServerTimeNow())) end end
print(B.me,"started ips",LP:GetAttribute("IncomePerSecond"),"steady",LP:GetAttribute("SteadyIncomePerSecond"),table.concat(at," "))
