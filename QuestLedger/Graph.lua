QuestLedger = QuestLedger or {}
local Graph = {}
Graph.__index = Graph
QuestLedger.Graph = Graph

function Graph.new()
    return setmetatable({outgoing = {}, edges = {}, nodes = {}}, Graph)
end
function Graph:addNode(id)
    if not self.outgoing[id] then
        self.outgoing[id] = {}
        self.nodes[#self.nodes + 1] = id
    end
end
function Graph:addEdge(id, from, to, cost, label)
    assert(not self.edges[id] and type(cost)=="number" and cost>=0, "Invalid travel edge")
    self:addNode(from)
    self:addNode(to)
    local edge = {id=id, from=from, to=to, cost=cost, label=label}
    self.edges[id] = edge
    table.insert(self.outgoing[from], edge)
    return edge
end
function Graph:copy()
    local graph = Graph.new()
    for _, place in ipairs(self.nodes) do
        graph:addNode(place)
        for _, edge in ipairs(self.outgoing[place]) do
            graph:addEdge(edge.id, edge.from, edge.to, edge.cost, edge.label)
        end
    end
    return graph
end
