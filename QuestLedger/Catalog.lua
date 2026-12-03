local C={}
QuestLedger.Catalog=C
-- Rough navigational anchors in Elwynn Forest, normalized map coordinates.
C.places={
    Gate={0.483,0.429}, Abbey={0.489,0.416}, Eagan={0.487,0.402},
    Clearing={0.471,0.386}, Camp={0.480,0.361}, Mine={0.483,0.319}
}
C.placeOrder={"Gate","Abbey","Eagan","Clearing","Camp","Mine"}
C.quests={
    {id=7, name="Kobold Camp Cleanup", pickup="Abbey", objective="Camp", turnin="Abbey"},
    {id=33,name="Wolves Across the Border",pickup="Eagan",objective="Clearing",turnin="Eagan"},
    {id=15,name="Investigate Echo Ridge",pickup="Abbey",objective="Mine",turnin="Abbey",requires=7}
}
-- Weights are illustrative walking seconds, not measured game times.
function C.buildGraph()
    local g=QuestLedger.Graph.new()
    local roads={
        {"Gate","Abbey",12},{"Gate","Eagan",24},{"Abbey","Eagan",11},
        {"Eagan","Clearing",18},{"Abbey","Camp",44},{"Clearing","Camp",19},
        {"Camp","Mine",23},{"Eagan","Camp",27}
    }
    for _,r in ipairs(roads) do
        g:addEdge(r[1].."-"..r[2],r[1],r[2],r[3])
        g:addEdge(r[2].."-"..r[1],r[2],r[1],r[3])
    end
    return g
end
function C.demoState()
    return {[7]=1,[33]=1,[15]=1}
end
function C.nearest(x,y)
    local place,dist
    for _,name in ipairs(C.placeOrder) do
        local point=C.places[name]
        local d=(x-point[1])^2+(y-point[2])^2
        if not dist or d<dist then place,dist=name,d end
    end
    return place,dist
end
