--id:1798280810238
--to:o_oFlame3
local T,S=getgenv().SAB_TEAM,getgenv().SAB local f=0 for i=1,40 do if not S.S.running then f=f+1 end task.wait(0.5) end print(B.me,"not running in",f,"of 40 looks;",T.mode:sub(1,120)) for i=math.max(1,#T.log-9),#T.log do print("  ",tostring(T.log[i]):sub(1,150)) end
