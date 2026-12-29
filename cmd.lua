--id:1798535040481
--to:PINKYSAYSG,Trashgame6o9o,Lightning_God121,trashgame6o9
local S,T=getgenv().SAB,getgenv().SAB_TEAM
print(B.me,"up",math.floor(os.clock()-T.loadedAt),"now",os.time()) print("  file",(tostring(isfile("SAB/team_quest_"..B.me..".txt") and readfile("SAB/team_quest_"..B.me..".txt")):gsub("\n"," ; ")):sub(1,400))
for _,w in ipairs(T.qlWaxes()) do if not w.derby then print("  wax",tostring(w.id):sub(1,40),w.name,"left",math.floor(w.left/60).."m",w.best and "best" or "") end end
for _,t in ipairs(T.clan.texts) do print("  ",t) end
for _,l in ipairs(S.logAll or {}) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if (l:find("WAXED") or l:find("BOUGHT") or l:find("SOLD") or l:find("landed") or l:find("finished")) and (l:find("Guava") or l:find("Panna") or l:find("Kiwi") or l:find("Mooncake") or l:find("Fruit Pop") or l:find("Pretzel") or l:find("Tornado") or l:find("Tteok") or l:find("Ice Cup") or l:find("Rainbow") or l:find("Dino") or l:find("Smores") or l:find("Cereal") or l:find("Animal")) then print("   C",l:sub(1,140)) end end
for _,l in ipairs(T.log) do l=tostring(l) if l:find("sold") or l:find("SLOT") or l:find("quest") and not l:find("LANE") then print("   T",l:sub(1,170)) end end
