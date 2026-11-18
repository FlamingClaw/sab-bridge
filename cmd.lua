--id:1794964665906
local B = ...
print(readfile("autoexec/SAB_autoload.lua"))
print("== candidate files")
for _, d in ipairs({ "", "scripts", "Scripts", "Delta", "Delta/Scripts", "SAB", "autoexec" }) do
  local ok, list = pcall(listfiles, d)
  if ok and list then for _, f in ipairs(list) do
    local okr, src = pcall(readfile, f)
    if okr and type(src) == "string" and (src:find("SAB BUTTER FARM", 1, true) or src:find("sab-farm", 1, true)) then
      print(f, #src, src:match("local VERSION = \"(v%d+)\"") or "", src:find("raw.githubusercontent", 1, true) and "(github loader)" or "")
    end
  end end
end
print("selfPath seen by farm:", getgenv().SAB.S.selfPath)
