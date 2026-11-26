--id:1795713382508
--to:FlamedYou2
local LP = game:GetService("Players").LocalPlayer
local CH = LP.PlayerScripts:FindFirstChild("ClanHandler", true)
local n = 0
for _, s in ipairs(CH:GetChildren()) do
  if s:IsA("ModuleScript") and ({Data=1,Tasks=1,Shop=1,Bank=1,Goal=1,Calls=1,Prompts=1,Best=1,HallPage=1,Cards=1,ThisWeek=1,QuickCall=1,HelpBackNotice=1})[s.Name] then
    local ok, c = pcall(decompile, s)
    if ok and c then n = n + 1 B.post("m_" .. s.Name, tostring(c)) end
  end
end
local kids = {} for _, s in ipairs(CH:GetChildren()) do kids[#kids+1] = s.Name end
print("children:", table.concat(kids, ","), "posted", n)
