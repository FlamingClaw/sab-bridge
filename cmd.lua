--id:1798151952401
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer
local s="" if B.me=="o_oFlame3" then local ok,v=pcall(function() return game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") end) local d=ok and v.data and v.data.gw and v.data.gw.derby for _,x in ipairs(d and d.standings or {}) do s=s..tostring(x.nm).."="..tostring(x.s).." " end end
print(B.me,"hud",tostring(LP.PlayerGui.MainGui.Enabled),"card",tostring(T.clan.card~=nil),"tries",T.wc.tries,"collected",T.wc.n,"week",tostring(T.wc.week),"pts",T.clan.points,s)
for _,l in ipairs(T.log) do if l:find("Derby result") or l:find("Weekly Cash") then print("  ",l:sub(1,190)) end end
