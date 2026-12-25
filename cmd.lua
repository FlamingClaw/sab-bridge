--id:1798206974113
--to:all
local G=getgenv() local l={} for k in pairs(G) do if type(k)=="string" and k:find("^MEM") then l[#l+1]=k end end print(B.me,"left over",table.concat(l,","),"FASTPULL",tostring(G.SAB_TEAM_FASTPULL),"pulls",game.Players.LocalPlayer:GetAttribute("PetPullCount"),"hand",game.Players.LocalPlayer:GetAttribute("SquishyEquipped"))
