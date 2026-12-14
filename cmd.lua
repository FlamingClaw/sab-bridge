--id:1797238124325
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
local function st() local ok, s = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end) local d = ok and type(s) == "table" and (s.data or s) or {} return d end
local function mine(d) for _, p in ipairs((d.gw or {}).derby and d.gw.derby.points or {}) do if p.u == LP.UserId then return p end end return {} end
local a = mine(st())
local p0, ar0 = T.dp.pulls, 0
local modes = {}
local t0 = os.clock()
while os.clock() - t0 < 60 do local m = tostring(T.mode or ""):sub(1, 50) modes[m] = (modes[m] or 0) + 1 task.wait(2) end
local b = mine(st())
local md = {} for k, v in pairs(modes) do md[#md+1] = v .. "x " .. k end table.sort(md, function(x, y) return tonumber(x:match("^%d+")) > tonumber(y:match("^%d+")) end)
local function dk(k) return ((b.k or {})[k] or 0) - ((a.k or {})[k] or 0) end
print(B.me, "per min: total", (b.d or 0) - (a.d or 0), "r", dk("r"), "h", dk("h"), "s", dk("s"), "g", dk("g"), "x", dk("x"), "| pullOn", tostring(T.derbyPullOn()), "dp", T.dp.pulls - p0, "AR", tostring(LP:GetAttribute("AutoRollOn")), "rs", tostring(LP:GetAttribute("PetRollSpeed")), "camp", tostring(T.campFirst), "|", table.concat(md, " ; "):sub(1, 200))
