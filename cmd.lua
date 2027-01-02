--id:1798926267173
--to:all
local LP=game.Players.LocalPlayer local T=getgenv().SAB_TEAM local n=workspace:GetServerTimeNow()
local a,h=pcall(T.snowHold,n)
print(B.me,"T",os.time(),"flakes",tostring(LP:GetAttribute("Snowflakes")),"total",tostring(LP:GetAttribute("SnowflakesTotal")),"snowHold",tostring(h),"pulls",tostring(LP:GetAttribute("GoldenPulls")),"wrapped",tostring(LP:GetAttribute("GiftsWrapped")))
