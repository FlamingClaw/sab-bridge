--id:1798203014513
--to:o_oFlame3,trashgame6o9
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local o = {}
local a = {} for _, k in ipairs({ "GuildPetGifts", "IncomePerSecond", "SteadyIncomePerSecond", "PetIncomeMult", "FriendBoost", "CampfireBoost", "MoneyMult", "DailyBoostEndsAt", "WrapSnowDayEnds", "BoardValueStackIncome", "PetSocialWax", "PetOfflineMult", "GuildPerkWax", "GuildPerkLuck" }) do a[#a + 1] = k .. "=" .. tostring(LP:GetAttribute(k)) end
o[#o + 1] = table.concat(a, " ; "):gsub("\n", " / ")
local c = T.clan or {}
local cl = {} for k, v in pairs(c) do if type(v) ~= "table" and type(v) ~= "function" then cl[#cl + 1] = k .. "=" .. tostring(v) end end
o[#o + 1] = "CLAN " .. table.concat(cl, " ")
-- GUI texts that mention money / income / boost (MainGui only, bounded)
local n, seen = 0, {}
for _, g in ipairs(LP.PlayerGui.MainGui:GetDescendants()) do
  n = n + 1 if n > 60000 then break end
  if (g:IsA("TextLabel") or g:IsA("TextButton")) and #g.Text < 160 then
    local s = g.Text:lower()
    if (s:find("%% money") or s:find("% income") or s:find("x money") or s:find("%% cash") or s:find("offline")) and not seen[g.Text] then seen[g.Text] = true o[#o + 1] = g:GetFullName():sub(-60) .. " :: " .. g.Text:gsub("\n", " / ") end
  end
end
-- leaderboards in the world
local lb = {}
for _, m in ipairs(workspace:QueryDescendants("[$Stat]")) do
  if m:GetAttribute("Stat") ~= nil then
    local sg = m:FindFirstChildWhichIsA("SurfaceGui", true)
    local L = sg and sg:FindFirstChild("List", true)
    local rows, k = {}, 0
    if L then for _, r in ipairs(L:GetChildren()) do local u, v = r:FindFirstChild("Username"), r:FindFirstChild("Value") or r:FindFirstChild("Amount") or r:FindFirstChild("Score") if u and r:FindFirstChild("Rank") then rows[#rows + 1] = r.Rank.Text .. " " .. (v and v.Text or "?") end end end
    lb[#lb + 1] = tostring(m:GetAttribute("Stat")) .. "[" .. m.Name .. "] n=" .. #rows .. ": " .. table.concat(rows, " | "):sub(1, 900)
  end
end
o[#o + 1] = "BOARDS " .. table.concat(lb, "\n")
o[#o + 1] = "desc " .. n
B.post("st2", table.concat(o, "\n")) print(B.me, "ok")
