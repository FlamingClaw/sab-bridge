--id:1795728698205
--to:o_oFlame3
local out = {}
for _, p in ipairs({ "autoexec/SAB_autoload.lua", "autoexec" }) do
  local okf, f = pcall(isfile, p) local okd, d = pcall(isfolder, p)
  out[#out+1] = p .. " file=" .. tostring(okf and f) .. " folder=" .. tostring(okd and d)
end
local ok, l = pcall(listfiles, "autoexec")
print(B.me, table.concat(out, " | "), "| autoexec list:", ok and table.concat(l, ", ") or tostring(l), "| exec:", identifyexecutor and identifyexecutor() or "?")
