--id:1796953612215
--to:PINKYSAYSG,FlamedYou2
local LP = game.Players.LocalPlayer local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
local dp = {} for k, v in pairs(T.dp or {}) do if type(v) ~= "table" and type(v) ~= "function" then dp[#dp+1] = k .. "=" .. (type(v) == "number" and math.floor(v - (k:find("At") and os.clock() or 0)) or tostring(v)) end end
local ok, due = pcall(T.derbyDue)
print(B.me, "pullOn", tostring(T.derbyPullOn()), "due", tostring(ok), tostring(due), "dp", table.concat(dp, ","), "running", tostring(SAB.S.running), "alive", tostring(SAB.S.alive), "seated", tostring(LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") and LP.Character:FindFirstChildOfClass("Humanoid").Sit), "camp", tostring(T.campFirst), "CF", tostring(SAB.CFG.Campfire), "| mode", tostring(T.mode):sub(1, 200), "| status", tostring(SAB.S.status), tostring(SAB.S.reason), "pad", tostring(T.padName()))
local n = #T.log local L = {} for i = math.max(1, n - 5), n do L[#L+1] = tostring(T.log[i]):sub(1, 140) end print(table.concat(L, "\n"))
