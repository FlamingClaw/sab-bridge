--id:1795290662510
local CI=require(game.ReplicatedStorage.Modules.CrateInfo) local B=... for k,v in pairs(CI) do if type(v)=="table" and k~="crates" then print(k, B.ser(v,3,40)) elseif type(v)~="table" then print(k,v) end end
