local Q=QuestLedger
local panel=CreateFrame("Frame","QuestLedgerPanel",UIParent,"BasicFrameTemplateWithInset")
panel:SetSize(470,335)
panel:SetPoint("CENTER")
panel:SetMovable(true)
panel:EnableMouse(true)
panel:RegisterForDrag("LeftButton")
panel:SetScript("OnDragStart",panel.StartMoving)
panel:SetScript("OnDragStop",panel.StopMovingOrSizing)
panel:Hide()
local title=panel:CreateFontString(nil,"OVERLAY","GameFontHighlight")
title:SetPoint("TOP",0,-6);title:SetText("QuestLedger  /  Northshire")
local body=panel:CreateFontString(nil,"OVERLAY","GameFontHighlight")
body:SetPoint("TOPLEFT",16,-36);body:SetWidth(438);body:SetJustifyH("LEFT")
local function button(label,x,width,callback)
    local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
    b:SetSize(width,24);b:SetPoint("BOTTOMLEFT",x,14);b:SetText(label);b:SetScript("OnClick",callback)
    return b
end
local demo,current,currentStart,exactMode
local function logRows()
    local rows={}
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo then
        for i=1,C_QuestLog.GetNumQuestLogEntries() do
            local info=C_QuestLog.GetInfo(i)
            if info and not info.isHeader and info.questID then
                local ready=C_QuestLog.ReadyForTurnIn and C_QuestLog.ReadyForTurnIn(info.questID)
                if not ready and C_QuestLog.IsComplete then ready=C_QuestLog.IsComplete(info.questID) end
                rows[#rows+1]={id=info.questID,title=info.title,ready=ready==true or ready==1}
            end
        end
    elseif GetNumQuestLogEntries and GetQuestLogTitle then
        for i=1,GetNumQuestLogEntries() do
            local name,_,_,header,_,complete,_,id=GetQuestLogTitle(i)
            if id and not header then rows[#rows+1]={id=id,title=name,ready=complete==1} end
        end
    end
    return rows
end
local function liveStart()
    if QuestLedgerState and QuestLedgerState.start then return QuestLedgerState.start,"manual" end
    if C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition then
        local map=C_Map.GetBestMapForUnit("player")
        if map==1429 or map==37 then
            local pos=C_Map.GetPlayerMapPosition(map,"player")
            if pos then
                local place,distance=Q.Catalog.nearest(pos.x,pos.y)
                if distance<0.004 then return place,"map position" end
            end
        end
    end
    return "Gate","assumed; set /ql from PLACE"
end
local advance
local function refresh()
    QuestLedgerState=QuestLedgerState or {}
    local mode,state,unknown,start,origin
    if demo then
        state=demo.state;unknown={};start=demo.place;origin="demo";mode="DEMO"
    else
        state,unknown=Q.Tracker.snapshot(logRows(),function(id)
            return C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted and C_QuestLog.IsQuestFlaggedCompleted(id)
        end)
        start,origin=liveStart();mode="LIVE"
    end
    current=Q.Tracker.route(start,state);currentStart=start
    if exactMode then
        local _,optimal=Q.Planner.optimum(Q.Catalog.buildGraph(),start,Q.Catalog.quests,state)
        current=optimal
    end
    local lines={mode.."    "..start.." ("..origin..")",(exactMode and "Exact minimum" or "Atlas travel estimate")..": "..current.cost.." s", ""}
    for i,step in ipairs(current.steps) do
        lines[#lines+1]=string.format("%d. %s  /  %s  /  %s  (+%ds)",i,step.name,step.stage,step.place,step.elapsed)
    end
    if #current.steps==0 then lines[#lines+1]=demo and "Demo complete." or "No active mapped quests in this log." end
    if #unknown>0 then lines[#lines+1]="Unmapped ("..#unknown.."): "..table.concat(unknown,", ",1,math.min(2,#unknown)) end
    if #current.blocked>0 then lines[#lines+1]="Blocked: "..table.concat(current.blocked,", ") end
    lines[#lines+1]="";lines[#lines+1]="Coverage: Northshire quests 7, 33 and 15."
    body:SetText(table.concat(lines,"\n"))
    if demo and #current.steps>0 then advance:Enable() else advance:Disable() end
end
local function show() panel:Show();refresh() end
local function startDemo() exactMode=false;demo={place="Gate",state=Q.Catalog.demoState()};show() end
advance=button("Finish next",16,105,function()
    if demo and current.steps[1] then
        demo.place=current.steps[1].place;Q.Tracker.advance(current.steps[1],demo.state);refresh()
    end
end)
button("Reset demo",130,105,startDemo)
button("Live log",244,90,function()demo=nil;show()end)
button("Replan",343,95,refresh)
SLASH_QUESTLEDGER1="/ql"
SlashCmdList.QUESTLEDGER=function(msg)
    local cmd,arg=msg:match("^%s*(%S*)%s*(.-)%s*$")
    cmd=cmd:lower()
    if cmd=="demo" then startDemo()
    elseif cmd=="live" then demo=nil;show()
    elseif cmd=="exact" or cmd=="atlas" then exactMode=cmd=="exact";show()
    elseif cmd=="from" then
        QuestLedgerState=QuestLedgerState or {}
        if arg:lower()=="auto" then QuestLedgerState.start=nil;show();return end
        for _,name in ipairs(Q.Catalog.placeOrder) do
            if name:lower()==arg:lower() then QuestLedgerState.start=name;demo=nil;show();return end
        end
        print("QuestLedger starts: auto, "..table.concat(Q.Catalog.placeOrder,", "))
    elseif cmd=="compare" then
        if not demo then print("QuestLedger: /ql demo before comparing.");return end
        refresh()
        local exact=Q.Planner.optimum(Q.Catalog.buildGraph(),currentStart,Q.Catalog.quests,demo.state)
        print("QuestLedger: Atlas "..Q.Tracker.route(currentStart,demo.state).cost.." s; exact "..exact.." s on this graph.")
    elseif cmd=="" then show()
    else print("QuestLedger: /ql, /ql demo, /ql live, /ql atlas, /ql exact, /ql compare, /ql from PLACE") end
end
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD");events:RegisterEvent("QUEST_LOG_UPDATE")
events:SetScript("OnEvent",function()if panel:IsShown() and not demo then refresh() end end)

