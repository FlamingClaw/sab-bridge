--id:1798522436386
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local S,T=G.SAB,G.SAB_TEAM local LP=game.Players.LocalPlayer local uid=LP.UserId
if G.PETPLAN and G.PETPLAN.run and os.time()-G.PETPLAN.t0<700 then print("already running",os.time()-G.PETPLAN.t0) return end
local R={run=true,t0=os.time(),n=0,ev={},spd={},frac={},idle=0,idleHold=0,tot=0,fin={},pl={},sw=0,swt={},pulls0=T.dp.pulls,pp0=LP:GetAttribute("PetPullCount"),busyhist={}} G.PETPLAN=R
local function P0() for _,P in ipairs(workspace.Plots:GetChildren()) do local w=P:FindFirstChild("WaxStations") if w then for _,s in ipairs(w:GetChildren()) do if s:GetAttribute("PourOwner")==uid then return w end end end end end
local ws=P0() if not ws then print("no plot") return end
local srv=function() return workspace:GetServerTimeNow() end
local function A(k) return tonumber(LP:GetAttribute(k)) or 0 end
local function left(st) local ph=st:FindFirstChild("SquishyPlaceHolder") local tg=ph and ph:FindFirstChild("TimerGui") local tl=tg and tg:FindFirstChildWhichIsA("TextLabel",true) local s=tl and tl.Text if type(s)~="string" or s:find("-",1,true) then return nil end local a,b,c=s:match("^%s*(%d+):(%d+):?(%d*)%s*$") if not a then return nil end return c~="" and a*3600+b*60+c or a*60+b end
task.spawn(function()
 local prev={} local last=srv() local sig0 local lastS=0
 while G.PETPLAN==R and os.time()-R.t0<600 do
  pcall(function()
   local t=srv() local dt=t-last last=t R.n=R.n+1 R.tot=R.tot+dt
   local w,so,lw,rs,hs=A("PetWaxSpeed"),A("PetSocialWax"),A("PetLongWax"),A("PetRollSpeed"),0
   local gifts=tostring(LP:GetAttribute("GuildPetGifts") or "")
   local sig=("%.2f/%.2f/%.2f/%.2f"):format(w,so,lw,rs)
   R.frac[sig]=(R.frac[sig] or 0)+dt
   local lk=gifts:find("socialLuck",1,true) and 1 or 0 local inc=gifts:find("socialIncome",1,true) and 1 or 0 local hsg=gifts:find("socialHeadStart",1,true) and 1 or 0 local wxg=gifts:find("socialWax",1,true) and 1 or 0
   for k,v in pairs({gl=lk,gi=inc,gh=hsg,gw=wxg}) do R[k]=(R[k] or 0)+v*dt end
   local held=LP:GetAttribute("SquishyEquipped") held=held and held~="" and held or nil
   if held then R.held=(R.held or 0)+dt end
   if sig~=sig0 then R.sw=R.sw+1 R.swt[#R.swt+1]=("%.1f %s"):format(t%10000,sig) sig0=sig end
   local free=0
   for _,st in ipairs(ws:GetChildren()) do if st:GetAttribute("Unlocked") then
    local id=st:GetAttribute("HasSquishy") and st:GetAttribute("PourId") or nil local p=prev[st.Name]
    if not id then free=free+1 end
    if p and p.id and p.id~=id then R.fin[#R.fin+1]=("%.1f,%s,%s,%.1f,%d"):format(t%10000,p.n or "?",st.Name,p.at and t-p.at or -1,p.h or 0) end
    if id and (not p or p.id~=id) then
      prev[st.Name]={id=id,at=p and t or nil,free=p and p.freeAt and t-p.freeAt or nil} p=prev[st.Name] p.new=p.at~=nil
      p.w,p.so,p.gh,p.dur=w,so,hsg,(tonumber(st:GetAttribute("PourEnd")) or 0)-t
    elseif not id and (not p or p.id) then prev[st.Name]={freeAt=t} p=prev[st.Name] end
    if id and p then
      if not p.n then p.n=T.waxName(st) end
      local h=0 for _ in tostring(st:GetAttribute("Helpers") or ""):gmatch("%d+") do h=h+1 end
      p.h=h
      if p.new and not p.lg and p.at and t-p.at>1.5 then p.lg=true p.new=false
        R.pl[#R.pl+1]=("%.1f,%s,%s,free%.1f,w%.2f,s%.2f,h%d,dur%.0f,long%s,left%s,nowdur%.0f,nh%d"):format(p.at%10000,tostring(p.n),st.Name,p.free or -1,p.w,p.so,p.gh,p.dur,tostring(st:GetAttribute("PourLong")),tostring(left(st)),(tonumber(st:GetAttribute("PourEnd")) or 0)-t,h) end
    end
   end end
   R.idle=R.idle+free*dt R.busyhist[free]=(R.busyhist[free] or 0)+dt
   if t-lastS>=1 and #R.spd<420 then lastS=t local x={} for _,n in ipairs({"1","6","12"}) do local st=ws:FindFirstChild(n) if st and st:GetAttribute("HasSquishy") then x[#x+1]=n..":"..tostring(left(st))..":"..(prev[n] and prev[n].h or "") end end R.spd[#R.spd+1]=("%.1f %.2f %.2f %.2f %s"):format(t%10000,w,so,lw,table.concat(x," ")) end
  end)
  task.wait(0.2)
 end
 R.run=false R.t1=os.time() R.pulls1=T.dp.pulls R.pp1=LP:GetAttribute("PetPullCount")
end)
local dd=T.clan.derby print("started",B.me,os.date("%H:%M:%S"),"score",dd and tostring(dd.score))
