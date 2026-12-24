--id:1798114913073
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game:GetService("Players").LocalPlayer
local HS = game:GetService("HttpService")
local d = S.PX.data()
print(B.me, os.date("%H:%M:%S"), "cur", S.TM.current(d), "build", S.FU.buildMsg, "socWax", LP:GetAttribute("PetSocialWax"), "roll", LP:GetAttribute("PetRollSpeed"), "inc", LP:GetAttribute("IncomePerSecond"))
local nl, nn = 0, 0
for _, p in ipairs(d.pets) do if p.locked then nl = nl + 1 end if p.nickname or p.named then nn = nn + 1 end
  if (p.variant or "") ~= "Huge" then print("small", HS:JSONEncode(p)) end end
print("locked", nl, "named", nn, "n", #d.pets, "max", d.maxOwned)
local aw = LP:GetAttribute("AwaySummary") print("AWAY", type(aw) == "string" and aw:sub(1, 500) or "nil", "offEarn", LP:GetAttribute("OfflineEarnings"))
if T.role == "main" then
  print("ECON", T.econ and os.time() - (T.econ.t or 0), "reserved", T.econ and T.econ.reserved, "exoRoom", T.econ and T.econ.exoRoom)
  for who, l in pairs(T.econ and T.econ.sell or {}) do print("sell", who, #l) end
  for id, who in pairs(T.econ and T.econ.useful or {}) do print("useful", id, who) end
  for who, l in pairs(T.econ and T.econ.move or {}) do print("move", who, #l) end
  print("sold", T.sold.n, "purge", T.purge.n, "sellOn", T.sellOn, "petmsg", T.pet.msg)
  local inv = T.inventory(d) for _, n in ipairs({"Unicorn", "Parrot"}) do local e = inv[n] print(n, "all", e.all[""], e.all.Big, e.all.Huge, "spare", #e.spare[""], #e.spare.Big, #e.spare.Huge) end
  for _, l in ipairs(T.log) do if l:find("PET") or l:find("TRADE") or l:find("FUSE") or l:lower():find("err") then print("LOG", l:sub(1, 200)) end end
end
print("CFGPets") local o = {} for n, w in pairs(S.CFG.Pets) do local f = {} for k, v in pairs(w) do f[#f+1] = k .. "=" .. tostring(v) end o[#o+1] = n .. "{" .. table.concat(f, ",") .. "}" end print(table.concat(o, " "))
