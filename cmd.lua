--id:1796952698659
--to:all
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local T = getgenv().SAB_TEAM
local function st() local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(s) == "table" and (s.data or s) or {} return d end
local d0 = st()
local m0 = d0.gw and d0.gw.derby and d0.gw.derby.mine or 0
local rolls = 0
local plot = T.plot and T.plot() or nil
local cons = {}
for _, inst in ipairs(workspace:GetDescendants()) do end
local a = {} for k, v in pairs(LP:GetAttributes()) do local kl = k:lower() if kl:find("roll") or kl:find("luck") or kl:find("speed") then a[#a+1] = k .. "=" .. tostring(v) end end table.sort(a)
if LP.Name == "o_oFlame3" then local c = d0.clan or {} print("CLAN", "times1", tostring(c.times1), "xpFrom", tostring(c.xpFrom), "perks", game:GetService("HttpService"):JSONEncode(c.perks or {}):sub(1, 600)) end
task.wait(60)
local d1 = st()
local m1 = d1.gw and d1.gw.derby and d1.gw.derby.mine or 0
print(B.me, "derby/min", m1 - m0, "(" .. m0 .. "->" .. m1 .. ")", "role", tostring(T.role), "full", tostring(T.full), "derbyTeam", tostring(T.derbyTeamOn), "camp", tostring(T.campFirst), "|", table.concat(a, ","):sub(1, 500))
