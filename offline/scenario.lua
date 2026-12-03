local Q=dofile("offline/load.lua")
local function emit(args)
local place=args[1] or "Gate"
assert(Q.Catalog.places[place],"Unknown start")
local state={}
for i,q in ipairs(Q.Catalog.quests) do
    local stage=tonumber(args[i+1]) or 1;assert(stage>=1 and stage<=4 and stage==math.floor(stage))
    state[q.id]=stage
end
local route=Q.Tracker.route(place,state)
local exact,shortest=Q.Planner.optimum(Q.Catalog.buildGraph(),place,Q.Catalog.quests,state)
local selected=args[5]=="exact" and shortest or route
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
end
if arg[1]=="--export" then
    io.write("{")
    local separator=""
    for _,place in ipairs(Q.Catalog.placeOrder) do
        for a=1,4 do for b=1,4 do for c=1,4 do
            for _,method in ipairs({"atlas","exact"}) do
                io.write(separator..'"'..place..':'..a..b..c..':'..method..'":')
                emit({place,a,b,c,method});separator=","
            end
        end end end
    end
    print("}")
else
    emit(arg)
end

