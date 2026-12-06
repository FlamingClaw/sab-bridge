--id:1796526801701
--to:o_oFlame3
local function walk(dir, out, depth)
  local ok, fs = pcall(listfiles, dir)
  for _, f in ipairs(ok and fs or {}) do
    local isF = pcall(isfolder, f) and isfolder(f)
    if isF then if depth < 2 then walk(f, out, depth + 1) else out[#out + 1] = f .. "/ (folder)" end
    else local okR, t = pcall(readfile, f) out[#out + 1] = f:gsub("\\", "/") .. " " .. (okR and #t or "?") end
  end
end
local out = {}
walk("SAB", out, 0)
table.sort(out)
print(B.me, #out, "\n" .. table.concat(out, "\n"))
