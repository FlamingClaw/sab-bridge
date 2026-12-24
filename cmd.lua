--id:1798115208359
--to:o_oFlame3,FlamedYou2,PINKYSAYSG
local ok,s=pcall(function() return game.ReplicatedStorage.Remotes.AdventAction:InvokeServer("state") end)
local function dump(t,d) d=d or 0 if type(t)~="table" then return tostring(t) end if d>3 then return ".." end local o={} for k,v in pairs(t) do o[#o+1]=tostring(k).."="..dump(v,d+1) end table.sort(o) return "{"..table.concat(o,",").."}" end
local L={} for _,p in ipairs({"DailyBoostEndsAt","AdventReady"}) do L[#L+1]=p.."="..tostring(game.Players.LocalPlayer:GetAttribute(p)) end
print(B.me,ok,dump(s):sub(1,1500),table.concat(L," "))
