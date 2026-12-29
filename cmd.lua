--id:1798523276444
--to:o_oFlame3,FlamedYou2
local S,T=getgenv().SAB,getgenv().SAB_TEAM local LP=game.Players.LocalPlayer local TM,PX=S.TM,S.PX local I=PX.info()
print("##",B.me,"finished",TM.finished,"glazed",TM.glazed,"gSeen",TM.gSeen,"doneN",TM.doneN)
if T.role=="main" then
 for k,v in pairs(I) do if type(v)~="table" and type(v)~="function" then print("  I",k,v) elseif tostring(k):lower():find("long") or tostring(k):lower():find("wax") or tostring(k):lower():find("social") or tostring(k):lower():find("gift") then print("  I",k,type(v)) if type(v)=="table" then for a,b in pairs(v) do print("     ",a,b) end end end end
 for _,n in ipairs({"Snail","Elephant","PolarBear"}) do local b=I.Pets[n].boost local o={} for a,c in pairs(b) do o[#o+1]=a.."="..tostring(c) end print("  ",n,table.concat(o," "),"|",tostring(I.Pets[n].desc or I.Pets[n].text or I.Pets[n].blurb)) end
end
local SI=nil pcall(function() SI=require(game.ReplicatedStorage.Modules.SquishyInfo) end)
local ws=S.S.plot and S.S.plot:FindFirstChild("WaxStations") local t=PX.srv() local i=0
for _,s in ipairs(ws and ws:GetChildren() or {}) do if s:GetAttribute("HasSquishy") and i<(T.role=="main" and 24 or 6) then i=i+1 local nm=T.waxName(s) local v=SI and SI[nm] local a={} for k,x in pairs(s:GetAttributes()) do if tostring(k):find("^Pour") then a[#a+1]=k:sub(5).."="..tostring(type(x)=="number" and math.floor(x*10)/10 or x):sub(1,16) end end table.sort(a) print("  ",s.Name,nm,v and v.rarity,"dur",v and v.waxDuration,"left",TM.left(s),table.concat(a," ")) end end
if T.role=="main" then for _,x in ipairs(S.logAll or {}) do x=tostring(x) if x:find("wax done") or x:find("GLAZED") or x:find("rebuilt") or x:find("share with me") then print("   "..x:sub(1,170)) end end end
