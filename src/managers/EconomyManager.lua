local Object = require("lib.class")
local Config = require("src.data.config")

local EconomyManager = Object:extend("EconomyManager")

function EconomyManager:init()
    self.money = Config.economy.starting_money
    self.reputation = Config.economy.starting_reputation
    self.maxReputation = Config.economy.max_reputation
    self.dailyIncome = 0
    self.tasksCompleted = 0
    self.tasksFailed = 0
end

function EconomyManager:addReward(amount)
    self.money = self.money + amount
    self.dailyIncome = self.dailyIncome + amount
    self.tasksCompleted = self.tasksCompleted + 1
end

function EconomyManager:addReputation(amount)
    self.reputation = math.min(self.maxReputation, self.reputation + amount)
end

function EconomyManager:removeReputation(amount)
    self.reputation = math.max(0, self.reputation - amount)
    self.tasksFailed = self.tasksFailed + 1
end

function EconomyManager:addPassiveIncome(amount)
    self.money = self.money + amount
    self.dailyIncome = self.dailyIncome + amount
end

function EconomyManager:spend(amount)
    if self.money >= amount then
        self.money = self.money - amount
        return true
    end
    return false
end

function EconomyManager:resetDaily()
    self.dailyIncome = 0
    self.tasksCompleted = 0
    self.tasksFailed = 0
end

return EconomyManager
