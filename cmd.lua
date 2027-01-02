--id:1798882145960
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM
print("##",B.me,"v"..tostring(T.version),"pid",T.myPid(),"up",math.floor(os.clock()-T.loadedAt),"now",os.time(),os.date("%m-%d %H:%M:%S"),"closer",tostring(T.closerOn()),"armed",tostring(T.reopenOn()),"lim",tostring(T.rc and T.rc.gb),"msg",tostring(T.rc and T.rc.msg))
pcall(function() print("mem",getgenv().SAB.PF.memReal,"run",tostring(getgenv().SAB.S.running),"srv",T.serverKind()) end)
local r=T.reopenRead(T.me)
print("closed",r.closed and os.date("%m-%d %H:%M:%S",r.closed),"back",r.back and os.date("%m-%d %H:%M:%S",r.back),"why",tostring(r.why))
local h={} for _,x in ipairs(r.hist or {}) do h[#h+1]=type(x)=="number" and os.date("%d %H:%M:%S",x) or tostring(x) end print("hist",table.concat(h,", "))
if T.role=="main" then
 for _,f in ipairs({"SAB/team_reopen.txt","SAB/closer/helper.txt","SAB/closer/look.txt"}) do local ok,b=pcall(readfile,f) print("==",f) print(ok and tostring(b) or "unreadable") end
 local ok,b=pcall(readfile,"SAB/closer/log.txt") print("== log") print(ok and tostring(b):sub(-9000) or "unreadable")
 for _,f in ipairs(listfiles("SAB/closer")) do print("file",f) if f:find("early_") or f:find("unattached") or f:find("alive_") or f:find("close_") then local o,c=pcall(readfile,f) print("  ",o and tostring(c):sub(-500):gsub("\n"," | ") or "?") end end
end
local n=0 print("== tlog",type(T.log)=="table" and #T.log)
if type(T.log)=="table" then for i=1,#T.log do local s=tostring(T.log[i]) local l=s:lower() if l:find("reopen") or l:find("clos") or l:find("memory") or l:find("full") or l:find("attach") or l:find("window") or l:find("rejoin") or l:find("loaded") then n=n+1 if n<=40 then print(s:sub(1,220)) end end end end
