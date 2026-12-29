--id:1798563148371
--to:Trashgame6o9o
local T,S=getgenv().SAB_TEAM,getgenv().SAB print("rc msg",T.rc.msg,"cutAt",tostring(T.rc.cutAt),"netAt",tostring(T.rc.netAt),"stuck",tostring(T.rc.stuck),"err",tostring(T.rc.err),"clock",os.clock(),"cfgAt",T.rc.cfgAt,"netTry",tostring(T.rc.netTry))
print("miss",T.fz.miss,"kind",T.cutKind(T.cutText(),T.fz.miss)) print("text",tostring(T.cutText())) print("on",T.reopenOn(),"off",tostring(T.offlineOn()),"stop",tostring(T.userStop()),"halted",tostring(T.rc.halted),"alive",tostring(S.S.alive),"others",tostring(T.othersHere()),"closer",tostring(T.closerOn()))
print("AutoStart",tostring(S.CFG.AutoStart),"running",tostring(S.S.running)) for k,v in pairs(T.fz) do io=(io or "")..k.."="..tostring(v).." " end print("fz",io)
local r=T.reopenRead(T.me) print("rec closed",r.closed,"back",r.back,"why",r.why,"hist",table.concat(r.hist,","),"now",os.time())
local L=T.log for i=math.max(1,#L-22),#L do print("  ",tostring(L[i]):sub(1,170)) end
local t0=os.clock() print("net",T.netOk(),os.clock()-t0)
