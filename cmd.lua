--id:1798203906079
--to:Lightning_God121
-- live test of the derby wax block on Lightning_God121 only (in memory; same functions as the diff)
local G=getgenv() local LP=game.Players.LocalPlayer
if LP.Name~="Lightning_God121" then print("not me") return end
local RS=game:GetService("ReplicatedStorage")
local T,SAB=G.SAB_TEAM,G.SAB
if G.DEXP then G.DEXP.stop=true end
if G.DWX then G.DWX.stop=true end
local SI=require(RS.Modules.SquishyInfo)
if type(SI.squishies)=="table" then SI=SI.squishies end
local function key(n) n=tostring(n):lower():gsub("[^%w]","") return (n:gsub("butter$","")) end
local LIMITED=T.LIMITED
local BEST="frostedanimalcookie"
local function note(s) if SAB.note then pcall(SAB.note,s) end G.DWX.notes[#G.DWX.notes+1]=s end
local function myPlot() return SAB.S.plot end
local function freeStations() local b=0 for _,s in ipairs(myPlot().WaxStations:GetChildren()) do if s:GetAttribute("HasSquishy") then b=b+1 end end return math.max(0,(tonumber(LP:GetAttribute("WaxStations")) or 0)-b) end
G.DWX={stop=false,notes={},log={},t0=os.time(),pulls=T.dp.pulls}
local X=G.DWX
---------------------------------------------------------------- Derby waxes: short Legendary waxes the team can help
-- (Dec 25, measured on Lightning_God121: 8 Legendary butters bought off its pad and waxed in 72 s; each was full
-- of help (3 x 12 = 36 Derby points for the team) within 1-15 s and finished after ~4.7 min, the lever still made
-- 27 pulls a minute, not 44. A best butter gives the same 36 points and holds the station for 5 h.) A Legendary
-- finished into a full stack goes to the Inventory, the stack stays as it was (tried live). Those are sold from
-- there again, down to what the account had before (one of each at least), so the Inventory does not fill up.
--  - alts only, best-only mode, in a guild, until this Derby ends (T.DW_END), then it stops by itself;
--  - only on stations nothing else uses: at most T.DW_N at a time, 2 stations stay free for a best butter;
--  - getgenv().SAB_TEAM_DERBYWAX_RESERVE = true (needs the user's OK): T.DW_N stations are kept for them - with
--    the others all busy a best butter on the pad is rolled past instead of taking one of these.
-- Off: getgenv().SAB_TEAM_DERBYWAX = false.
T.DW_END = tonumber(G.SAB_TEAM_DERBYWAX_UNTIL) or 1798250400 -- Dec 25 20:00 Edmonton
T.DW_N = tonumber(G.SAB_TEAM_DERBYWAX_N) or 8
T.dw = { ids = {}, live = 0, placed = 0, sold = 0, fails = 0, sellAt = 0, base = nil, on = false, msg = "off" }
T.DW_KEYS = {}
for n, v in pairs(SI) do
  if type(v) == "table" and v.rarity == "Legendary" and (tonumber(v.waxDuration) or 0) >= 1200 and not LIMITED[key(n)] then T.DW_KEYS[key(n)] = n end
end
function T.derbyWaxOn()
  if G.SAB_TEAM_DERBYWAX == false or T.role ~= "alt" or not T.bestOnly or not BEST or T.dw.fails >= 3 then return false end
  local ends = math.min(T.DW_END, tonumber(T.clan.derbyEnds) or 0)
  return T.clan.inClan == true and os.time() < ends - 60
end
-- mine that are waxing now
function T.derbyWaxScan()
  local D, live = T.dw, 0
  local P = myPlot()
  local ws = P and P:FindFirstChild("WaxStations")
  for _, st in ipairs(ws and ws:GetChildren() or {}) do
    local id = st:GetAttribute("HasSquishy") and st:GetAttribute("PourId") or nil
    if id then
      if D.ids[id] == nil then
        local ph = st:FindFirstChild("SquishyPlaceHolder")
        for _, c in ipairs(ph and ph:GetChildren() or {}) do
          if T.DW_KEYS[key(c.Name)] then D.ids[id] = true D.placed = D.placed + 1 break end
        end
      end
      if D.ids[id] then live = live + 1 end
    end
  end
  D.live = live
  return live
end
-- what of a row of the Inventory is ours to sell: over what was there before the first one, never the last
function T.derbyWaxExtra(st)
  local D = T.dw
  local n = {}
  for _, e in ipairs(st.stored or {}) do
    if T.DW_KEYS[key(e.name)] and not e.unwaxed and not e.limited then
      local id = tostring(e.name) .. "|" .. tostring(e.glaze or "")
      n[id] = (n[id] or 0) + (tonumber(e.count) or 1)
    end
  end
  if not D.base then D.base = n return nil end
  for _, e in ipairs(st.stored or {}) do
    local id = tostring(e.name) .. "|" .. tostring(e.glaze or "")
    local more = (n[id] or 0) - math.max(D.base[id] or 0, 1)
    if more > 0 and not e.unwaxed and not e.favorite and (tonumber(e.favorites) or 0) <= 0 then return e, math.min(more, tonumber(e.count) or 1) end
  end
  return nil
end
function T.derbyWaxSell()
  local D = T.dw
  if D.base and (D.placed == 0 or os.clock() < D.sellAt) then return false end
  if os.time() > T.DW_END + 1800 then return false end
  D.sellAt = os.clock() + 60
  local r = RS.Remotes:FindFirstChild("EditStack")
  if not r then return false end
  local ok, v = pcall(function() return r:InvokeServer("State") end)
  local st = ok and type(v) == "table" and v.state
  if type(st) ~= "table" then return false end
  local e, n = T.derbyWaxExtra(st)
  if not e then return false end
  local ok2, res = pcall(function()
    return r:InvokeServer("SellStored", { index = e.index, name = e.name, glaze = e.glaze or "", unwaxed = false, favorite = false, amount = n })
  end)
  if ok2 and type(res) == "table" and res.ok ~= false and res.sold then
    D.sold, D.fails, D.sellAt = D.sold + (tonumber(res.sold.count) or n), 0, os.clock() + 8
  else -- (not sold three times: no more of them, or the Inventory would fill)
    D.fails = D.fails + 1
    note("TEAM DERBY: a finished " .. tostring(e.name) .. " did not sell from the Inventory (" .. tostring(type(res) == "table" and (res.text or res.reason) or res) .. ")")
  end
  return true
end
-- called at the end of altTick, after the targets are set
function T.derbyWax(C, held)
  local D = T.dw
  if not T.derbyWaxOn() then D.on, D.msg = false, "off" return false end
  if not D.base then T.derbyWaxSell() if not D.base then return false end end -- (what the Inventory holds comes first)
  local live, free = T.derbyWaxScan(), freeStations()
  local hk = held and held ~= "" and key(held) or nil
  local want = not T.campFirst and live < T.DW_N and free >= 2 and not T.askBest
  -- (one already in hand is still waxed, never sold on the way to the station)
  if hk and T.DW_KEYS[hk] then want = free > 0 end
  D.on = want
  if want then
    for k in pairs(T.DW_KEYS) do
      C.Targets[k] = true
      if type(C.WaxOk) == "table" then C.WaxOk[k] = true end
    end
  end
  if G.SAB_TEAM_DERBYWAX_RESERVE == true and hk ~= BEST and not T.askBest and free <= T.DW_N - live then
    C.Targets[BEST] = nil
    D.res = true
  else
    D.res = false
  end
  D.msg = ("%d/%d waxing, %d placed, %d sold%s"):format(live, T.DW_N, D.placed, D.sold, D.res and " | stations kept for them" or "")
  return want
end
G.SAB_TEAM_DERBYWAX_RESERVE=nil
local function inv() local ok,v=pcall(function() return RS.Remotes.EditStack:InvokeServer("State") end) local st=ok and v.state or {} local t,l,b=0,"",0 for _,e in ipairs(st.stored or {}) do t=t+(e.count or 1) if T.DW_KEYS[key(e.name)] then l=l..e.name.."/"..tostring(e.glaze).."="..e.count.." " end end for _,e in ipairs(st.entries or {}) do if e.name=="FrostedAnimalCookieButter" then b=b+1 end end return "inv "..t.." best in stack "..b.." of "..#(st.entries or {}).." | "..l end
X.inv=inv
local t0=os.clock()
-- the 8 finished ones of the first test: the counts from before it are the base
T.dw.base={["DubaiButter|"]=2,["GummyButter|"]=2,["BlossomButter|"]=3,["TanghuluButter|"]=8,["CookieButter|"]=6,["SpicyButter|"]=7,["SpicyButter|Golden"]=1,["DubaiButter|Golden"]=1,["CookieButter|Golden"]=1,["BlossomButter|Golden"]=1}
T.dw.placed=8
X.log[#X.log+1]="before "..inv()
task.spawn(function()
 local n=0
 while not X.stop and G.SAB_TEAM==T and os.time()-X.t0<1500 do
  pcall(T.derbyWax,SAB.CFG,LP:GetAttribute("SquishyEquipped"))
  n=n+1 if n%20==0 then pcall(T.derbyWaxSell) end
  if n%300==0 then X.log[#X.log+1]=(os.time()-X.t0).."s "..T.dw.msg.." free "..freeStations().." pulls "..(T.dp.pulls-X.pulls).." held "..tostring(LP:GetAttribute("SquishyEquipped")).." "..(T.campFirst and "camp" or "") end
  task.wait(0.1)
 end
 for k in pairs(T.DW_KEYS) do SAB.CFG.Targets[k]=nil end
 X.over=true
end)
local ks="" for k in pairs(T.DW_KEYS) do ks=ks..k.." " end
print(B.me,"live on",ks,X.log[1],"on",tostring(T.derbyWaxOn()),tostring(T.clan.derbyEnds),"camp",tostring(T.campFirst))
