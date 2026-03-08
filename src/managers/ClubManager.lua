local Object = require("lib.class")
local PC = require("src.entities.PC")
local Client = require("src.entities.Client")
local Config = require("src.data.config")

local ClubManager = Object:extend("ClubManager")

function ClubManager:init()
    self.pcs = {}
    self.clients = {}
    for i = 1, Config.club.pc_count do
        self.pcs[i] = PC(i)
    end
end

function ClubManager:getPC(id)
    return self.pcs[id]
end

function ClubManager:addClient(pcId, clientType)
    local pc = self.pcs[pcId]
    if not pc or pc.status ~= PC.STATUS.IDLE then return false end
    local vipBoost = self._vipBoost or 0
    local ct = clientType or Client.pickRandomType(vipBoost)
    local client = Client(pcId, ct)
    self.clients[pcId] = client
    pc:assignClient(client)
    return true, client
end

function ClubManager:removeClient(pcId)
    local pc = self.pcs[pcId]
    if not pc then return false end
    self.clients[pcId] = nil
    pc:removeClient()
    return true
end

function ClubManager:getOccupiedCount()
    local n = 0
    for _, pc in ipairs(self.pcs) do
        if pc.status == PC.STATUS.OCCUPIED or pc.status == PC.STATUS.ERROR then
            if pc.client then n = n + 1 end
        end
    end
    return n
end

function ClubManager:getIncomeMultiplierSum()
    local sum = 0
    for _, pc in ipairs(self.pcs) do
        if pc.client then
            sum = sum + (pc.client.incomeMultiplier or 1)
        end
    end
    return sum
end

function ClubManager:getFreePCs()
    local free = {}
    for _, pc in ipairs(self.pcs) do
        if pc.status == PC.STATUS.IDLE then
            table.insert(free, pc)
        end
    end
    return free
end

function ClubManager:addPCs(count)
    local startId = #self.pcs + 1
    for i = startId, startId + count - 1 do
        self.pcs[i] = PC(i)
    end
end

return ClubManager
