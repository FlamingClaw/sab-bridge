--id:1798562697882
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer local ok,w=pcall(function() return game.ReplicatedStorage.Remotes.WrappingAction:InvokeServer("state") end) local q={} for k,v in pairs(T.clan.left or {}) do q[#q+1]=k.."="..tostring(v) end
local e=0 local ex={} for _,l in ipairs(T.log) do l=tostring(l) if l:lower():find("error") or l:find("refused") or l:find("gave up") or l:find("stopped:") or l:find("could not") or l:find("sold") then e=e+1 if #ex<4 then ex[#ex+1]=l:sub(1,150) end end end
print(B.me,"wrap",type(w)=="table" and tostring(w.today).."/"..tostring(w.cap),"GB",tostring(LP:GetAttribute("Snowflakes")),"quests left",table.concat(q," "),"robux",tostring(getgenv().SAB_NOROBUX and getgenv().SAB_NOROBUX.n),"problems",e,table.concat(ex," || "))
