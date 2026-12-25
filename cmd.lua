--id:1798206905016
--to:PINKYSAYSG
if B.me~="PINKYSAYSG" then return end local G=getgenv() local T=G.SAB_TEAM local LP=game.Players.LocalPlayer
local function c() return LP:GetAttribute("PetPullCount") end
local a,h=c(),T.hu.pulls task.wait(15) print("as deployed 15 s: pulls",c()-a,"holdPull calls",T.hu.pulls-h,"hand",LP:GetAttribute("SquishyEquipped"))
local old=G.SAB_TEAM_FASTPULL G.SAB_TEAM_FASTPULL=false a,h=c(),T.hu.pulls task.wait(25) print("FASTPULL=false 25 s: pulls",c()-a,"holdPull calls",T.hu.pulls-h,"hand",LP:GetAttribute("SquishyEquipped"))
G.SAB_TEAM_FASTPULL=old print("restored",tostring(G.SAB_TEAM_FASTPULL))
