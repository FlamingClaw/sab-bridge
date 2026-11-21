--id:1795292659240
local PI=require(game.ReplicatedStorage.Modules.PetInfo) for _,n in ipairs({"Eagle","Kitsune","Goldfish","Pony","Owl","Ostrich"}) do local p=PI.Pets[n] print(n, p.boost.kind, p.boost.value, "|", p.description) end
