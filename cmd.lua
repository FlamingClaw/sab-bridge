--id:1795365277539
local B = ...
local out, n = {}, 0
local old
old = hookmetamethod(game, "__newindex", function(self, k, v)
    if k == "Name" and v == "FireworkEffect" and n < 2 and not checkcaller() then
        n = n + 1
        out[#out + 1] = debug.traceback("firework", 2)
    end
    return old(self, k, v)
end)
local t0 = os.clock()
repeat task.wait(0.2) until n >= 2 or os.clock() - t0 > 30
hookmetamethod(game, "__newindex", old)
-- the topping culler's functions, found by name
local found = {}
for _, f in ipairs(getgc(false)) do
    if type(f) == "function" and islclosure(f) then
        local ok, s, nm = pcall(debug.info, f, "sn")
        if ok and type(s) == "string" and s:find("ToppingCullHandler", 1, true) and (nm == "poll" or nm == "retarget" or nm == "targetFor") then
            found[#found + 1] = nm .. " ups=" .. #debug.getupvalues(f)
        end
    end
end
out[#out + 1] = "culler fns: " .. table.concat(found, ", ")
B.post("fw2", table.concat(out, "\n"))
print("ok", n)
