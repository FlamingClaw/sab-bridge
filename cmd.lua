--id:1798926293935
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local T,S=getgenv().SAB_TEAM,getgenv().SAB
print(LP.Name,"v",T.version,"srvUp",math.floor(workspace.DistributedGameTime),"now",os.time(),"jobTime",math.floor(workspace:GetServerTimeNow()))
local st=RS.Remotes.EditStack:InvokeServer("State",nil).state
local function sum(l) local c={} for _,e in ipairs(l or {}) do local k=(e.name):gsub("Butter$","")..((e.glaze or "")~="" and "*" or "") c[k]=(c[k] or 0)+(tonumber(e.count) or 1) end local x={} for k,v in pairs(c) do x[#x+1]=k.."="..v end table.sort(x) return table.concat(x,",") end
print("STORED",sum(st.stored):sub(1,900))
local e=st.stored[1] or {} local o={} for k,v in pairs(e) do o[#o+1]=k.."="..tostring(v) end print("row",table.concat(o," "))
local lim={} for _,x in ipairs(st.stored or {}) do if T.LIMITED[(x.name:lower():gsub("butter$",""))] then lim[#lim+1]=x.name end end for _,x in ipairs(st.entries) do if x.limited or T.LIMITED[(x.name:lower():gsub("butter$",""))] then lim[#lim+1]="stack:"..x.name end end
print("LIMITED here",#lim,table.concat(lim,","):sub(1,300))
local f,r=T.freeStations() print("free",f,r,"best",T.fill.best,"wrap",T.wrap.msg,"money",T.money())
local by,sec={},0 for _,x in ipairs(st.entries) do local k=x.name:gsub("Butter$","")..((x.glaze or "")~="" and "*" or "") by[k]=by[k] or tostring(x.income or x.ips or x.inc) end local z={} for k,v in pairs(by) do z[#z+1]=k..":"..v end print("INCPER",table.concat(z," "):sub(1,500))
