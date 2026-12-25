--id:1798202777463
--to:Lightning_God121
local G=getgenv()
G.DOBS=G.DOBS or {rows={}}
local id={} G.DOBS.id=id
local r=game:GetService("ReplicatedStorage"):FindFirstChild("ClanRequest",true)
task.spawn(function()
 while G.DOBS and G.DOBS.id==id and os.time()<1798250500 do
  local ok,a,b=pcall(function() return r:InvokeServer("state") end)
  local d=ok and (type(a)=="table" and a or b)
  local gw=type(d)=="table" and ((d.data and d.data.gw) or d.gw)
  local D=gw and gw.derby
  if D and D.standings then
   local s={} for _,x in ipairs(D.standings) do s[#s+1]=x.tg.."="..x.s end
   local p={} for _,x in ipairs(D.points or {}) do p[#p+1]=("%s:%d/h%d/r%d/s%d/x%d/g%d"):format(tostring(x.u):sub(-4),x.d,x.k.h or 0,x.k.r or 0,x.k.s or 0,x.k.x or 0,x.k.g or 0) end
   G.DOBS.rows[#G.DOBS.rows+1]=os.time().." "..table.concat(s,",").." | "..table.concat(p," ")
   if #G.DOBS.rows>400 then table.remove(G.DOBS.rows,1) end
  end
  task.wait(60)
 end
end)
print(B.me,"obs on")
