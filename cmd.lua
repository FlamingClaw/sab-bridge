--id:1794960367303
local B = ...
local root = game.Players.LocalPlayer.PlayerScripts.LocalScript
local skip = {TopbarIcon=1, AdminShowHandler=1, GlobalVoteHandler=1, IntroCutsceneHandler=1, BaseSkinHandler=1, MusicHandler=1, CmdrHandler=1, UpdateLogHandler=1, TutorialHandler=1, PumpkinNightHandler=1, HalloweenHandler=1}
local n, fails = 0, {}
local function dec(s, label)
  local ok, src = pcall(decompile, s)
  if ok and type(src) == "string" then
    B.post("src_" .. label, src); n = n + 1
  else fails[#fails+1] = label .. ": " .. tostring(src) end
end
dec(root, "LocalScript")
for _, top in ipairs(root:GetChildren()) do
  if top:IsA("ModuleScript") and not skip[top.Name] then
    dec(top, top.Name)
    for _, d in ipairs(top:GetDescendants()) do
      if d:IsA("ModuleScript") then
        local rel = d:GetFullName():sub(#root:GetFullName() + 2):gsub("%.", "_")
        dec(d, rel)
      end
    end
  end
  if n % 10 == 0 then task.wait() end
end
print("decompiled", n, "failed", #fails)
print(table.concat(fails, "\n"))
