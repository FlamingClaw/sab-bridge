--id:1796488945136
--to:PINKYSAYSG
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local T = getgenv().SAB_TEAM
local cfg = {} pcall(function() cfg = require(RS.Modules.ThanksgivingConfig) end)
local r = RS.Remotes:FindFirstChild("ThanksgivingAction")
local ok, st = pcall(function() return r:InvokeServer("state") end)
local c20 = "?"
local ks = {}
if ok and type(st) == "table" then
  local cl = st.claimed and st.claimed.free or {}
  c20 = tostring(cl[20] or cl["20"] or false)
  for k, v in pairs(st) do if type(v) ~= "table" then ks[#ks + 1] = k .. "=" .. tostring(v) end end
end
local cks = {} for k, v in pairs(cfg) do if type(v) ~= "table" and type(v) ~= "function" then cks[#cks + 1] = k .. "=" .. tostring(v) end end
table.sort(ks) table.sort(cks)
print(B.me, "| now", os.time(), "srv", math.floor(workspace:GetServerTimeNow()), "| rank", tostring(ok and st.rank), "claimed20", c20, "| ready", tostring(LP:GetAttribute("ThanksgivingReady")),
  "| held", tostring(LP:GetAttribute("SquishyEquipped")), "| lim", tostring(T and T.lim and T.lim.msg), "| team v", tostring(T and T.version),
  "| st:", table.concat(ks, " "), "| cfg:", table.concat(cks, " "))
