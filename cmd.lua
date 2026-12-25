--id:1798230692225
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,SAB,LP=G.SAB_TEAM,G.SAB,game.Players.LocalPlayer
local v=game:GetService("ReplicatedStorage").Remotes.EditStack:InvokeServer("State",nil) local st=v.state
local by,gl,pl={},0,0 for _,e in ipairs(st.entries) do local n=e.name:gsub("Butter$","") by[n]=(by[n] or 0)+1 if e.name==T.BEST or e.name:lower():find("frostedanimal") then if e.glaze and e.glaze~="" then gl=gl+1 else pl=pl+1 end end end
local o={} for k,n in pairs(by) do o[#o+1]={k,n} end table.sort(o,function(a,b) return a[2]>b[2] end) local s={} for i=1,math.min(9,#o) do s[i]=o[i][1].."="..o[i][2] end
local inv=0 for _,e in ipairs(st.stored or {}) do inv=inv+(tonumber(e.count) or 1) end
local now=workspace:GetServerTimeNow() local w={} for _,x in ipairs(SAB.TM.list or {}) do w[#w+1]=math.floor(((x.ends or now)-now)/60) end table.sort(w)
print(B.me,os.date("%H:%M"),"v"..T.version,"stack",#st.entries.."/"..tostring(st.capacity),"best plain",pl,"best glazed",gl,"|",table.concat(s," "),"| inventory",inv,"| waxing",LP:GetAttribute("WaxingCount"),"mins left",table.concat(w,","),"| $/s",("%.3g"):format(LP:GetAttribute("IncomePerSecond") or 0),"held",tostring(LP:GetAttribute("SquishyEquipped")),"run",tostring(SAB.S.running),"up",math.floor(workspace.DistributedGameTime/60).."m","glazed",SAB.TM.glazed.."/"..SAB.TM.doneN,"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),"cash",tostring(LP:GetAttribute("Cash") or (LP:FindFirstChild("leaderstats") and LP.leaderstats:GetChildren()[1] and LP.leaderstats:GetChildren()[1].Value)))
