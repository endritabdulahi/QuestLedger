local Atlas = {}
QuestLedger.Atlas = Atlas

-- Each directed edge is a state. The virtual start reaches every outgoing
-- edge at the current place. Reverse DFS finish order makes a forward DAG.
local function orderFrom(graph, start, reverse)
    local seen, finished = {}, {}
    local function visit(place)
        local choices = graph.outgoing[place] or {}
        for i=1,#choices do
            local edge = choices[reverse and (#choices-i+1) or i]
            if not seen[edge.id] then
                seen[edge.id] = true
                visit(edge.to)
                finished[#finished+1] = edge
            end
        end
    end
    visit(start)
    local order = {}
    for i=#finished,1,-1 do order[#order+1]=finished[i] end
    return order
end
local function better(gain, cost, best)
    return not best or gain>best.gain or (gain==best.gain and cost<best.cost)
end
local function candidate(graph, start, required, reverse)
    local order = orderFrom(graph,start,reverse)
    local rank, best = {}, {}
    for i,e in ipairs(order) do
        rank[e.id]=i
        if e.from==start then best[e.id]={gain=required[e.id] and 1 or 0,cost=e.cost} end
    end
    local winner
    for i,e in ipairs(order) do
        local score=best[e.id]
        if score then
            if required[e.id] and better(score.gain,score.cost,winner and best[winner]) then winner=e.id end
            for _,nextEdge in ipairs(graph.outgoing[e.to]) do
                if rank[nextEdge.id]>i then
                    local gain=score.gain+(required[nextEdge.id] and 1 or 0)
                    local cost=score.cost+nextEdge.cost
                    if better(gain,cost,best[nextEdge.id]) then
                        best[nextEdge.id]={gain=gain,cost=cost,previous=e.id}
                    end
                end
            end
        end
    end
    if not winner then return nil end
    local score=best[winner]
    local path={}
    while winner do
        table.insert(path,1,graph.edges[winner])
        winner=best[winner].previous
    end
    return {gain=score.gain,cost=score.cost,path=path}
end
function Atlas.round(graph,start,required)
    local a=candidate(graph,start,required,false)
    local b=candidate(graph,start,required,true)
    if b and better(b.gain,b.cost,a) then return b end
    return a
end

