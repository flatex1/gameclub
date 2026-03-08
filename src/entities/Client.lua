local Object = require("lib.class")

local Client = Object:extend("Client")

local NAMES = {
    "Алексей", "Дмитрий", "Сергей", "Михаил", "Андрей",
    "Елена", "Ольга", "Наталья", "Максим", "Иван",
    "Кирилл", "Павел", "Артём", "Никита", "Денис",
}

function Client:init(pcId)
    self.pcId = pcId
    self.name = NAMES[math.random(#NAMES)]
    self.patience = 100
    self.maxPatience = 100
    self.paying = true
end

function Client:decreasePatience(amount)
    self.patience = math.max(0, self.patience - amount)
end

function Client:isAngry()
    return self.patience <= 0
end

return Client
