--id:1798554744142
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM print(B.me,"placeVersion",game.PlaceVersion,"server up h",string.format("%.2f",workspace.DistributedGameTime/3600),"run",tostring(getgenv().SAB.S.running),"viewport",tostring(workspace.CurrentCamera.ViewportSize)) local ok,b=pcall(readfile,"SAB/closer/early_"..B.me..".txt") if ok then for t in b:gmatch("%d+") do print("   sent away",os.date("%H:%M:%S",tonumber(t))) end end
if T.role=="main" then local ok,l=pcall(readfile,"SAB/closer/look.txt") print(l) end
