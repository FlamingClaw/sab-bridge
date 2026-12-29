--id:1798521852526
--to:o_oFlame3
local n={} for _,p in ipairs(game.Players:GetPlayers()) do n[#n+1]=p.Name end print("in server",table.concat(n,", ")) local ok,b=pcall(readfile,"SAB/team_reopened_Trashgame6o9o.txt") print(b) print(os.date("%H:%M:%S"))
for _,l in ipairs(getgenv().SAB_TEAM.log) do l=tostring(l) if l:find("REOPEN") then print(l) end end
