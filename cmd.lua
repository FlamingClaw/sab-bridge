--id:1798528221391
--to:o_oFlame3
if getgenv().SAB_TEAM.role~="main" then return end
local ok,b=pcall(readfile,"SAB/closer/look.txt") print(b)
local live={} for _,f in ipairs(listfiles("SAB/closer")) do local pid=tostring(f):match("alive_(%d+)%.txt") if pid then local t=tonumber(readfile(f):match("t=(%d+)") or 0) if os.time()-t<60 then live[pid]=true end end end
for pid,age,udp in tostring(b):gmatch("pid=(%d+) acct=%S+ age=(%d+) window=%S+ udp=(%S+)") do if not live[pid] and udp=="0" then writefile("SAB/closer/close_"..pid..".txt",("pid=%s\nacct=PINKYSAYSG\nt=%d\nwhy=kicked: server is full\n"):format(pid,os.time())) print("asked to close",pid) end end
task.wait(8) print(tostring(readfile("SAB/closer/log.txt")):sub(-420))
