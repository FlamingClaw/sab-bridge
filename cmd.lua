--id:1798151438139
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local r=game:GetService("ReplicatedStorage").Remotes:FindFirstChild("AdventAction")
local ok,v=pcall(function() return r:InvokeServer("state") end)
local HS=game:GetService("HttpService") local ok2,j=pcall(HS.JSONEncode,HS,v)
print(B.me,"team v"..tostring(T and T.version),"job",game.JobId:sub(1,6),"run",tostring(SAB and SAB.S.running),"fps",tostring(SAB and math.floor(SAB.PF.fps or 0)),"guard",tostring(getgenv().SAB_NOROBUX and getgenv().SAB_NOROBUX.on),"held",tostring(LP:GetAttribute("SquishyEquipped")),"| advent",ok2 and j:sub(1,1300) or tostring(v))
