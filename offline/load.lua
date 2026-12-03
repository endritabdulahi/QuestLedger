for _,name in ipairs({"Graph","Atlas","Catalog","Planner","Tracker"}) do
    dofile("QuestLedger/"..name..".lua")
end
return QuestLedger
