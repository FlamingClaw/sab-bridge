--id:1798117092839
--to:o_oFlame3,FlamedYou2,PINKYSAYSG
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB
local LP=game:GetService("Players").LocalPlayer local RS=game:GetService("ReplicatedStorage") local H=game:GetService("HttpService")
local out={} local function w(...) local t={} for _,v in ipairs({...}) do t[#t+1]=tostring(v) end out[#out+1]=table.concat(t," ") end
local function enc(v,d) d=d or 0 if type(v)~="table" then return tostring(v) end if d>5 then return "{..}" end local o={} local n=0 for k,x in pairs(v) do n=n+1 if n>45 then o[#o+1]="..." break end o[#o+1]=tostring(k).."="..enc(x,d+1) end return "{"..table.concat(o,",").."}" end
w(B.me,"now",os.time(),"server",math.floor(workspace:GetServerTimeNow()),"place",game.PlaceId,"priv",game.PrivateServerId~="" ,"players",#game.Players:GetPlayers())
local a={} for k,v in pairs(LP:GetAttributes()) do a[#a+1]=k.."="..tostring(v):sub(1,70) end table.sort(a) w("LP:",table.concat(a," | "))
if T and T.role=="main" then local r={} for k,v in pairs(RS:GetAttributes()) do r[#r+1]=k.."="..tostring(v):sub(1,160) end table.sort(r) w("RS:",table.concat(r," | ")) end
local vis={} for _,sg in ipairs(LP.PlayerGui:GetChildren()) do if sg:IsA("ScreenGui") and sg.Enabled then for _,f in ipairs(sg:GetChildren()) do if f:IsA("GuiObject") and f.Visible then vis[#vis+1]=sg.Name.."."..f.Name end end end end w("VIS:",table.concat(vis," "))
w("MainGuiEnabled",LP.PlayerGui.MainGui.Enabled,"PromptsEnabled",game:GetService("ProximityPromptService").Enabled)
local function inv(n,...) local ar={...} local r=RS.Remotes:FindFirstChild(n) local res=table.pack(pcall(function() return r:InvokeServer(unpack(ar)) end)) local o={} for i=1,res.n do o[i]=enc(res[i]) end return table.concat(o," ; ") end
w("ELF:",inv("ElfJobsAction","state")) task.wait(1)
w("REROLL:",inv("LimitedRerollAction","state"):sub(1,3000)) task.wait(1)
w("XPASS:",inv("ChristmasPassAction","state"):sub(1,2500)) task.wait(1)
w("XSHOP:",inv("ChristmasAction","state"):sub(1,2500)) task.wait(1)
local ok,v=pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
if ok and type(v)=="table" and v.data then local d=v.data for _,k in ipairs({"points","weekly","week","goal","jar","bar","stats","jars","tasks","invites","tutorial"}) do w("CLAN."..k,enc(d[k]):sub(1,1800)) end local ks={} for k,x in pairs(d) do ks[#ks+1]=k..":"..type(x) end w("CLANKEYS",table.concat(ks," ")) w("CLANclan",enc(d.clan):sub(1,1200)) if d.gw then w("GW",enc(d.gw):sub(1,3000)) end end
local fr={} for _,p in ipairs(game.Players:GetPlayers()) do if p~=LP then local o,f=pcall(function() return LP:IsFriendsWith(p.UserId) end) fr[#fr+1]=p.Name.."="..tostring(o and f) end end w("FRIENDS",table.concat(fr," "))
B.post("p1_"..B.me,table.concat(out,"\n")) print(B.me,"posted",#table.concat(out,"\n"))
