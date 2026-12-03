local Q=dofile("offline/load.lua")
local place=arg[1] or "Gate"
assert(Q.Catalog.places[place],"Unknown start")
local state={}
for i,q in ipairs(Q.Catalog.quests) do
    local stage=tonumber(arg[i+1]) or 1;assert(stage>=1 and stage<=4 and stage==math.floor(stage))
    state[q.id]=stage
end
local route=Q.Tracker.route(place,state)
local exact,shortest=Q.Planner.optimum(Q.Catalog.buildGraph(),place,Q.Catalog.quests,state)
local selected=arg[5]=="exact" and shortest or route
-- All textual values originate in the bundled fixed catalog.
print(string.format('{"atlas":%d,"exact":%d,"steps":[',route.cost,exact))
for i,s in ipairs(selected.steps) do
    if i>1 then io.write(",") end
    io.write(string.format('{"id":%d,"name":"%s","place":"%s","stage":"%s","elapsed":%d}',s.id,s.name,s.place,s.stage,s.elapsed))
end
io.write('],"walk":[')
for i,e in ipairs(selected.walk) do
    if i>1 then io.write(",") end
    io.write(string.format('{"from":"%s","to":"%s","cost":%d}',e.from,e.to,e.cost))
end
print(']}')

