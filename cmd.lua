--id:1795959905409
--to:all
local SAB = getgenv().SAB
local PF = SAB.PF
local polls, res = {}, {}
for _, f in ipairs(getgc(false)) do
  if type(f) == "function" and (type(islclosure) ~= "function" or islclosure(f)) then
    local ok, src, nm = pcall(debug.info, f, "sn")
    if ok and type(src) == "string" and src:find("ToppingCullHandler", 1, true) then
      if nm == "poll" then polls[#polls + 1] = f elseif nm == "retarget" then res[#res + 1] = f end
    end
  end
end
local fl = {}
for _, r in ipairs(res) do local ok, ups = pcall(debug.getupvalues, r) fl[#fl + 1] = ok and tostring(ups[1]) or "?" end
print(B.me, "polls", #polls, "retargets", #res, "| floors", table.concat(fl, ","), "| cached tc", tostring(PF.tc ~= nil), "same as first", tostring(PF.tc and PF.tc.re == res[1]))
