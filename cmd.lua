--id:1795642521958
--to:o_oFlame3,PINKYSAYSG
local LP = game:GetService("Players").LocalPlayer
local P = game:GetService("Players")
local t = B.me == "o_oFlame3" and P:FindFirstChild("PINKYSAYSG") or P:FindFirstChild("o_oFlame3")
-- IsFriendsWith can be cached; GetFriendStatus asks fresh
local st = "?" pcall(function() st = tostring(LP:GetFriendStatus(t)) end)
print(B.me, "->", t and t.Name, "IsFriendsWith", LP:IsFriendsWith(t.UserId), "status", st)
