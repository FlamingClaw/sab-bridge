--id:1795402295562
local SAB = getgenv().SAB
local pen = game:GetService("ReplicatedStorage").PetMeadowSpawns
print("Wishes", pen:GetAttribute("Wishes"))
print("WishStacks", pen:GetAttribute("WishStacks"))
local I = SAB.PX.info()
local w = SAB.PX.wishes()
local pick
for _, n in ipairs({ "Eagle", "Goldfish", "Snail", "Elephant", "Triceratops", "Parrot", "Unicorn", "Capybara", "StarWhale" }) do if w[n] then pick = n break end end
print("pick", pick, "price next", pick and I.wishPrice(pick, 2), "cash", SAB.PX.money())
if pick then
    local r = SAB.PX.call("wish", pick)
    print("wish again ->", game:GetService("HttpService"):JSONEncode(r or {}))
    task.wait(1)
    print("WishStacks after", pen:GetAttribute("WishStacks"))
    print("Wishes after", pen:GetAttribute("Wishes"))
end
