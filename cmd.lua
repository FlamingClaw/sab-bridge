--id:1795073575496
local B = ...
local ok, U = pcall(require, game.ReplicatedStorage.Modules.UpdateLog)
print(ok and B.ser(U, 4):sub(1, 4000))
local ok2, T = pcall(require, game.ReplicatedStorage.Modules.ThanksgivingConfig)
print(ok2 and B.ser(T, 2):sub(1, 1500))
