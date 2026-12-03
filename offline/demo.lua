local Q=dofile("offline/load.lua")
local state,place=Q.Catalog.demoState(),"Gate"
local exactMode=false
local function display()
    local route=Q.Tracker.route(place,state)
    local exact,shortest=Q.Planner.optimum(Q.Catalog.buildGraph(),place,Q.Catalog.quests,state)
    print(("\nQUESTLEDGER    Northshire / %s\nAtlas %d s   Exact %d s   Gap %+d s\n"):format(place,route.cost,exact,route.cost-exact))
    if exactMode then route=shortest end
    print(exactMode and "Displaying the exact route" or "Displaying the Atlas route")
    for i,task in ipairs(route.steps) do
        print(("%2d  %-21s %-10s %-9s  %3d s"):format(i,task.name,task.stage,task.place,task.elapsed))
    end
    if #route.steps==0 then print("All selected quests finished.") end
    return route
end
local route=display()
if arg[1]=="--once" then return end
while true do
    io.write("\n[Enter] finish next  /  [x] switch Atlas/exact  /  [w] walk  /  [r] reset  /  [q] quit > ");io.flush()
    local command=io.read()
    if not command or command=="q" then break
    elseif command=="r" then state,place=Q.Catalog.demoState(),"Gate";exactMode=false
    elseif command=="x" then exactMode=not exactMode
    elseif command=="w" then
        for _,e in ipairs(route.walk) do print(e.from.." -> "..e.to.."  "..(e.label or "walk").."  "..e.cost.." s") end
    elseif command=="" and route.steps[1] then
        place=route.steps[1].place;Q.Tracker.advance(route.steps[1],state)
    end
    route=display()
end
