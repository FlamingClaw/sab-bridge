--id:1797393020700
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP = game.Players.LocalPlayer
local a = {}
for k, v in pairs(LP:GetAttributes()) do local l = k:lower() if l:find("board") or l:find("time") or l:find("play") or l:find("hour") or l == "moneymult" then a[#a+1] = k .. "=" .. tostring(v) end end
table.sort(a)
local ls = LP:FindFirstChild("leaderstats") local st = {}
if ls then for _, v in ipairs(ls:GetChildren()) do st[#st+1] = v.Name .. "=" .. tostring(v.Value) end end
print(B.me, LP.DisplayName, "|", table.concat(a, " "), "| ls:", table.concat(st, " "))
