--id:1798321855046
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local r=game.ReplicatedStorage.Remotes.ClanRequest local ok,a,b=pcall(function() return r:InvokeServer("state") end)
local d=type(b)=="table" and b or type(a)=="table" and (a.data or a) or {}
local function dump(t,l) if type(t)~="table" then return tostring(t) end local o={} for k,v in pairs(t) do if type(v)=="table" then if l>0 then o[#o+1]=tostring(k).."={"..dump(v,l-1).."}" end else o[#o+1]=tostring(k).."="..tostring(v) end end return table.concat(o,",") end
print(B.me,"points",tostring(d.points),"| shop",dump(d.shop or d.bought or {},2):sub(1,700)) local ks={} for k,v in pairs(d) do ks[#ks+1]=k..":"..type(v) end table.sort(ks) print("  keys",table.concat(ks," "):sub(1,600))
