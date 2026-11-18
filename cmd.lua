--id:1794960271153
local B = ...
print("executor fns:", type(getgc), type(getconnections), type(hookmetamethod), type(decompile), type(getscriptbytecode), type(require), type(getsenv), type(getloadedmodules), type(getnilinstances), type(saveinstance), type(fireproximityprompt))
local RS = game:GetService("ReplicatedStorage")
print("== ReplicatedStorage tree (depth 2)")
print(B.tree(RS, 2))
local mods = {}
for _, d in ipairs(game:GetDescendants()) do
  if d:IsA("ModuleScript") then mods[#mods+1] = d:GetFullName() end
end
table.sort(mods)
print("== ModuleScripts (" .. #mods .. ")")
print(table.concat(mods, "\n"))
