--id:1795365067748
local B = ...
local out = {}
local function p(...) local t = {} for i = 1, select("#", ...) do t[#t + 1] = tostring(select(i, ...)) end out[#out + 1] = table.concat(t, " ") end
local ps = game.Players.LocalPlayer.PlayerScripts
local function find(name) for _, d in ipairs(ps:GetDescendants()) do if d.Name == name then return d end end end
for _, nm in ipairs({ "PotatoModeHandler", "LocalToppingsHandler", "ToppingCullHandler", "IdleStationCull", "LockedFloorCull", "FairyLightsCull", "HidePlayers", "BoardHide", "SettingsHandler" }) do
    local m = find(nm)
    if m then
        local ok, src = pcall(decompile, m)
        B.post("src_" .. nm, (ok and type(src) == "string") and src or ("decompile failed: " .. tostring(src)))
        p(nm, m:GetFullName(), m.ClassName, ok and #tostring(src) or "fail")
    else p(nm, "not found") end
end
-- who names these things (one look each)
local want = { FireworkEffect = true, DotonboriMark = true, Toppings = true, Glints = true, Petal = true, InfoGui = true, StarSprinkle = true, SolidWax = true, Glint = true, CandyCrystalsR = true }
local who = {}
local old
old = hookmetamethod(game, "__newindex", function(self, k, v)
    if k == "Name" and type(v) == "string" and want[v] and not checkcaller() then
        local sc = getcallingscript()
        local key = v .. " <- " .. (sc and sc:GetFullName() or "?")
        who[key] = (who[key] or 0) + 1
    end
    return old(self, k, v)
end)
task.wait(20)
hookmetamethod(game, "__newindex", old)
for k, n in pairs(who) do p(("%5d %s"):format(n, k)) end
B.post("who", table.concat(out, "\n"))
print("done", #out)
