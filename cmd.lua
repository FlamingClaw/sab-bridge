--id:1798244889555
--to:FlamedYou2
local h=game:GetService("HttpService") local H=getgenv().SAB_DERBYHIST writefile("SAB/derbyhist_seed.txt",h:JSONEncode(H)) print(B.me,"samples",#H.list,"span",H.list[#H.list].t-H.list[1].t,"own",H.list[1].own,H.list[#H.list].own,"w",H.w,"up",T and T.clan and T.clan.derby and T.clan.derby.up or getgenv().SAB_TEAM.clan.derby.up)
