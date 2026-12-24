--id:1798117590690
--to:all
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB local LP=game.Players.LocalPlayer
print(B.me,os.date("%H:%M:%S"),"AutoStart",tostring(SAB.CFG.AutoStart),"run",tostring(SAB.S.running),"rg",T.rg.n,"inc",tostring(LP:GetAttribute("IncomePerSecond")),"fill",T.fill.best,"entries",T.fill.entries,"waxing",tostring(LP:GetAttribute("WaxingCount")),"held",tostring(LP:GetAttribute("SquishyEquipped")),"gifts",T.gifts,"mode",tostring(T.mode):sub(1,110))
print(" clan",T.clan.done.."/"..T.clan.n,table.concat(T.clan.texts,"; "),"| QX",SAB.QX.msg)
local function tm(f,n) n=n or 3 local t=os.clock() for i=1,n do pcall(f) end return ("%.1f"):format((os.clock()-t)*1000/n) end
local plots=workspace:FindFirstChild("Plots")
local nd=0 local t=os.clock() nd=#plots:GetDescendants() local td=(os.clock()-t)*1000
print(" ms: plots desc",nd,("%.0f"):format(td),"fullTops",tm(T.fullTops,1),"petScore",tm(T.petScore),"goalText",tm(T.goalText),"planList",tm(T.planList),"wantIdx",tm(T.wantIdx),"writeMe",tm(T.writeMe),"peers",tm(function() T.peerCache=nil T.peers() end))
local c={} for _,p in ipairs(T.peers()) do c[#c+1]=p.name..(p.fresh and "" or "(old)") end print(" peers",table.concat(c,","))
if T.ui.rows then local r={} for i,x in ipairs(T.ui.rows) do if x.l and x.l.Text~="" then r[#r+1]=x.l.Text:sub(1,28) end end print(" rows",table.concat(r," / ")) end
local ok,v=pcall(function() return game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") end)
if ok and type(v)=="table" and v.data and v.data.asks then local a=v.data.asks print(" asks next in",(tonumber(a.nextAt) or 0)-os.time(),"rows",#(a.rows or {})) end
for _,l in ipairs(SAB.logAll or {}) do local s=tostring(l) if s:find("BOUGHT") or s:find("wax done") or s:find("gave") or s:find("GLAZED") or s:find("ASK") or s:find("error") or s:find("ERR") or s:find("CLAIMED") or s:find("claimed") or s:find("stuck") or s:find("GUILD:") then print("  ",s:sub(1,120)) end end
