--id:1798203434956
--to:all
local LP = game:GetService("Players").LocalPlayer
local o = {}
local g = LP.PlayerGui.MainGui:FindFirstChild("AwayButterGui")
if g then
  local w = g.Well
  o[#o + 1] = "vis " .. tostring(g.Visible) .. " body: " .. tostring(w.Body.Text):gsub("\n", " / ")
  for _, r in ipairs(w.List:GetChildren()) do
    if r:IsA("GuiObject") then local l = {} if r:IsA("TextLabel") then l[1] = r.Text end for _, d in ipairs(r:GetDescendants()) do if d:IsA("TextLabel") and d.Text ~= "" then l[#l + 1] = d.Name .. ":" .. d.Text end end o[#o + 1] = tostring(r.LayoutOrder) .. " " .. table.concat(l, " | ") end
  end
end
local e = LP.PlayerGui.MainGui:FindFirstChild("OfflineEarningsGui")
if e then local l = {} for _, d in ipairs(e:GetDescendants()) do if d:IsA("TextLabel") and d.Text ~= "" then l[#l + 1] = d.Name .. ":" .. d.Text end end o[#o + 1] = "OFFL " .. table.concat(l, " | ") end
B.post("away", table.concat(o, "\n")) print(B.me, "ok")
