--id:1795033621559
local B = ...
local LP = game.Players.LocalPlayer
local s = workspace.Plots["1"].WaxStations["11"]
local o = s:GetAttribute("PourOwner")
local function money() local ls = LP:FindFirstChild("leaderstats") local c = ls and ls:FindFirstChildWhichIsA("NumberValue") return c and c.Value or LP:GetAttribute("Money") or LP:GetAttribute("Cash") end
local pe0, h0, m0 = s:GetAttribute("PourEnd"), s:GetAttribute("Helpers"), money()
local tl = s.SquishyPlaceHolder:FindFirstChild("TimerGui") and s.SquishyPlaceHolder.TimerGui:FindFirstChildWhichIsA("TextLabel", true)
local lab0 = tl and tl.Text
local ok, r = pcall(function() return game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("help", o, 11) end)
task.wait(1.5)
print("remote help from far away:", ok, B.ser(r, 2))
print("PourEnd moved", (s:GetAttribute("PourEnd") or 0) - (pe0 or 0), "helpers", tostring(h0), "->", tostring(s:GetAttribute("Helpers")), "label", lab0, "->", tl and tl.Text)
print("money", m0, "->", money())
local at = {} for k, v in pairs(LP:GetAttributes()) do if tostring(k):lower():find("help") or tostring(k):lower():find("clan") or tostring(k):lower():find("guild") then at[#at+1] = k .. "=" .. tostring(v) end end
print("attrs", table.concat(at, " "))
