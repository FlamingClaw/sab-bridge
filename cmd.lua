--id:1796952627226
--to:all
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local OURS = {o_oFlame3=1,FlamedYou2=1,Lightning_God121=1,PINKYSAYSG=1,Trashgame6o9o=1,trashgame6o9=1,GrayHairedFairy=1,SeatOnMyPickle=1,YourSeniorPapi=1,autofarmcash0=1}
local roots = {}
for f in pairs(SAB.PF.boardsOff or {}) do roots[#roots+1] = f end
for _, r in ipairs(roots) do
  for _, b in ipairs(r:GetChildren()) do
    local t = {}
    for _, d in ipairs(b:GetDescendants()) do if d:IsA("TextLabel") and d.Text ~= "" then t[#t+1] = d.Text end end
    local rows, last, hits = 0, "", {}
    for i = 1, #t - 2 do
      if t[i]:match("^#%d+$") and t[i+1] ~= "Player" then
        rows = rows + 1 last = t[i] .. " " .. t[i+2]
        if OURS[t[i+1]] or t[i+1]:find("Dawg") or t[i+1]:find("DEE") then hits[#hits+1] = t[i] .. " " .. t[i+1] .. " " .. t[i+2] end
      end
    end
    print("BOARD", b.Name, "rows", rows, "last", last, "| ours:", table.concat(hits, ", "))
  end
end
local ls = LP:FindFirstChild("leaderstats")
local s = {} if ls then for _, v in ipairs(ls:GetChildren()) do s[#s+1] = v.Name .. "=" .. tostring(v.Value) end end
print("me", table.concat(s, ","), "money", tostring(LP:GetAttribute("Money")), "inc", tostring(LP:GetAttribute("IncomePerSecond")))
local a = {} for k, v in pairs(LP:GetAttributes()) do local kl = k:lower() if kl:find("boost") or kl:find("mult") or kl:find("potion") or kl:find("money") or kl:find("cash") then a[#a+1] = k .. "=" .. tostring(v) end end
table.sort(a) print("attrs", table.concat(a, ","):sub(1, 1500))
