--id:1798206438748
--to:PINKYSAYSG
local G=getgenv() if B.me~="PINKYSAYSG" then return end
local T=G.MEMT2 T.stop=true if G.MEMPRUNE then G.MEMPRUNE.on=false end T.pfListener(false)
local n,k=0,0 for s,id in pairs(G.MEMDROP.snd) do k=k+1 if s.Parent and s.SoundId=="" then s.SoundId=id n=n+1 end end
print("listener back; sounds restored",n,"of",k,"images restored earlier",G.MEMDROP.restored,"root",#T.pf.root._objects)
G.MEMROOT=nil G.MEMDROP=nil G.MEMS=nil G.REGS=nil G.REGTAB=nil G.SCO=nil G.MEMINST=nil G.DEADW=nil G.MEMOFFC=nil G.MEMSHOWC=nil
