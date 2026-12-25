--id:1798203204934
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer local H=game:GetService("HttpService")
local SAB,T=getgenv().SAB,getgenv().SAB_TEAM local SI=require(RS.Modules.SquishyInfo) local AS=require(RS.Modules.AdminShowConfig)
local ok,v=pcall(function() return RS.Remotes.EditStack:InvokeServer("State",nil) end)
local st=ok and v and v.state or {} local by,M,plain,best={},0,0,0
for _,e in ipairs(st.entries or {}) do local i=SI[e.name] or {} local g=AS.Glazes[e.glaze or ""] and AS.Glazes[e.glaze].Mult or 1
  local k=tostring(e.name):gsub("Butter$","").."|"..tostring(e.glaze or "") by[k]=(by[k] or 0)+1
  if i.incomeType=="MultBest" then M=M+(i.income or 0)*g else plain=plain+(i.income or 0)*g best=math.max(best,(i.income or 0)*g) end end
local l={} for k,c in pairs(by) do l[#l+1]=c.."x"..k end table.sort(l)
print("STACK",LP.Name,#(st.entries or {}),st.capacity,"M",M,"plain/bestE",plain/(SI.FrostedAnimalCookieButter.income),"best/E",best/(SI.FrostedAnimalCookieButter.income),table.concat(l,", "))
print("ips",LP:GetAttribute("IncomePerSecond"),"WrapReady",LP:GetAttribute("WrapReady"),"fastEnds",LP:GetAttribute("WrapFastWaxEnds"),"free",T.freeStations and T.freeStations(),"waxing",LP:GetAttribute("WaxingCount"),"os",os.time())
local O=getgenv().UBO local s={} for k,w in pairs(O.min) do s[#s+1]=k..":"..H:JSONEncode(w) end table.sort(s)
print("OBS n",O.n,H:JSONEncode(O.by)) print("MIN",table.concat(s," "):sub(1,3500)) print("GOLD",table.concat(O.gold," | "),"GP",table.concat(O.gp," | ")) print("ST",table.concat(O.st," | "))
if LP.Name=="o_oFlame3" then
 local li={} for n,i in pairs(SI) do if i.incomeType then li[#li+1]=n..":"..tostring(i.income)..":"..i.incomeType..":"..tostring(i.waxDuration) end end table.sort(li) print("MULT",table.concat(li," "))
 local m={} for _,s2 in ipairs(SAB.logAll) do if s2:find("INDEX") then m[#m+1]=s2 end end print("IDX",table.concat(m," || "):sub(1,1500))
end
