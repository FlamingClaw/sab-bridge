--id:1798320588629
--to:all
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local me=B.me
local PI=require(game.ReplicatedStorage.Modules.PetInfo) local d=SAB.PX.data() or {} local by={} for _,p in ipairs(d.pets or {}) do by[p.id]=p end
local eq={} for _,id in pairs(d.equipped or {}) do local p=by[id] if p then eq[#eq+1]=((p.variant or "") ~= "" and p.variant.." " or "")..p.name end end table.sort(eq)
print(me,"WORN",table.concat(eq,", "),"| SOCIAL",tostring(T.SOCIAL and T.SOCIAL[T.me]),"derbyPull",tostring(T.derbyPullOn and T.derbyPullOn()))
print(me,"PRES n",tostring(T.pres and T.pres.n),"butters",tostring(T.pres and T.pres.butters),"snow",tostring(T.snow and T.snow.msg),"xmasAt",tostring(T.xmasAt),"clock",os.clock())
local w={} for _,n in ipairs({"IceCupButter","TornadoPotatoButter","CheesyPretzelButter","TteokbokkiButter","FireNoodlesButter"}) do local ok,x=pcall(function() return SAB.IX.want(n) end) w[#w+1]=n.."="..tostring(ok and x) end print(me,"INDEXWANT",table.concat(w," "))
local L={} for _,l in ipairs(T.log or {}) do local s=tostring(l) if s:find("PRESENT") or s:find("Christmas") or s:find("GUILD BANK") or s:find("SNOW") or s:find("Swan") or s:find("bonus") or s:find("rror") then L[#L+1]=s:sub(1,170) end end print(me,"LOG",#(T.log or {}),table.concat(L," || "):sub(1,1500))
print(me,"PRESATTR",(function() local a={} for k,v in pairs(LP:GetAttributes()) do local l=k:lower() if l:find("minutes") or l:find("today") or l:find("saved") or l:find("golden") or l:find("glazecharge") then a[#a+1]=k.."="..tostring(v) end end return table.concat(a," ") end)())
