--id:1796952671840
--to:o_oFlame3
local SAB = getgenv().SAB
local P = game.Players
local OURS = {}
for _, n in ipairs({"o_oFlame3","FlamedYou2","Lightning_God121","PINKYSAYSG","Trashgame6o9o","trashgame6o9","GrayHairedFairy","SeatOnMyPickle","YourSeniorPapi","autofarmcash0"}) do
  OURS[n] = n local p = P:FindFirstChild(n) if p then OURS[p.DisplayName] = n end
end
for f in pairs(SAB.PF.boardsOff or {}) do
  for _, b in ipairs(f:GetChildren()) do
    local t = {}
    for _, d in ipairs(b:GetDescendants()) do if d:IsA("TextLabel") and d.Text ~= "" then t[#t+1] = d.Text end end
    local hits, row = {}, {}
    for i = 1, #t - 2 do
      if t[i]:match("^#%d+$") and t[i+1] ~= "Player" then
        local n = t[i+1]
        if OURS[n] or n:find("DEE") or n:find("Dawg") then hits[#hits+1] = t[i] .. " " .. n .. " " .. t[i+2] end
        if t[i] == "#1" or t[i] == "#10" or t[i] == "#50" or t[i] == "#100" then row[#row+1] = t[i] .. " " .. t[i+2] end
      end
    end
    print("BOARD", b.Name, table.concat(row, ", "), "| ours:", table.concat(hits, ", "))
  end
end
local dn = {} for n, u in pairs(OURS) do if n ~= u then dn[#dn+1] = u .. "=" .. n end end
print("display", table.concat(dn, ","))
