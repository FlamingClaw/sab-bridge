--id:1798203320850
--to:FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local LP=game.Players.LocalPlayer local RS=game:GetService("ReplicatedStorage") local R=RS.Remotes local HS=game:GetService("HttpService")
if G.PRO and #G.PRO>0 then print(B.me,"already ran") return end G.PRO={}
local function snap() local v=R.EditStack:InvokeServer("State",nil) local st=v and v.state or {} local s,t={},{} for _,e in ipairs(st.entries or {}) do local k=e.name..":"..tostring(e.glaze or "") s[k]=(s[k] or 0)+1 end for _,e in ipairs(st.stored or {}) do local k=tostring(e.name)..":"..tostring(e.glaze or "") t[k]=(t[k] or 0)+(tonumber(e.count) or 1) end return s,t end
local function diff(a,b) local o={} for k,n in pairs(b) do if n~=(a[k] or 0) then o[#o+1]=k..("%+d"):format(n-(a[k] or 0)) end end for k,n in pairs(a) do if not b[k] then o[#o+1]=k..("%+d"):format(-n) end end return table.concat(o,",") end
local n=0
while n<(MAXN or 18) do
  local s0,t0=snap() local h0=LP:GetAttribute("SquishyEquipped")
  local ok,v=pcall(function() return R.PresentAction:InvokeServer("open","free",1) end)
  if not ok or type(v)~="table" or not v.ok then print("  stop",ok and HS:JSONEncode(v) or tostring(v)) break end
  n=n+1 local r=v.result and v.result.rewards and v.result.rewards[1] or {}
  local line=(r.kind and HS:JSONEncode(r) or ("RAW "..HS:JSONEncode(v))):sub(1,330)
  if r.kind=="butter" then task.wait(1) local s1,t1=snap() line=line.." | hand "..tostring(h0).."->"..tostring(LP:GetAttribute("SquishyEquipped")).." | stack "..diff(s0,s1).." | stored "..diff(t0,t1) end
  G.PRO[#G.PRO+1]=line print("  ",n,line)
  if v.result and (v.result.left or 0)<=0 then break end
  task.wait(0.6)
end
print(B.me,"opened",n,"left",LP:GetAttribute("PresentsFree"),"saved",LP:GetAttribute("SavedBoosts"),"gold",LP:GetAttribute("GoldenPulls"))
