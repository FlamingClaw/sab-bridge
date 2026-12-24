--id:1798116462327
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local HS=game:GetService("HttpService") local T=getgenv().SAB_TEAM local LP=game.Players.LocalPlayer
local ok,v=pcall(function() return game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") end)
local d=v and v.data or {}
local function j(x) local o,s=pcall(HS.JSONEncode,HS,x) return o and s or tostring(x) end
print(B.me,"pts",d.points,"clan",j(d.clan):sub(1,700)) 
if B.me=="o_oFlame3" then print("bank",j(d.bank):sub(1,2500)) print("goal",j(d.goal):sub(1,500)) print("shop",j(d.shop):sub(1,1800)) end
print("v",T.version,"dice",LP:GetAttribute("DiceTickets"),"waxing",LP:GetAttribute("WaxingCount"),"job",game.JobId:sub(1,8))
