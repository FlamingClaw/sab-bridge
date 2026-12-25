--id:1798205058920
--to:PINKYSAYSG
local G=getgenv() if B.me~="PINKYSAYSG" then return end
if G.MEMPRUNE then G.MEMPRUNE.on=false end if G.MEMSHOWC then G.MEMSHOWC:Disconnect() end
if G.MEMT2 then G.MEMT2.stop=true end
local RS=game:GetService("ReplicatedStorage") local notes={} local function note(x) notes[#notes+1]=x end
local T={role="alt",strip={freed=0}} G.MEMT2=T T.notes=notes
T.pf = { at = 0, scopes = 0, troves = 0, ms = 0, off = false }
local function isTrove(o) return type(o) == "table" and rawget(o, "_cleaning") ~= nil and type(rawget(o, "_objects")) == "table" end
function T.pfDeadScope(o) return type(o) == "table" and rawget(o, "InnerScope") ~= nil and rawget(o, "Trove") == nil end
function T.pfDeadTrove(o) return isTrove(o) and rawget(o, "_cleaning") == false and next(rawget(o, "_objects")) == nil end
function T.pfSweep(trove, dead) -- takes the dead entries out of one Trove's list, in place; returns how many
  if not isTrove(trove) or rawget(trove, "_cleaning") then return 0 end
  local objs = rawget(trove, "_objects")
  local n, w = #objs, 0
  for i = 1, n do
    local e = objs[i]
    if not (type(e) == "table" and dead(e[1])) then
      w = w + 1
      if w ~= i then objs[w] = e end
    end
  end
  for i = n, w + 1, -1 do objs[i] = nil end
  return n - w
end
function T.pfFind() -- the root scope's list and the Config values' lists
  if T.pf.root then return true end
  if T.pf.tries and T.pf.tries >= 5 then return false end
  T.pf.tries = (T.pf.tries or 0) + 1
  local getups = debug and (debug.getupvalues or getupvalues)
  if type(getups) ~= "function" then return false end
  local ok, EP = pcall(function() return require(RS.Packages.ExpressivePrompts) end)
  if not (ok and type(EP) == "table" and type(EP.Init) == "function" and type(EP.Config) == "table") then return false end
  local okU, ups = pcall(getups, EP.Init)
  local root
  for _, u in pairs(okU and ups or {}) do
    if type(u) == "table" and rawget(u, "InnerScope") ~= nil and isTrove(rawget(u, "Trove")) then root = rawget(u, "Trove") end
  end
  if not root then return false end
  local vals = {}
  for _, v in pairs(EP.Config) do
    local f = type(v) == "table" and rawget(v, "Destroy")
    if type(f) == "function" then
      local okV, uv = pcall(getups, f)
      for _, u in pairs(okV and uv or {}) do if isTrove(u) then vals[#vals + 1] = u end end
    end
  end
  T.pf.root, T.pf.vals = root, vals
  return true
end
function T.pfListener(off) -- the pop-up's own PromptShown listener, paused or running
  if type(getconnections) ~= "function" then return 0 end
  local n = 0
  local ok, cs = pcall(function() return getconnections(game:GetService("ProximityPromptService").PromptShown) end)
  for _, c in ipairs(ok and cs or {}) do
    local okS, src = pcall(function() return debug.info(c.Function, "s") end)
    if okS and type(src) == "string" and src:find("ExpressivePrompts", 1, true) and (c.Enabled == false) ~= off then
      if pcall(function() if off then c:Disable() else c:Enable() end end) then n = n + 1 end
    end
  end
  return n
end
function T.promptTick()
  if os.clock() < T.pf.at then return false end
  T.pf.at = os.clock() + 60
  local SAB = G.SAB
  local on = G.SAB_TEAM_PROMPTFIX ~= false
  local hide = on and T.role == "alt" and G.SAB_TEAM_PROMPTUI ~= true and SAB and SAB.CFG and SAB.CFG.NoRender == true or false
  if T.pfListener(hide) > 0 then note(hide and "TEAM: prompt pop-ups off on this alt (3D is off)" or "TEAM: prompt pop-ups back on") end
  T.pf.off = hide
  if not on or not T.pfFind() then return false end
  local t0 = os.clock()
  local a, b = T.pfSweep(T.pf.root, T.pfDeadScope), 0
  for _, tr in ipairs(T.pf.vals) do b = b + T.pfSweep(tr, T.pfDeadTrove) end
  T.pf.scopes, T.pf.troves, T.pf.ms = T.pf.scopes + a, T.pf.troves + b, (os.clock() - t0) * 1000
  return true
end
function T.sndFree(d)
  pcall(function()
    if d.SoundId ~= "" and d:GetAttribute("LazySoundId") == nil and not d:FindFirstAncestor("AdminShow") then d.SoundId = "" T.strip.freed = (T.strip.freed or 0) + 1 end
  end)
end

-- start from the pop-up running, let the new code pause it
T.pfListener(false) local r=T.promptTick()
print("tick",r,"root",T.pf.root and #T.pf.root._objects,"vals",T.pf.vals and #T.pf.vals,"off",T.pf.off,table.concat(notes,";"))
for _,c in ipairs(getconnections(game:GetService("ProximityPromptService").PromptShown)) do local ok,s=pcall(debug.info,c.Function,"s") if ok and tostring(s):find("Expressive",1,true) then print("listener enabled",c.Enabled) end end
local lazy,plain=0,0 for _,d in ipairs(RS.SFX:GetDescendants()) do if d:IsA("Sound") then if d:GetAttribute("LazySoundId") then lazy=lazy+1 else plain=plain+1 end end end print("SFX lazy",lazy,"plain",plain)
task.spawn(function() while not T.stop do task.wait(5) local ok,e=pcall(T.promptTick) if not ok then T.err=e end end end)
