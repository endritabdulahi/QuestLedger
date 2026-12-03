local Q=dofile("offline/load.lua")
dofile("QuestLedger/QuestLog.lua")
local count=0
local function test(name,fn) fn();count=count+1;print("PASS "..name) end
local graph,qs=Q.Catalog.buildGraph(),Q.Catalog.quests
local function checkWalk(route,place)
    local total=0
    for _,e in ipairs(route.walk) do assert(e.from==place);place=e.to;total=total+e.cost end
    assert(total==route.cost)
end
test("Atlas covers all five required directed edges on a branching graph",function()
    local g=Q.Graph.new()
    for _,e in ipairs({{"a","b"},{"b","a"},{"b","c"},{"c","a"},{"a","c"}}) do g:addEdge(e[1]..e[2],e[1],e[2],1) end
    local required={ab=true,ba=true,bc=true,ca=true,ac=true};local pos="a";local rounds=0
    while next(required) do
        local r=assert(Q.Atlas.round(g,pos,required));local before=0
        for _,e in ipairs(r.path) do assert(e.from==pos);pos=e.to;if required[e.id]then before=before+1 end;required[e.id]=nil end
        assert(before>0);rounds=rounds+1;assert(rounds<=5)
    end
end)
test("Three quests cover nine staged actions with strict prerequisites",function()
    local state=Q.Catalog.demoState();local r=Q.Tracker.route("Gate",state);checkWalk(r,"Gate")
    assert(#r.steps==9 and #r.blocked==0)
    local expected=Q.Catalog.demoState();local stages={"pickup","objective","turnin"}
    for _,s in ipairs(r.steps) do
        if s.id==15 and s.stage=="pickup" then assert(expected[7]==4) end
        assert(stages[expected[s.id]]==s.stage);Q.Tracker.advance(s,expected)
    end
    assert(state[7]==1)
end)
test("Independent exact solver returns a known hand-calculated route",function()
    local q={{id=4,name="Fixture",pickup="Abbey",objective="Eagan",turnin="Abbey"}}
    assert(Q.Planner.optimum(graph,"Gate",q,{[4]=1})==34)
    assert(Q.Planner.plan(graph,"Gate",q,{[4]=1}).cost==34)
end)
test("Exhaustively compare all 64 stage profiles at six starts",function()
    for a=1,4 do for b=1,4 do for c=1,4 do for _,start in ipairs(Q.Catalog.placeOrder) do
        local state={[7]=a,[33]=b,[15]=c}
        local r=Q.Tracker.route(start,state);checkWalk(r,start)
        assert(#r.blocked==0 and r.cost>=Q.Planner.optimum(graph,start,qs,state))
    end end end end
end)
test("Exact route reconstructs legal stops and continuous shortest legs",function()
    local stages={"pickup","objective","turnin"}
    local byId={}
    for _,q in ipairs(qs) do byId[q.id]=q end
    for a=1,4 do for b=1,4 do for c=1,4 do for _,start in ipairs(Q.Catalog.placeOrder) do
        local state={[7]=a,[33]=b,[15]=c}
        local expected=12-a-b-c
        local minimum,route=Q.Planner.optimum(graph,start,qs,state)
        checkWalk(route,start)
        assert(route.cost==minimum and #route.steps==expected and #route.blocked==0)
        local place,elapsed,leg=start,0,1
        for _,step in ipairs(route.steps) do
            local q=byId[step.id]
            assert(step.stage==stages[state[step.id]] and step.place==q[step.stage])
            if step.stage=="pickup" and q.requires then assert(state[q.requires]==4) end
            while elapsed<step.elapsed do
                local edge=assert(route.walk[leg])
                assert(edge.from==place and graph.edges[edge.id]==edge)
                place,elapsed,leg=edge.to,elapsed+edge.cost,leg+1
            end
            assert(place==step.place and elapsed==step.elapsed)
            Q.Tracker.advance(step,state)
        end
        assert(leg==#route.walk+1 and elapsed==minimum)
    end end end end
end)
test("Disconnected objectives are reported",function()
    local g=Q.Graph.new();g:addNode("Start");g:addNode("Far")
    local q={{id=1,name="Far quest",objective="Far",turnin="Far"}}
    local r=Q.Planner.plan(g,"Start",q,{[1]=2});assert(#r.steps==0 and #r.blocked==1)
    assert(Q.Planner.optimum(g,"Start",q,{[1]=2})==math.huge)
end)
test("Duplicate locations remain distinct actions",function()
    local q={{id=1,name="A",turnin="Abbey"},{id=2,name="B",turnin="Abbey"}}
    local r=Q.Planner.plan(graph,"Abbey",q,{[1]=3,[2]=3});assert(r.cost==0 and #r.steps==2)
end)
test("Live tracker distinguishes ready, active, completed and unknown",function()
    local s,u=Q.Tracker.snapshot({{id=33,ready=true},{id=15},{id=999,title="Unknown"}},function(id)return id==7 end)
    assert(s[7]==4 and s[33]==3 and s[15]==2 and u[1]=="Unknown")
end)
test("Finishing each suggested stage eventually empties the demo",function()
    local state=Q.Catalog.demoState();local pos="Gate"
    for i=1,9 do local step=assert(Q.Tracker.route(pos,state).steps[1]);pos=step.place;Q.Tracker.advance(step,state) end
    assert(#Q.Tracker.route(pos,state).steps==0)
end)
test("Quest log handlers prefer modern data and fall back to legacy",function()
    local env={
        C_QuestLog={
            GetNumQuestLogEntries=function() return 3 end,
            GetInfo=function(i)
                return ({
                    {isHeader=true,questID=15},
                    {questID=7,title="Camp"},
                    {questID=33,title="Wolves"},
                })[i]
            end,
            IsComplete=function(id) return id==7 end,
        },
        GetNumQuestLogEntries=function() return 2 end,
        GetQuestLogTitle=function(i)
            if i==1 then return "Header",nil,nil,true,nil,nil,nil,7 end
            return "Echo",nil,nil,false,nil,1,nil,15
        end,
    }
    local rows=Q.QuestLog.read(env)
    assert(#rows==2 and rows[1].id==7 and rows[1].ready and rows[2].id==33 and not rows[2].ready)
    env.C_QuestLog.GetInfo=nil
    rows=Q.QuestLog.read(env)
    assert(#rows==1 and rows[1].id==15 and rows[1].ready)
    assert(#Q.QuestLog.read({})==0)
end)
test("In-game shell loads, handles events and slash commands with mock APIs",function()
    local frames,strings={},{}
    local function frame()
        local f={scripts={},shown=false}
        for _,m in ipairs({"SetSize","SetPoint","SetMovable","EnableMouse","RegisterForDrag","RegisterEvent","Enable","Disable","SetWidth","SetJustifyH","StartMoving","StopMovingOrSizing"})do f[m]=function()end end
        function f:SetScript(e,fn)self.scripts[e]=fn end
        function f:SetText(t)self.text=t end
        function f:CreateFontString()local child=frame();strings[#strings+1]=child;return child end
        function f:Hide()self.shown=false end;function f:Show()self.shown=true end;function f:IsShown()return self.shown end
        return f
    end
    CreateFrame=function()local f=frame();frames[#frames+1]=f;return f end
    SlashCmdList={};C_QuestLog={GetNumQuestLogEntries=function()return 1 end,GetInfo=function()return {questID=7,title="Camp"}end,ReadyForTurnIn=function()return true end}
    dofile("QuestLedger/Addon.lua")
    SlashCmdList.QUESTLEDGER("live");assert(strings[2].text:match("turnin"))
    SlashCmdList.QUESTLEDGER("demo");assert(strings[2].text:match("DEMO"))
    frames[2].scripts.OnClick();assert(strings[2].text:match("DEMO"))
    SlashCmdList.QUESTLEDGER("from Mine");assert(strings[2].text:match("Mine %(manual%)"))
    frames[#frames].scripts.OnEvent();assert(strings[2].text:match("LIVE"))
end)
print(("%d suites passed."):format(count))
