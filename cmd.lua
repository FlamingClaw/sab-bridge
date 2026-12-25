--id:1798204866427
--to:PINKYSAYSG
if B.me~="PINKYSAYSG" then return end
local G=getgenv() local S=G.MEMDROP local n,back,by=0,0,{} for s,id in pairs(S.snd) do n=n+1 if s.SoundId~="" then back=back+1 end local p=s.Parent and s.Parent:GetFullName() or "nil" p=p:sub(1,40) by[p]=(by[p] or 0)+1 end
print("cleared",n,"set again by the game",back,S.tags()) local l={} for k,v in pairs(by) do l[#l+1]={v,k} end table.sort(l,function(a,b) return a[1]>b[1] end) for i=1,math.min(14,#l) do print("  ",l[i][1],l[i][2]) end
local M=G.MEMT.s local o={} for i=math.max(1,#M-12),#M do o[#o+1]=math.floor(M[i][2]) end print("heap last",table.concat(o," "),"prune",G.MEMPRUNE.runs,G.MEMPRUNE.scopes,G.MEMPRUNE.troves,G.MEMPRUNE.ms) print("offc",tostring(G.MEMOFFC and G.MEMOFFC.Enabled),"shown",G.MEMSHOW.n)
