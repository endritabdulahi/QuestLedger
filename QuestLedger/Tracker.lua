local T={}
QuestLedger.Tracker=T
-- Lua adapters supply rows {id, ready}. Unknown quest IDs remain visible as unmapped.
function T.snapshot(rows, completed)
    local known,state,unknown={},{},{}
    for _,q in ipairs(QuestLedger.Catalog.quests) do
        known[q.id]=true
        if completed(q.id) then state[q.id]=4 end
    end
    for _,item in ipairs(rows) do
        if known[item.id] then state[item.id]=item.ready and 3 or 2
        else unknown[#unknown+1]=item.title or tostring(item.id) end
    end
    return state,unknown
end
function T.route(start,state)
    return QuestLedger.Planner.plan(QuestLedger.Catalog.buildGraph(),start,QuestLedger.Catalog.quests,state)
end
function T.advance(step,state)
    if step then state[step.id]=math.min(4,(state[step.id] or 1)+1) end
end
