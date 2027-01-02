--id:1798926041728
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local T,S=getgenv().SAB_TEAM,getgenv().SAB
local SI=require(RS.Modules.SquishyInfo)
local at={} for k,v in pairs(LP:GetAttributes()) do if type(v)~="table" and tostring(k):lower():find("cash") or tostring(k):lower():find("money") or tostring(k):lower():find("income") or tostring(k):lower():find("potion") or tostring(k):lower():find("rebirth") then at[#at+1]=k.."="..tostring(v) end end table.sort(at) print("ATTR",table.concat(at," "):sub(1,600))
local ls=LP:FindFirstChild("leaderstats") if ls then for _,c in ipairs(ls:GetChildren()) do print("LS",c.Name,tostring(c.Value)) end end
print("T.money",T.money and T.money(),"price",SI[T.BESTNAME].price,"srv now",os.time())
local n=0 for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") then local nm for _,d in ipairs(st:GetDescendants()) do if d:IsA("Model") and SI[d.Name] then nm=d.Name break end end if nm and (SI[nm].rarity=="Diner" or n<1) then n=n+1 local a={} for k,v in pairs(st:GetAttributes()) do a[#a+1]=k.."="..tostring(v) end table.sort(a) if n<=4 then print("ST",st.Name,nm,table.concat(a," "):sub(1,420)) end end end end
local ok,t=pcall(function() local x={} for _,s in ipairs(T.peers()) do x[#x+1]=s.name..":fill="..tostring(s.fill).."/"..tostring(s.fcap)..",free="..tostring(s.free)..",takes="..tostring(s.takes)..",want="..tostring(s.want)..",hold="..tostring(s.holding) end return table.concat(x," ; ") end) print("PEERS",t)
print("tierSoon",T.tierSoon(),"goldHold",T.goldHold())
local cn=T.clan print("CLAN",cn.known,cn.inClan,cn.open,cn.done,cn.n,"rareRar",cn.rareRar,"texts",table.concat(cn.texts or {}," | "))
print("ask",T.ask and T.ask.msg,"pass",T.pass and T.pass.rank,T.pass and T.pass.msg,"ql",T.ql and T.ql.need)
