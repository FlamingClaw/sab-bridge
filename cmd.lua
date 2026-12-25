--id:1798203392923
--to:all
local G=getgenv() local RunS=game:GetService("RunService") local reg=getreg()
local me=B.me=="PINKYSAYSG" local tenv=type(gettenv)=="function" and gettenv or nil
print(B.me,"reg len",rawlen(reg),"gettenv",tostring(tenv~=nil),"heap",math.floor(collectgarbage("count")/1024),"t(min) in job",math.floor(workspace.DistributedGameTime/60))
local D={hist={}} G.DEADW={d=D}
local function pass() local r={t=os.clock(),len=rawlen(reg),dead=0,ty={},env={}} local t=os.clock()
  for i=1,r.len do local o=rawget(reg,i) local ty=type(o) r.ty[ty]=(r.ty[ty] or 0)+1
    if ty=="thread" and coroutine.status(o)=="dead" then r.dead=r.dead+1
      if tenv then local ok,e=pcall(tenv,o) local k="?" if ok and type(e)=="table" then local s=rawget(e,"script") if typeof(s)=="Instance" then k=s:GetFullName():sub(-60) elseif e==G then k="GENV" elseif rawget(e,"getgenv") or getmetatable(e) then k="execenv" end end r.env[k]=(r.env[k] or 0)+1 end end
    if i%60==0 and os.clock()-t>0.002 then RunS.Heartbeat:Wait() t=os.clock() end
  end return r end
D.pass=pass
task.spawn(function() for i=1,2 do local ok,r=pcall(pass) if ok then D.hist[#D.hist+1]=r else D.err=r end task.wait(20) end D.done=true end)
