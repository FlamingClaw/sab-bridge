--id:1798894485557
--to:all
local T,SAB=getgenv().SAB_TEAM,getgenv().SAB
print(B.me,"clock",math.floor(os.clock()),"os.time",os.time(),"tick",math.floor(tick()),"HQ",math.floor(workspace.DistributedGameTime),"ver",tostring(version and version()),"place",game.PlaceVersion)
if T.role=="main" then
 print("HISTDIR",T.HISTDIR)
 for _,n in ipairs(T.ACCOUNTS) do local ok,b=pcall(readfile,T.HISTDIR.."/"..n..".csv") local o={}
  for l in tostring(ok and b or ""):gmatch("[^\n]+") do local f={} for v in (l..","):gmatch("([^,]*),") do f[#f+1]=v end local t=tonumber(f[1]) if t and t>1798520000 then o[#o+1]=(t-1798520000)..":"..l:match(",(.*)$") end end
  print("CSV",n,#o) for i=1,#o,6 do print("C "..n.." "..table.concat(o,";",i,math.min(#o,i+5))) end
 end
 local ok,h=pcall(readfile,"SAB/team_health.txt") print("HEALTH\n"..tostring(h))
 print("rates",T.rates and T.rates.dph)
 local ok,l=pcall(readfile,"SAB/closer/look.txt") print(l)
end
