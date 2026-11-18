--id:1794961753614
local B = ...
local SAB = getgenv().SAB
print("loaded:", SAB ~= nil, SAB and SAB.U and SAB.U.reason.Text)
print("running:", SAB.S.running, "config:", SAB.S.config)
local PX, TM = SAB.PX, SAB.TM
local I = PX.info()
print("PetInfo:", I ~= nil, "pets:", #PX.order())
local w = PX.wishes() local t = {} for k, v in pairs(w) do t[#t+1] = k .. " " .. math.floor(v) .. "s" end
print("wishes now:", table.concat(t, ", "))
local d = PX.data()
print("owned:", #d.pets, "/", d.maxOwned, "team on:", TM.current())
local ws = TM.waxes()
for _, x in ipairs(ws) do print(" wax st", x.st.Name, x.name, TM.clock(x.ends - PX.srv()), "helps", x.helps) end
print("log:\n" .. SAB.U.log.Text)
