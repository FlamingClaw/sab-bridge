--id:1798324801437
--to:all
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer
print(B.me,os.date("%H:%M:%S"),"v"..T.version,"n",T.dw.n,"live",tostring(T.dw.live),"full",tostring(T.full),"can",tostring(T.dw.can),"snow",tostring(T.snow and T.snow.msg))
print(isfile(T.DSFILE) and readfile(T.DSFILE) or "nofile")
print("until end", 1798855200-os.time())
