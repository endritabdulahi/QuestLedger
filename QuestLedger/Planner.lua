local P={}
QuestLedger.Planner=P
local stages={"pickup","objective","turnin"}
local function copy(t)
    local result={};for k,v in pairs(t) do result[k]=v end;return result
end
local function eligible(quests,state)
    local list={}
    for _,q in ipairs(quests) do
        local n=state[q.id]
        -- Tracked, already-accepted quests carry evidence their pickup was legal.
        if n and n<=3 and (n>1 or not q.requires or state[q.requires]==4) then
            local stage=stages[n]
            list[#list+1]={id=q.id,place=q[stage],stage=stage,name=q.name,key=q.id.."/"..stage}
        end
    end
    return list
end
function P.plan(graph,start,quests,initial)
    assert(graph.outgoing[start],"Unknown start")
    local state,route=copy(initial),{steps={},walk={},cost=0,blocked={},rounds=0}
    local place=start
    while true do
        local g,targets,lookup=graph:copy(),{},{}
        for _,task in ipairs(eligible(quests,state)) do
            if g.outgoing[task.place] then
                g:addEdge(task.key,task.place,task.place,0,task.name)
                targets[task.key]=true; lookup[task.key]=task
            end
        end
        local chain=QuestLedger.Atlas.round(g,place,targets)
        if not chain then break end
        route.rounds=route.rounds+1
        for _,edge in ipairs(chain.path) do
            route.cost=route.cost+edge.cost
            table.insert(route.walk,edge)
            place=edge.to
            local task=lookup[edge.id]
            if task then
                task.elapsed=route.cost
                table.insert(route.steps,task)
                state[task.id]=state[task.id]+1
            end
        end
    end
    for _,q in ipairs(quests) do
        if state[q.id] and state[q.id]<4 then table.insert(route.blocked,q.name) end
    end
    return route
end
-- Independent small-instance oracle. Floyd-Warshall gives true leg costs.
-- Memoized enumeration visits each legal sequence of stages on this graph.
function P.optimum(graph,start,quests,initial)
    if #quests>5 then return nil,"Exact comparison limited to five quests" end
    local d,first={},{}
    for _,a in ipairs(graph.nodes) do
        d[a]={};first[a]={}
        for _,b in ipairs(graph.nodes) do d[a][b]=a==b and 0 or math.huge end
        for _,e in ipairs(graph.outgoing[a]) do
            if e.cost<d[a][e.to] then d[a][e.to]=e.cost;first[a][e.to]=e end
        end
    end
    for _,k in ipairs(graph.nodes) do for _,a in ipairs(graph.nodes) do for _,b in ipairs(graph.nodes) do
        local via=d[a][k]+d[k][b]
        if via<d[a][b] then d[a][b]=via;first[a][b]=first[a][k] end
    end end end
    local memo,choices={},{}
    local function solve(place,state)
        local key=place
        local left=false
        for _,q in ipairs(quests) do
            local stage=state[q.id] or 0; key=key..":"..stage
            if stage>0 and stage<4 then left=true end
        end
        if not left then return 0 end
        if memo[key] then return memo[key] end
        local best=math.huge
        for _,task in ipairs(eligible(quests,state)) do
            local leg=d[place][task.place] or math.huge
            if leg<math.huge then
                local nextState=copy(state);nextState[task.id]=nextState[task.id]+1
                local cost=leg+solve(task.place,nextState)
                if cost<best then best=cost;choices[key]=task end
            end
        end
        memo[key]=best;return best
    end
    local minimum=solve(start,initial)
    local route={cost=0,steps={},walk={},blocked={}}
    local place,state=start,copy(initial)
    while minimum<math.huge do
        local key=place
        for _,q in ipairs(quests) do key=key..":"..(state[q.id] or 0) end
        local task=choices[key];if not task then break end
        while place~=task.place do
            local edge=first[place][task.place]
            route.walk[#route.walk+1]=edge;route.cost=route.cost+edge.cost;place=edge.to
        end
        route.steps[#route.steps+1]={id=task.id,stage=task.stage,place=place,name=task.name,elapsed=route.cost}
        state[task.id]=state[task.id]+1
    end
    if minimum==math.huge then
        for _,q in ipairs(quests) do if state[q.id] and state[q.id]<4 then table.insert(route.blocked,q.name) end end
    end
    return minimum,route
end
