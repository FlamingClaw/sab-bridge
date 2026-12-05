--id:1796491023755
--to:o_oFlame3
local LS = game:GetService("LogService")
local h = LS:GetLogHistory()
local errs, cnt = {}, {}
for _, e in ipairs(h) do
  if e.messageType == Enum.MessageType.MessageError or e.messageType == Enum.MessageType.MessageWarning then
    local m = tostring(e.message):gsub("%d+", "#"):sub(1, 150)
    if not cnt[m] then cnt[m] = 0 errs[#errs + 1] = m end
    cnt[m] = cnt[m] + 1
  end
end
local o = {} for _, m in ipairs(errs) do o[#o + 1] = cnt[m] .. "x " .. m end
local plots = {}
for _, p in ipairs(workspace:FindFirstChild("Plots") and workspace.Plots:GetChildren() or {}) do
  local a = {} for k, v in pairs(p:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end
  plots[#plots + 1] = p.Name .. "{" .. table.concat(a, ","):sub(1, 80) .. "}"
end
print(B.me, "log", #h, "| PlotNumber", tostring(game.Players.LocalPlayer:GetAttribute("PlotNumber")), "| plots:", table.concat(plots, " "), "\n" .. table.concat(o, "\n"):sub(1, 3500))
