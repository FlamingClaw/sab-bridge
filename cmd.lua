--id:1798534922937
--to:o_oFlame3
-- closes this client for its memory, the same way T.reopenStep does (hands empty first)
local T,SAB=getgenv().SAB_TEAM,getgenv().SAB
print(B.me,"real GB",("%.1f"):format(SAB.PF.memReal/1024),"busy",tostring(T.offBlock()))
task.spawn(function() for _=1,20 do SAB.S.running=false task.wait(4) if not T.offBlock() then T.closeMe(("%.1f GB of memory"):format(SAB.PF.memReal/1024),T.offBlock) SAB.S.running=true return end SAB.S.running=true task.wait(3) end print("never free") end)
