--id:1798320355716
--to:all
local h=game:GetService("HttpService") local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer local T,SAB=getgenv().SAB_TEAM,getgenv().SAB
local function J(x,n) local ok,s=pcall(function() return h:JSONEncode(x) end) return ok and s:sub(1,n or 600) or tostring(x) end
local me=B.me
local ok,st=pcall(function() return RS.Remotes.ChristmasPassAction:InvokeServer("state") end)
if ok and type(st)=="table" then print(me,"PASS rank",st.rank,"pts",st.points,"live",tostring(st.live),"extra",J(st.extra),"ready",tostring(LP:GetAttribute("ChristmasPassReady")),"claimed",J(st.claimed,220)) else print(me,"PASS",tostring(st)) end
local a={} for k,v in pairs(LP:GetAttributes()) do if k:find("Present") or k:find("Dice") or k:find("AutoRoll") or k:find("GuildPet") or k:find("GuildUp") or k:find("Wrap") or k:find("LuckRange") or k=="SquishyEquipped" or k=="WaxingCount" or k:find("Snow") or k:find("Gingerbread") or k:find("Pantry") then a[#a+1]=k.."="..tostring(v):gsub("\n","/"):sub(1,160) end end table.sort(a) print(me,"ATTR",table.concat(a," "):sub(1,1800))
local d=SAB and SAB.PX and SAB.PX.data() or {} local g={} for _,p in ipairs(d.pets or {}) do if p.name=="Swan" or p.name=="BobaAxolotl" then local k=(p.variant or "").." "..p.name g[k]=(g[k] or 0)+1 end end print(me,"PETS",#(d.pets or {}),J(g),"team",tostring(SAB and SAB.TM and SAB.TM.current),"shared",J(T.shr and T.shr.now))
print(me,"T",tostring(T.VERSION or T.ver or T.v),"BEST",tostring(T.BEST),"bank",tostring(T.bankT and T.bankT.msg),"pts",tostring(T.clan and T.clan.points),"x11",tostring(T.x11 and T.x11.msg))
if me=="o_oFlame3" then
  local okc,v=pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local D=okc and v.data or {} local c=D.clan or {}
  print("CLAN",c.name,"lv",c.level,"xp",c.xp,"members",type(c.members)=="table" and #c.members or "?","BANK",J(D.bank,2600))
  local gw=D.gw or {} local dd=gw.derby or {} local o={} for k,x in pairs(dd) do o[#o+1]=k.."="..(type(x)=="table" and J(x,260) or tostring(x)) end table.sort(o) print("DERBY",table.concat(o," | "):sub(1,2600))
  local ga={} for k,x in pairs(gw) do if type(x)~="table" then ga[#ga+1]=k.."="..tostring(x) end end print("GW",table.concat(ga," "))
  print("TASKS",J(D.tasks,900))
  local ra={} for k,x in pairs(RS:GetAttributes()) do ra[#ra+1]=k.."="..tostring(x):sub(1,60) end table.sort(ra) print("RSATTR",table.concat(ra," "):sub(1,5000))
  print("ECON",tostring(select(2,pcall(readfile,"SAB/team/econ.txt"))):sub(1,1600))
  if SAB.FU and SAB.FU.dreamTeams then for _,t in ipairs(SAB.FU.dreamTeams) do print("DREAM",t.role,t.team,table.concat(t.names,", ")) end end
  local PI=require(RS.Modules.PetInfo) print("SWANVAL",PI.boostValue("Swan","Huge"),PI.boostValue("BobaAxolotl","Huge"),"group",tostring(PI.capGroup("Swan")),tostring(PI.capGroup("BobaAxolotl")))
  local pen={} for _,x in ipairs(workspace:GetDescendants()) do if x:IsA("Model") and x.Name=="Swan" then pen[#pen+1]=x:GetFullName():sub(1,80) end if #pen>5 then break end end print("SWANS IN WORLD",#pen,table.concat(pen," "))
  print("LOG",J(T.log and {table.unpack(T.log,math.max(1,#T.log-25))},4500))
end
