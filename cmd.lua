--id:1798203080363
--to:o_oFlame3,Trashgame6o9o
local G=getgenv() local SAB,T,LP=G.SAB,G.SAB_TEAM,game.Players.LocalPlayer
local o={} local function p(...) local t=table.pack(...) for i=1,t.n do t[i]=tostring(t[i]) end o[#o+1]=table.concat(t," ") end
p(B.me,os.date("%H:%M:%S"))
local r=game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State",nil)
local s=r.state
for k,v in pairs(s) do if type(v)~="table" then p(" S",k,v) else local n=0 for _ in pairs(v) do n=n+1 end p(" S",k,"table",n) end end
local c={} for _,e in ipairs(s.entries or {}) do local k=(e.name.."/"..tostring(e.glaze)) c[k]=(c[k] or 0)+1 end
for k,v in pairs(c) do p(" E",k,v) end
for i,e in ipairs(s.stored or {}) do if i<=60 then local a={} for k,v in pairs(e) do a[#a+1]=k.."="..tostring(v) end p(" D",table.concat(a,",")) end end
local si=require(game.ReplicatedStorage.Modules.SquishyInfo)
local l={} for k,v in pairs(si) do if type(v)=="table" then l[#l+1]={k,v} end end
local one=l[1] if one then for k,v in pairs(one[2]) do p(" F",one[1],k,v) end end
local inc=function(v) return tonumber(v.income) or 0 end
table.sort(l,function(a,b) return inc(a[2])<inc(b[2]) end)
for _,e in ipairs(l) do local v=e[2] p(" I",e[1],v.rarity,v.income,v.price or v.cost,v.waxTime or v.waxtime or v.waxSeconds or v.wax) end
p(" log") for i=1,math.min(#(SAB.LOG or {}),0) do p(SAB.LOG[i]) end
B.post("p2_"..B.me,table.concat(o,"\n")) print(B.me,"ok",#o)
