--id:1798577440815
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM
local PF=getgenv().SAB.PF
print("@@",B.me,"now",os.date("%H:%M:%S"),os.time(),"v"..T.version,"pid",T.myPid(),"up",math.floor(os.clock()-T.loadedAt),"run",tostring(getgenv().SAB.S.running),"srv",T.serverKind(),"job",tostring(game.JobId):sub(1,8),"closer",tostring(T.closerOn()),"armed",tostring(T.reopenOn()),"gb",T.rc.gb,"memReal",PF.memReal,"msg",tostring(T.rc.msg))
local r=T.reopenRead(T.me)
local h={} for _,x in ipairs(r.hist or {}) do h[#h+1]=type(x)=="number" and os.date("%d-%H:%M:%S",x) or tostring(x) end
print("R closed",r.closed and os.date("%d-%H:%M:%S",r.closed),"back",r.back and os.date("%d-%H:%M:%S",r.back),"why",r.why,"hist",table.concat(h," "))
if type(T.log)=="table" then local n=0 for i=1,#T.log do local l=tostring(T.log[i]) local s=l:lower()
 if s:find("reopen") or s:find("clos") or s:find("full") or s:find("unattach") or s:find("gb") or s:find("memory") or s:find("duplicate") or s:find("server") or i<=2 then n=n+1 if n<=40 then print("L",l:sub(1,220)) end end end print("log lines",#T.log,"matched",n) else print("T.log type",type(T.log)) end
if T.role=="main" then
 local function age(t) return t and (os.time()-t) end
 local ok,fs=pcall(listfiles,"SAB/closer") if ok then local o={} for _,f in ipairs(fs) do o[#o+1]=tostring(f):match("[^/\\]+$") end print("FILES",table.concat(o," "):sub(1,280)) if #table.concat(o," ")>280 then print("FILES2",table.concat(o," "):sub(281,560)) end end
 for _,n in ipairs({"SAB/closer/helper.txt","SAB/closer/look.txt","SAB/closer/log.txt","SAB/closer/unattached.txt","SAB/unattached.txt","SAB/team_reopen.txt","SAB/going_offline.txt"}) do
  if isfile(n) then local b=readfile(n) print("== "..n.." len "..#b) b=b:sub(-6000) for l in b:gmatch("[^\r\n]+") do print("  "..l) end else print("== "..n.." none") end end
 if ok then for _,f in ipairs(fs) do local s=tostring(f):match("[^/\\]+$") if s:find("^alive_") or s:find("^close_") or s:find("^leaving_") or s:find("^boot_") or s:find("^early_") then print("F "..s..": "..readfile(f):gsub("[\r\n]+"," "):sub(1,160)) end end end
end
