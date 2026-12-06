--id:1796526819894
--to:o_oFlame3
local out, bridgeDirs, bridgeFiles = {}, 0, 0
local function walk(dir, depth)
  local ok, fs = pcall(listfiles, dir)
  for _, f in ipairs(ok and fs or {}) do
    f = f:gsub("\\", "/")
    local isF = isfolder(f)
    if f:find("^SAB/bridge/") then
      if isF then bridgeDirs = bridgeDirs + 1 walk(f, depth + 1) else bridgeFiles = bridgeFiles + 1 end
    elseif isF then out[#out + 1] = f .. "/" if depth < 3 then walk(f, depth + 1) end
    else local okR, t = pcall(readfile, f) out[#out + 1] = f .. " " .. (okR and #t or "?") end
  end
end
walk("SAB", 0)
table.sort(out)
local okR, root = pcall(listfiles, "")
local r = {} for _, f in ipairs(okR and root or {}) do f = f:gsub("\\", "/") if f:lower():find("sab") or f:lower():find("churn") then r[#r + 1] = f end end
print(B.me, "bridge result folders", bridgeDirs, "files", bridgeFiles, "| workspace root:", table.concat(r, ", "), "\n" .. table.concat(out, "\n"))
