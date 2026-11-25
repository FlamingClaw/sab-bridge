--id:1795640356355
local B = ...
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local SI = require(RS.Modules.SquishyInfo)
local out = {}
local function p(s) out[#out+1] = tostring(s) end
for _, n in ipairs({ "PecanPieButter", "TurkeyButter", "SushiButter", "RamenButter" }) do p(n .. " = " .. B.ser(SI[n], 3)) end
-- any function/field in SquishyInfo mentioning relative-to-best income
local okd, src = pcall(decompile, RS.Modules.SquishyInfo)
if okd then
  for line in tostring(src):gmatch("[^\n]+") do
    local l = line:lower()
    if l:find("pecan") or l:find("turkey") or l:find("0%.95") or l:find("best") or l:find("relative") then p("SRC: " .. line) end
  end
end
-- thanksgiving progress on this player (attributes + any data folder)
local a = LP:GetAttributes()
for k, v in pairs(a) do local kl = k:lower() if kl:find("thanks") or kl:find("acorn") or kl:find("harvest") then p("attr " .. k .. "=" .. tostring(v)) end end
for _, d in ipairs(LP:GetDescendants()) do local n = d.Name:lower() if n:find("thanks") or n:find("acorn") then p("inst " .. d:GetFullName() .. " " .. d.ClassName) end end
-- who uses GiveSquishy / TradeRequest in client code
local hits = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, c = pcall(decompile, s)
    if ok and c then
      c = tostring(c)
      if c:find("GiveSquishy") or c:find("ThanksgivingAction") or c:find("TradeRequest") then hits[#hits+1] = s:GetFullName() B.post("src_" .. s.Name, c) end
    end
  end
end
p("scripts using give/trade/thanksgiving remotes: " .. table.concat(hits, ", "))
B.post("scan3", table.concat(out, "\n"))
print("ok", #hits)
