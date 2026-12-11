--id:1796952986740
--to:Trashgame6o9o
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local T = getgenv().SAB_TEAM
local ev = RS:FindFirstChild("TradeEvent", true)
local got = {}
local c = ev and ev.OnClientEvent:Connect(function(a1, a2, a3) got[#got+1] = tostring(a1) .. ":" .. tostring(a2):sub(1, 30) .. ":" .. tostring(a3):sub(1, 40) end)
local a = {} for k, v in pairs(LP:GetAttributes()) do if k:lower():find("trade") then a[#a+1] = k .. "=" .. tostring(v) end end
local ok, body = pcall(readfile, "SAB/team/trade_" .. LP.Name .. ".txt")
task.wait(55)
if c then c:Disconnect() end
local ok2, body2 = pcall(readfile, "SAB/team/trade_" .. LP.Name .. ".txt")
print(B.me, "ev", tostring(ev and ev:GetFullName()), "events:", table.concat(got, " | "), "| attrs", table.concat(a, ","), "| order before:", tostring(body):gsub("\n", " "):sub(1, 120), "| after:", tostring(body2):gsub("\n", " "):sub(1, 120), "| alive", tostring(T.alive), "conns", #T.conns, "| now", os.time())
