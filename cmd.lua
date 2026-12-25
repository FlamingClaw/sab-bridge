--id:1798206879044
--to:PINKYSAYSG,FlamedYou2,trashgame6o9
local G=getgenv() local T=G.SAB_TEAM local o={} for k,v in pairs(T.hp or T.holdPull or {}) do if type(v)~="table" and type(v)~="function" then o[#o+1]=k.."="..tostring(v) end end
local r={} for _,n in ipairs({"derbyPullOn","rollWanted","freeStations","anyRoom","rollingNow","ghostBusy"}) do if type(T[n])=="function" then local ok,v=pcall(T[n]) r[#r+1]=n.."="..tostring(v) end end
local p,w if G.SAB.QX then p,w=G.SAB.QX.lever() end
print(B.me,"clock",math.floor(os.clock()),table.concat(o," "),"|",table.concat(r," "),"| lever",p and tostring(p.Enabled),"AtOwnLever",game.Players.LocalPlayer:GetAttribute("AtOwnLever"))
