--id:1798323308439
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local r=game.ReplicatedStorage.Remotes.ChristmasPassAction local ok,st=pcall(function() return r:InvokeServer("state") end)
local x=type(st)=="table" and st.extra or {} local o={} for k,v in pairs(x) do o[#o+1]=k.."="..(type(v)=="table" and "{"..(function() local q={} for a,b in pairs(v) do q[#q+1]=tostring(a)..":"..tostring(b) end return table.concat(q,",") end)().."}" or tostring(v)) end
print(B.me,"rank",tostring(st.rank),"ready",tostring(game.Players.LocalPlayer:GetAttribute("ChristmasPassReady")),table.concat(o," "),"boosts",tostring(game.Players.LocalPlayer:GetAttribute("SavedBoosts")):sub(1,90))
