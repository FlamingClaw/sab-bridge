--id:1798563166966
--to:Trashgame6o9o
local T=getgenv().SAB_TEAM print("closing",T.myPid()) task.spawn(function() T.closeMe("the server stopped answering (teleport failed)") end)
