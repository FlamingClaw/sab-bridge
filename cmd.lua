--id:1798117115794
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local g=LP.PlayerGui.MainGui:FindFirstChild("BoostCardGui")
local n=0 local ok,cs=pcall(getconnections,game:GetService("ReplicatedStorage").Remotes.BoostWon.OnClientEvent) for _,c in ipairs(ok and cs or {}) do n=n+1 end
local ex=g and g.Dialog:FindFirstChild("ExitButton") local ok2,c2=pcall(getconnections,ex.Activated)
print(B.me,"card visible",tostring(g and g.Visible),"MainGui enabled",tostring(LP.PlayerGui.MainGui.Enabled),"listeners",n,"exit conns",ok2 and #c2,"| fill",T.fill.best,"/",T.fill.cap,"waxing",LP:GetAttribute("WaxingCount"),"| saved",LP:GetAttribute("SavedBoosts"),"| luckEnds",(LP:GetAttribute("GuildPerkLuck") or 0)-workspace:GetServerTimeNow()," wax",(LP:GetAttribute("GuildPerkWax") or 0)-workspace:GetServerTimeNow(),"| firesignal",tostring(firesignal~=nil),"| bank",T.bankT.msg)
for i=math.max(1,#T.log-5),#T.log do print("  ",T.log[i]:sub(1,170)) end
