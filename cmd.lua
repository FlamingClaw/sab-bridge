--id:1795690657317
--to:all
local G = getgenv(); local SAB = G.SAB; local T = G.SAB_TEAM
local LP = game:GetService("Players").LocalPlayer
local d = SAB.PX.data() or {}
local st = select(2, pcall(function() return game:GetService("ReplicatedStorage").Remotes.ThanksgivingAction:InvokeServer("state") end))
local open = 0 for _, q in ipairs(type(st)=="table" and st.quests or {}) do if not q.done then open = open + 1 end end
local errs = {} for _, l in ipairs(T.log) do if l:find("error") or l:find("ERR") then errs[#errs+1] = l end end
print(("%s | CHURN %s %s | %s"):format(B.me, tostring(SAB.S.running), SAB.S.reason, tostring(T.mode)))
print(("   pass r%s %s pts (%d open) | cash %.3g | stations %s | up %d '%s' | gifts %d/%d | pets %d (%s) | trades sent %d got %d | robux blocked %d | mem %d fps %d"):format(
  tostring(st.rank), tostring(st.points), open, T.money(), tostring(LP:GetAttribute("WaxStations")), T.up.bought, T.up.msg, T.gifts, T.cas and T.cas.gifts or 0,
  #(d.pets or {}), tostring(SAB.TM.current()), T.pet.sent, T.pet.got, G.SAB_NOROBUX and G.SAB_NOROBUX.n or -1, math.floor(SAB.PF.mem or 0), math.floor(SAB.PF.fps or 0)))
for i = math.max(1, #errs - 2), #errs do print("   ERR", errs[i]) end
