local Object = require("lib.class")
local Upgrade = require("src.entities.Upgrade")

local UpgradeManager = Object:extend("UpgradeManager")

function UpgradeManager:init()
    self.upgrades = {}
    self.purchased = {}
    self.activeSynergies = {}

    local data = require("src.data.upgrades")
    for _, d in ipairs(data) do
        self.upgrades[d.id] = Upgrade(d)
    end
end

function UpgradeManager:getAvailable()
    local list = {}
    for _, u in pairs(self.upgrades) do
        if not u.purchased then table.insert(list, u) end
    end
    table.sort(list, function(a, b) return a.cost < b.cost end)
    return list
end

function UpgradeManager:purchase(upgradeId, context)
    local u = self.upgrades[upgradeId]
    if not u or u.purchased then return false, "Уже куплено" end
    if not context.economyManager:spend(u.cost) then
        return false, "Недостаточно средств"
    end
    u:apply(context)
    table.insert(self.purchased, upgradeId)
    self:checkSynergies(context)
    return true
end

function UpgradeManager:checkSynergies(context)
    for _, id in ipairs(self.purchased) do
        local u = self.upgrades[id]
        for _, sid in ipairs(u.synergies) do
            if self:isPurchased(sid) then
                local key = id < sid and (id .. "+" .. sid) or (sid .. "+" .. id)
                if not self.activeSynergies[key] then
                    self.activeSynergies[key] = true
                    self:applySynergy(key, context)
                end
            end
        end
    end
end

function UpgradeManager:applySynergy(key, context)
    if key == "auto_reboot+auto_scan" then
        context.synergyMessages = context.synergyMessages or {}
        table.insert(context.synergyMessages, {
            name = "Крепость",
            desc = "Все ПК получают +20% защиту",
        })
    elseif key == "bonus_income+upgrade_net" then
        context.incomeMultiplier = (context.incomeMultiplier or 1) * 1.5
        context.synergyMessages = context.synergyMessages or {}
        table.insert(context.synergyMessages, {
            name = "Бизнес-класс",
            desc = "Доход с ПК +50%",
        })
    elseif key == "auto_scan+firewall_upgrade" then
        context.virusChanceReduce = (context.virusChanceReduce or 0) + 0.66
        context.synergyMessages = context.synergyMessages or {}
        table.insert(context.synergyMessages, {
            name = "Кибер-щит",
            desc = "Вирусы появляются в 3 раза реже",
        })
    elseif key == "hire_helper+security_guard" then
        context.fullStaff = true
        context.synergyMessages = context.synergyMessages or {}
        table.insert(context.synergyMessages, {
            name = "Полный штат",
            desc = "Задачи с клиентами решаются автоматически",
        })
    elseif key == "conditioner+ups_battery" then
        context.hardwareChanceReduce = (context.hardwareChanceReduce or 0) + 0.5
        context.synergyMessages = context.synergyMessages or {}
        table.insert(context.synergyMessages, {
            name = "Инфраструктура",
            desc = "Hardware-задачи появляются в 2 раза реже",
        })
    elseif key == "bonus_income+vending_machine" then
        context.businessEmpireBonus = (context.businessEmpireBonus or 0) + 3
        context.synergyMessages = context.synergyMessages or {}
        table.insert(context.synergyMessages, {
            name = "Бизнес-империя",
            desc = "+$3 к доходу с каждого ПК",
        })
    end
end

function UpgradeManager:isPurchased(upgradeId)
    for _, id in ipairs(self.purchased) do
        if id == upgradeId then return true end
    end
    return false
end

function UpgradeManager:reset()
    for _, u in pairs(self.upgrades) do u.purchased = false end
    self.purchased = {}
    self.activeSynergies = {}
end

return UpgradeManager
