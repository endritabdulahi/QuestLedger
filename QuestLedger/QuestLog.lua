local QuestLog = {}
QuestLedger.QuestLog = QuestLog

local Reader = {}
Reader.__index = Reader

function Reader:read()
    local rows = {}
    for index = 1, self.count() do
        local row = self:createRow(index)
        if row then rows[#rows + 1] = row end
    end
    return rows
end

local ModernReader = setmetatable({}, { __index = Reader })
ModernReader.__index = ModernReader

function ModernReader:createRow(index)
    local info = self.api.GetInfo(index)
    if not info or info.isHeader or not info.questID then return nil end
    local complete = self.api.ReadyForTurnIn and self.api.ReadyForTurnIn(info.questID)
    if not complete and self.api.IsComplete then complete = self.api.IsComplete(info.questID) end
    return { id = info.questID, title = info.title, ready = complete == true or complete == 1 }
end

local LegacyReader = setmetatable({}, { __index = Reader })
LegacyReader.__index = LegacyReader

function LegacyReader:createRow(index)
    local name, _, _, header, _, complete, _, questID = self.getTitle(index)
    if not questID or header then return nil end
    return { id = questID, title = name, ready = complete == 1 }
end

-- A handler accepts an available API or passes the environment to the next handler.
local function legacy(environment)
    if environment.GetNumQuestLogEntries and environment.GetQuestLogTitle then
        return setmetatable({
            count = environment.GetNumQuestLogEntries,
            getTitle = environment.GetQuestLogTitle,
        }, LegacyReader):read()
    end
    return {}
end

local function modern(environment, nextHandler)
    local api = environment.C_QuestLog
    if api and api.GetNumQuestLogEntries and api.GetInfo then
        return setmetatable({ api = api, count = api.GetNumQuestLogEntries }, ModernReader):read()
    end
    return nextHandler(environment)
end

function QuestLog.read(environment)
    return modern(environment, legacy)
end
