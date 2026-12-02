--id:1796239244833
--to:o_oFlame3
local out = {}
local T = getgenv().SAB_TEAM
local ok, fs = pcall(listfiles, "SAB/team")
for _, f in ipairs(ok and fs or {}) do
  local name = tostring(f):match("([^/\\]+)%.txt$")
  if name and not name:find("^trade_") and not name:find("^given_") and name ~= "owed" and not name:find("^shop_") then
    local b = readfile(f)
    local s = {}
    for k, v in b:gmatch("(%w+)=([^\n]*)") do s[k] = v end
    out[#out + 1] = ("%s t-%ds fill=%s/%s free=%s/%s hold=%s rank=%s open=%s ready=%s seated=%s mode=%s"):format(name, os.time() - (tonumber(s.t) or 0), tostring(s.fill), tostring(s.fcap), tostring(s.free), tostring(s.stations), tostring(s.holding), tostring(s.rank), tostring(s.open), tostring(s.ready), tostring(s.seated), tostring(s.mode))
  end
end
table.sort(out)
local L = T and T.log or {}
local tail = {}
for i = math.max(1, #L - 8), #L do tail[#tail + 1] = tostring(L[i]) end
print(table.concat(out, "\n") .. "\n-- main log:\n" .. table.concat(tail, "\n"))
