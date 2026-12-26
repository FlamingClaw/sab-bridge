--id:1798276687006
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local RS=game:GetService("ReplicatedStorage") local T=getgenv().SAB_TEAM
print(B.me,os.time(),"attr",tostring(RS:GetAttribute("WeatherCycle")):sub(1,300))
for _,l in ipairs(T.log) do local x=tostring(l) local y=x:lower() if y:find("campfire") or y:find("fire") or y:find("bought") or y:find("finish") or y:find("cannot") or y:find("stuck") then print(B.me,"LOG",x:sub(1,170)) end end
print(B.me,"mode",tostring(T.mode):sub(1,160),"pulls",T.dp.pulls,"free",tostring(T.freeStations()),"campFirst",tostring(T.campFirst))
