--id:1798563328685
--to:o_oFlame3
local a=game.ReplicatedStorage:FindFirstChild("AdminAbuseClient") print("next show",a and os.date("%a %d %H:%M",a:GetAttribute("NextStartsAt") or 0)) local L={} for _,m in ipairs(game.ReplicatedStorage.Modules:GetChildren()) do L[#L+1]=m.Name end table.sort(L) print(#L,table.concat(L," "))
