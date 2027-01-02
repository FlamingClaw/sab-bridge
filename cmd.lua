--id:1798894378087
--to:all
if B.me~="PINKYSAYSG" and B.me~="trashgame6o9" then local T=getgenv().SAB_TEAM print(B.me) for _,x in ipairs(T.log or {}) do if tostring(x):find("QUEST LANE") then print("  ",tostring(x):sub(1,230)) end end return end
local T=getgenv().SAB_TEAM print(B.me,"bad",T.ql.bad,"spent",T.ql.spent,"need",T.ql.need,"QLMAX",T.qlMax())
for _,x in ipairs(T.log or {}) do print("  ",tostring(x):sub(1,250)) end
for _,q in ipairs(T.clan.rares or {}) do print("  rare",q.id,q.text,"left",q.left,"rank",q.rank) end
