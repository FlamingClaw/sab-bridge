--id:1795170959367
local function ls(p) local ok, l = pcall(listfiles, p) return ok and l or {} end
for _, d in ipairs({ "autoexec", "autoexecute", "AutoExec", "Autoexec", "SAB" }) do
  for _, f in ipairs(ls(d)) do local ok, s = pcall(readfile, f) print(f, ok and #s or "?", ok and s:sub(1, 160):gsub("\n", " ") or "") end
end
print("SAB farm loaded:", getgenv().SAB ~= nil, "pass loaded:", getgenv().SABP ~= nil and getgenv().SABP.VERSION)
print("player", game.Players.LocalPlayer.Name)
