--id:1798530949669
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM print(B.me,"v"..T.version,T.clan.done.."/"..T.clan.n,"mode",tostring(T.mode):sub(1,170)) for _,l in ipairs(T.log) do l=tostring(l) if l:find("QUEST") or l:lower():find("error") or l:find("attempt") or l:find("REOPEN") or l:find("gave") then print("  ",l:sub(1,220)) end end
