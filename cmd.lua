--id:1798114355798
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local SAB,T=getgenv().SAB,getgenv().SAB_TEAM local S=SAB.S
local P={t0=os.time(),c0=os.clock(),rolls0=S.rolls,rar={},but={},why={},n=0,b0=S.bought,p0=S.placed,s0=S.sold,list={},seq={}}
getgenv().BUTTER_PROBE=P
local con=RS.Remotes.SquishyRollAnimation.OnClientEvent:Connect(function(n,r)
  P.n=P.n+1 P.rar[tostring(r)]=(P.rar[tostring(r)] or 0)+1
  if r=="Sleepover" or r=="Cat Cafe" then P.but[tostring(n)]=(P.but[tostring(n)] or 0)+1 end
  if LP:GetAttribute("GoldenRolling") or LP:GetAttribute("GoldenRoll") then P.gold=(P.gold or 0)+1 if r=="Sleepover" then P.goldS=(P.goldS or 0)+1 end end
end)
task.spawn(function()
  while os.clock()-P.c0<900 and getgenv().BUTTER_PROBE==P do
    local w=tostring(S.reason or "?"):gsub("%d+","#"):sub(1,46) P.why[w]=(P.why[w] or 0)+1
    P.sec=(P.sec or 0)+1
    if T.campFirst then P.camp=(P.camp or 0)+1 end
    local h=LP:GetAttribute("SquishyEquipped") if h and h~="" then P.held=(P.held or 0)+1 end
    P.dur=os.clock()-P.c0
    task.wait(1)
  end
  con:Disconnect() P.done=true
end)
local SIx=require(RS.Modules.SquishyInfo)
local ls=LP:FindFirstChild("leaderstats") local l={} for _,c in ipairs(ls and ls:GetChildren() or {}) do l[#l+1]=c.Name.."="..tostring(c.Value) end
local by={} local ps={} 
local pt=LP:GetAttribute("PetsData") 
local prm={} for _,k in ipairs({"glazeUnits","PASS_TOP","VER","VERSION","ver"}) do prm[#prm+1]=k.."="..tostring(T[k]) end
print("cash",SAB.cash and SAB.cash() or "?", table.concat(l,","),"range",LP:GetAttribute("LuckRange"),"pct",LP:GetAttribute("LuckPercent"),"island",LP:GetAttribute("Island"),"golden",LP:GetAttribute("GoldenPulls"),"IPS",LP:GetAttribute("IncomePerSecond"),"autoOn",LP:GetAttribute("AutoRollOn"),"reason",S.reason,"job",game.JobId:sub(1,8),"night",workspace:FindFirstChild("NightSeats")~=nil,table.concat(prm," "))
