--id:1795647971354
--to:all
pcall(makefolder, "SAB") pcall(makefolder, "SAB/team")
writefile("SAB/team/" .. B.me .. ".txt", "hello from " .. B.me .. " " .. os.time())
task.wait(4)
local seen = {}
local ok, fs = pcall(listfiles, "SAB/team")
for _, f in ipairs(ok and fs or {}) do seen[#seen+1] = tostring(f):match("([^/\\]+)$") end
table.sort(seen)
print(B.me, "sees:", table.concat(seen, ", "))
