--id:1798245837475
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM print(B.me,os.date("%H:%M:%S"),"v"..T.version,"dw",tostring(T.dw.on),T.dw.why:sub(1,110),"| left stack",tostring(T.clan.left.stack),"rare",tostring(T.clan.left.rare),tostring(T.clan.rareRar),"stored",T.qs.stored,"want",T.qs.want,"rank",T.qs.rank)
for _,l in ipairs(T.log) do local x=tostring(l) if not x:find("pets the others") and not x:find("gift reveal") and not x:find("PETS") then print("   ",x:sub(1,165)) end end
