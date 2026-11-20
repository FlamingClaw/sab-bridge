--id:1795163795620
local B = ...
local LP = game.Players.LocalPlayer
print("player", LP.Name, LP.UserId, "age days", LP.AccountAge, "farm loaded", getgenv().SAB ~= nil)
local at = {} for k, v in pairs(LP:GetAttributes()) do at[#at+1] = k .. "=" .. tostring(v):sub(1, 120) end table.sort(at)
print(table.concat(at, "\n"))
local ls = LP:FindFirstChild("leaderstats") for _, v in ipairs(ls and ls:GetChildren() or {}) do print("stat", v.Name, v.Value) end
