--id:1798925664342
--to:FlamedYou2,trashgame6o9
local RS=game:GetService("ReplicatedStorage")
local at={} for k,v in pairs(RS:GetAttributes()) do at[#at+1]=k.."="..tostring(v) end table.sort(at)
local n={} for _,m in ipairs(RS.Modules:GetChildren()) do n[#n+1]=m.Name end table.sort(n)
print(B.me,"PV",game.PlaceVersion,"T",os.time(),"ATTR",table.concat(at," ; "))
print("MODS",table.concat(n," "))
