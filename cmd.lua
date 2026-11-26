--id:1795724094089
--to:FlamedYou2
local H = game:GetService("HttpService")
local c = require(game:GetService("ReplicatedStorage").Modules.RollConfirmConfig)
local o, j = pcall(H.JSONEncode, H, c) print((o and j or tostring(c)):sub(1, 1500))
local ss = game.Players.LocalPlayer:GetAttribute("SavedSettings") print("saved", ss)
