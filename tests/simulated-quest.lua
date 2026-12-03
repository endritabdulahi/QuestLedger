local panelText, eventFrame
local function frame()
    local widget = { events = {}, shown = false }
    for _, method in ipairs({ "SetSize", "SetPoint", "SetMovable", "EnableMouse",
        "RegisterForDrag", "SetWidth", "SetJustifyH", "Enable", "Disable" }) do
        widget[method] = function() end
    end
    function widget:SetScript(event, handler) self[event] = handler end
    function widget:RegisterEvent(event)
        self.events[event] = true
        eventFrame = self
    end
    function widget:CreateFontString() return frame() end
    function widget:SetText(text)
        if text:match("^LIVE%s") then panelText = text end
    end
    function widget:Hide() self.shown = false end
    function widget:Show() self.shown = true end
    function widget:IsShown() return self.shown end
    return widget
end

local questID = 7
local inLog, ready, turnedIn = false, false, false
CreateFrame = frame
SlashCmdList = {}
C_QuestLog = {
    GetNumQuestLogEntries = function() return inLog and 1 or 0 end,
    GetInfo = function(index)
        assert(index == 1 and inLog)
        return { questID = questID, title = "Kobold Camp Cleanup" }
    end,
    ReadyForTurnIn = function(id) return id == questID and ready end,
    IsQuestFlaggedCompleted = function(id) return id == questID and turnedIn end,
}

-- Load the same files in the same order as the real client.
for line in io.lines("QuestLedger/QuestLedger.toc") do
    local script = line:match("^(%w+%.lua)%s*$")
    if script then dofile("QuestLedger/" .. script) end
end
SlashCmdList.QUESTLEDGER("from Gate")

local function capture(label, cost, expectedSteps)
    assert(panelText:find("Gate (manual)", 1, true))
    assert(panelText:find("Atlas travel estimate: " .. cost .. " s", 1, true))
    local steps = 0
    for _ in panelText:gmatch("\n%d+%. ") do steps = steps + 1 end
    assert(steps == #expectedSteps, label .. ": wrong number of route steps")
    for i, step in ipairs(expectedSteps) do
        assert(panelText:find(i .. ". Kobold Camp Cleanup  /  " .. step, 1, true), label)
    end
    if steps == 0 then
        assert(panelText:find("No active mapped quests in this log.", 1, true))
    end
    print("=== " .. label .. " ===")
    print(panelText)
end

local function questLogUpdate()
    local event = "QUEST_LOG_UPDATE"
    assert(eventFrame.events[event])
    panelText = nil
    eventFrame:OnEvent(event)
    assert(panelText, "Quest-log update did not refresh the open panel")
end

capture("Before acceptance", 0, {})
inLog = true
questLogUpdate()
capture("Quest accepted", 94, { "objective  /  Camp", "turnin  /  Abbey" })
ready = true
questLogUpdate()
capture("Objective complete", 12, { "turnin  /  Abbey" })
inLog, ready, turnedIn = false, false, true
questLogUpdate()
capture("Quest turned in", 0, {})
print("PASS: simulated quest lifecycle refreshed the add-on panel after each event.")
