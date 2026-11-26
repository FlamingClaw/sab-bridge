--id:1795712740072
--to:FlamedYou2
local LP = game:GetService("Players").LocalPlayer
local pg = LP.PlayerGui
for _, g in ipairs(pg:GetChildren()) do
  if g:IsA("ScreenGui") and g.Enabled then
    for _, d in ipairs(g:GetDescendants()) do
      if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible then
        local t = d.Text:lower()
        if t:find("gave") or t:find("gift") or t:find("thank") or t:find("dee") then
          local vis, p = true, d
          while p and p ~= g do if p:IsA("GuiObject") and not p.Visible then vis = false break end p = p.Parent end
          print(g.Name, "|", d:GetFullName():gsub("^.-PlayerGui%.", ""), "|", d.ClassName, "|", d.Text:sub(1, 60), "| shown", vis)
        end
      end
    end
  end
end
for _, r in ipairs(game:GetService("ReplicatedStorage").Remotes:GetChildren()) do local n = r.Name:lower() if n:find("gift") or n:find("thank") then print("remote", r.ClassName, r.Name) end end
