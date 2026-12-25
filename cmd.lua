--id:1798202920345
--to:all
local G=getgenv() local RunS=game:GetService("RunService") local LP=game.Players.LocalPlayer
local M=G.MEMT local s=M and M.snap() or {}
print(B.me,"heap",s[2],"inst",s[3],"t",s[1],"start",M and M.s[1][2],M and M.s[1][3])
local function size(t,cap) local n=0 for _ in next,t do n=n+1 if n>=cap then break end end return n end
local seenF={}
local out={}
for _,nm in ipairs({"RenderStepped","PreRender","Heartbeat","Stepped","PreSimulation","PostSimulation"}) do
  local ok,cs=pcall(getconnections,RunS[nm])
  for _,c in ipairs(ok and cs or {}) do
    local okF,f=pcall(function() return c.Function end)
    if okF and type(f)=="function" and not seenF[f] then seenF[f]=true
      local okI,src,ln=pcall(debug.info,f,"sl")
      local okU,ups=pcall(debug.getupvalues,f)
      if okU and type(ups)=="table" then
        for i,u in pairs(ups) do if type(u)=="table" and not getmetatable(u) then
          local n=size(u,20000)
          if n>40 then out[#out+1]={n,nm.." "..tostring(src):match("[^%.]+%.?[^%.]*$")..":"..tostring(ln).."#"..tostring(i)..(c.Enabled==false and " OFF" or "")} end
          if tostring(src):find("SquishyHandler",1,true) then
            local tot,dead,pc=0,0,0 for k,v in next,u do if typeof(k)=="Instance" and type(v)=="table" and v.mesh~=nil then tot=tot+1 if not k.Parent then dead=dead+1 end local td=rawget(v,"toppingData") if td and td.pieces then for _ in next,td.pieces do pc=pc+1 end end end end
            if tot>0 then print("  SQUISHY u"..i,"entries",tot,"parentless",dead,"topping pieces held",pc) end
          end
        end end
      end
    end
  end
end
table.sort(out,function(a,b) return a[1]>b[1] end)
for i=1,math.min(#out,14) do print("  ",out[i][1],out[i][2]) end
