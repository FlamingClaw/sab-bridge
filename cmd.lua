--id:1798155830227
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer
print(B.me,"v"..T.version,os.date("%H:%M"),"| adv",T.adv.msg,"| job",game.JobId:sub(1,6),"| held",tostring(LP:GetAttribute("SquishyEquipped")),"gold",tostring(LP:GetAttribute("GoldenPulls") or LP:GetAttribute("GoldenPull")),"heap",math.floor(gcinfo()/1024),"up",math.floor(workspace.DistributedGameTime/60))
for _,l in ipairs(T.log) do if l:find("ADVENT") or l:find("ingerbread") then print("   ",l:sub(1,180)) end end
