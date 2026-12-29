--id:1798536384353
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM local o={} for k,v in pairs(T.qs) do o[#o+1]=k.."="..tostring(v) end print(B.me,"qlSlots",T.qlSlots(),"open",tostring(T.qlOpen()),"slotN",tostring(T.ql.slotN),"clock",math.floor(os.clock()),table.concat(o," ")) for _,w in ipairs(T.qlWaxes()) do if not w.derby and not w.best then print("  ",w.name,math.floor(w.left)) end end print("  rares",#(T.clan.rares or {}),T.clan.texts[1])
