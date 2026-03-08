local Object = require("lib.class")

local Client = Object:extend("Client")

local NAMES = {
    "Алексей", "Дмитрий", "Сергей", "Михаил", "Андрей",
    "Елена", "Ольга", "Наталья", "Максим", "Иван",
    "Кирилл", "Павел", "Артём", "Никита", "Денис",
}

Client.TYPES = {
    regular = {
        label            = "Клиент",
        incomeMultiplier = 1,
        patience         = 100,
        troubleChance    = 0,
        preferredProblem = nil,
        weight           = 40,
    },
    gamer = {
        label            = "Геймер",
        incomeMultiplier = 1.5,
        patience         = 80,
        troubleChance    = 0.15,
        preferredProblem = "freeze",
        weight           = 25,
    },
    student = {
        label            = "Студент",
        incomeMultiplier = 0.7,
        patience         = 140,
        troubleChance    = 0.05,
        preferredProblem = "install_needed",
        weight           = 20,
    },
    hacker = {
        label            = "Хакер",
        incomeMultiplier = 1,
        patience         = 90,
        troubleChance    = 0.2,
        preferredProblem = "virus",
        weight           = 5,
    },
    vip = {
        label            = "VIP",
        incomeMultiplier = 3,
        patience         = 40,
        troubleChance    = 0,
        preferredProblem = nil,
        weight           = 5,
    },
    kid = {
        label            = "Ребёнок",
        incomeMultiplier = 0.5,
        patience         = 120,
        troubleChance    = 0.18,
        preferredProblem = "peripheral_broken",
        weight           = 5,
    },
}

function Client:init(pcId, clientType)
    self.pcId = pcId
    self.name = NAMES[math.random(#NAMES)]

    local ct = clientType or Client.pickRandomType()
    self.clientType = ct
    local info = Client.TYPES[ct]
    self.typeLabel = info.label
    self.incomeMultiplier = info.incomeMultiplier
    self.patience = info.patience
    self.maxPatience = info.patience
    self.troubleChance = info.troubleChance
    self.preferredProblem = info.preferredProblem
    self.paying = true
    self.troubleCooldown = 0
end

function Client.pickRandomType(vipBoost)
    local types = Client.TYPES
    local totalWeight = 0
    local entries = {}
    for id, info in pairs(types) do
        local w = info.weight
        if id == "vip" and vipBoost then w = w + vipBoost end
        totalWeight = totalWeight + w
        table.insert(entries, {id = id, weight = w})
    end
    local roll = math.random() * totalWeight
    local acc = 0
    for _, e in ipairs(entries) do
        acc = acc + e.weight
        if roll <= acc then return e.id end
    end
    return "regular"
end

function Client:decreasePatience(amount)
    self.patience = math.max(0, self.patience - amount)
end

function Client:isAngry()
    return self.patience <= 0
end

function Client:updateTrouble(dt)
    if self.troubleCooldown > 0 then
        self.troubleCooldown = self.troubleCooldown - dt
        return nil
    end
    if self.troubleChance > 0 and math.random() < self.troubleChance * dt * 0.1 then
        self.troubleCooldown = 30
        return self.preferredProblem
    end
    return nil
end

return Client
