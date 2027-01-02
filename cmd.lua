--id:1798926503011
--to:o_oFlame3
local S,T=getgenv().SAB,getgenv().SAB_TEAM local r=game.ReplicatedStorage.Remotes.ClanRequest local R=getgenv().SP_ROLLS
local ok,v=pcall(function() return r:InvokeServer("state") end) local dd=ok and v and v.data and v.data.gw and v.data.gw.derby print(B.me,os.date("%H:%M:%S"),"score",dd and dd.score,"mine",dd and dd.mine)
local ok2,d=pcall(function() return r:InvokeServer("gw","top") end) local function dump(t,n) if type(t)~="table" then return tostring(t) end if n>4 then return ".." end local o,c={},0 for k,x in pairs(t) do c=c+1 if c<=9 then o[#o+1]=tostring(k).."="..dump(x,n+1) end end return "{"..table.concat(o,",").."}" end
local function find(t,n) if type(t)~="table" or n>5 then return end if type(t[1])=="table" and t[1].nm and t[1].s then return t end for _,x in pairs(t) do local f=find(x,n+1) if f then return f end end end
local rows=ok2 and find(d,0) if rows then for i=1,4 do local x=rows[i] if x then print("  TOP",i,x.nm,x.s) end end else print("  TOP?",dump(d,0):sub(1,300)) end
