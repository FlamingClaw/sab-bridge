--id:1795996128654
--to:all
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local T = getgenv().SAB_TEAM
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and type(v) == "table" and v.state or nil
if type(st) ~= "table" or type(st.entries) ~= "table" then print(B.me, "no stack state", tostring(v)) return end
local by, keys = {}, {}
for _, e in ipairs(st.entries) do
  local nm = tostring(e.name)
  local tag = nm
  for k, x in pairs(e) do if k ~= "name" and not keys[k] then keys[k] = tostring(x) end end
  if e.glazed or e.glaze or e.Glazed then tag = tag .. "(g:" .. tostring(e.glazed or e.glaze or e.Glazed) .. ")" end
  by[tag] = (by[tag] or 0) + 1
end
local L = {} for k, n in pairs(by) do L[#L + 1] = n .. "x " .. k end table.sort(L, function(a, b) return tonumber(a:match("^%d+")) > tonumber(b:match("^%d+")) end)
local K = {} for k, x in pairs(keys) do K[#K + 1] = k .. "=" .. x:sub(1, 20) end table.sort(K)
local wax, wb = 0, 0
local p = workspace:FindFirstChild("Plots")
local plot
for _, c in ipairs(p and p:GetChildren() or {}) do if c:GetAttribute("Owner") == LP.Name or c:GetAttribute("OwnerUserId") == LP.UserId then plot = c end end
local ws = plot and plot:FindFirstChild("WaxStations")
for _, w in ipairs(ws and ws:GetChildren() or {}) do
  if w:GetAttribute("HasSquishy") then
    wax = wax + 1
    for _, d in ipairs(w:GetDescendants()) do if d:IsA("Model") and d.Name:find("BlueberryPie") then wb = wb + 1 break end end
  end
end
print(B.me, "| stack", #st.entries .. "/" .. tostring(st.capacity), "|", table.concat(L, ", "), "| waxing", wax, "(BP " .. wb .. ")", "| income", tostring(st.income or st.totalIncome or LP:GetAttribute("Income")), "| fields:", table.concat(K, " "))
