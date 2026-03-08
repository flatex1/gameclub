return {
    -- 1. freeze (day 1)
    {
        type         = "freeze",
        minDay       = 1,
        needsPC      = true,
        problemType  = "freeze",
        reward       = 30,
        reputationPenalty = 5,
        pcFilter     = function(pc) return pc.status == "occupied" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Компьютер завис!"
        end,
        buildCommands = function(pc)
            return {{command = "reboot", args = {pcId = pc.id}}}
        end,
    },

    -- 2. kick_client (day 1)
    {
        type         = "kick_client",
        minDay       = 1,
        needsPC      = true,
        problemType  = "rowdy",
        reward       = 20,
        reputationPenalty = 8,
        pcFilter     = function(pc) return pc.status == "occupied" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Клиент нарушает правила!"
        end,
        buildCommands = function(pc)
            return {{command = "kick", args = {pcId = pc.id}}}
        end,
    },

    -- 3. slow_internet (day 2)
    {
        type         = "slow_internet",
        minDay       = 2,
        needsPC      = true,
        problemType  = "slow_net",
        reward       = 25,
        reputationPenalty = 4,
        pcFilter     = function(pc) return pc.status == "occupied" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Клиент жалуется на медленный интернет"
        end,
        buildCommands = function(pc)
            return {{command = "optimize", args = {pcId = pc.id}}}
        end,
    },

    -- 4. overheating (day 2)
    {
        type         = "overheating",
        minDay       = 2,
        needsPC      = true,
        problemType  = "overheat",
        reward       = 35,
        reputationPenalty = 7,
        pcFilter     = function(pc) return pc.status ~= "offline" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Перегрев! Температура критическая"
        end,
        buildCommands = function(pc)
            return {{command = "cooldown", args = {pcId = pc.id}}}
        end,
    },

    -- 5. update_required (day 2)
    {
        type         = "update_required",
        minDay       = 2,
        needsPC      = true,
        problemType  = "needs_update",
        reward       = 30,
        reputationPenalty = 3,
        pcFilter     = function(pc) return pc.status ~= "offline" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Требуется обновление системы"
        end,
        buildCommands = function(pc)
            return {{command = "update", args = {pcId = pc.id}}}
        end,
    },

    -- 6. virus (day 3)
    {
        type         = "virus",
        minDay       = 3,
        needsPC      = true,
        problemType  = "virus",
        reward       = 60,
        reputationPenalty = 10,
        cascadeType  = "virus_spread",
        pcFilter     = function(pc)
            return pc.status ~= "offline" and not pc:hasProblem("virus")
        end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Обнаружен вирус!"
        end,
        buildCommands = function(pc)
            return {
                {command = "scan",  args = {pcId = pc.id}},
                {command = "clean", args = {pcId = pc.id}},
            }
        end,
    },

    -- 7. install (day 3)
    {
        type         = "install",
        minDay       = 3,
        needsPC      = true,
        problemType  = "install_needed",
        reward       = 40,
        reputationPenalty = 5,
        pcFilter     = function(pc) return pc.status == "occupied" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Клиент просит установить ПО"
        end,
        buildCommands = function(pc)
            return {{command = "install", args = {pcId = pc.id}}}
        end,
    },

    -- 8. bluescreen (day 3)
    {
        type         = "bluescreen",
        minDay       = 3,
        needsPC      = true,
        problemType  = "bsod",
        reward       = 55,
        reputationPenalty = 10,
        pcFilter     = function(pc) return pc.status ~= "offline" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Синий экран смерти (BSOD)!"
        end,
        buildCommands = function(pc)
            return {{command = "restore", args = {pcId = pc.id}}}
        end,
    },

    -- 9. client_fight (day 3)
    {
        type         = "client_fight",
        minDay       = 3,
        needsPC      = true,
        problemType  = "fight",
        reward       = 25,
        reputationPenalty = 12,
        pcFilter     = function(pc) return pc.status == "occupied" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Конфликт между клиентами!"
        end,
        buildCommands = function(pc)
            return {{command = "warn", args = {pcId = pc.id}}}
        end,
    },

    -- 10. peripheral_broken (day 4)
    {
        type         = "peripheral_broken",
        minDay       = 4,
        needsPC      = true,
        problemType  = "peripheral_broken",
        reward       = 45,
        reputationPenalty = 6,
        pcFilter     = function(pc) return pc.status == "occupied" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Сломана мышь или клавиатура!"
        end,
        buildCommands = function(pc)
            return {{command = "replace", args = {pcId = pc.id}}}
        end,
    },

    -- 11. data_loss (day 4)
    {
        type         = "data_loss",
        minDay       = 4,
        needsPC      = true,
        problemType  = "data_loss",
        reward       = 65,
        reputationPenalty = 15,
        pcFilter     = function(pc) return pc.status == "occupied" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Клиент потерял данные!"
        end,
        buildCommands = function(pc)
            return {{command = "backup", args = {pcId = pc.id, target = "restore"}}}
        end,
    },

    -- 12. hardware (day 5)
    {
        type         = "hardware",
        minDay       = 5,
        needsPC      = true,
        problemType  = "hardware",
        reward       = 80,
        reputationPenalty = 15,
        pcFilter     = function(pc) return pc.status ~= "offline" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Аппаратный сбой!"
        end,
        buildCommands = function(pc)
            return {
                {command = "diagnose", args = {pcId = pc.id}},
                {command = "repair",   args = {pcId = pc.id}},
            }
        end,
    },

    -- 13. food_spill (day 5)
    {
        type         = "food_spill",
        minDay       = 5,
        needsPC      = true,
        problemType  = "food_spill",
        reward       = 35,
        reputationPenalty = 5,
        pcFilter     = function(pc) return pc.status == "occupied" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Клиент пролил еду на клавиатуру!"
        end,
        buildCommands = function(pc)
            return {{command = "clean_hw", args = {pcId = pc.id}}}
        end,
    },

    -- 14. network (day 5)
    {
        type         = "network",
        minDay       = 5,
        needsPC      = false,
        reward       = 70,
        reputationPenalty = 12,
        buildDescription = function()
            return "Сетевой сбой! Интернет не работает"
        end,
        buildCommands = function()
            return {{command = "network", args = {target = "restart"}}}
        end,
    },

    -- 15. power_outage (day 6)
    {
        type         = "power_outage",
        minDay       = 6,
        needsPC      = true,
        problemType  = "power_off",
        reward       = 90,
        reputationPenalty = 18,
        cascadeType  = "power_cascade",
        pcFilter     = function(pc) return pc.status ~= "offline" end,
        buildDescription = function(pc)
            return "PC" .. pc.id .. ": Скачок напряжения! ПК выключился"
        end,
        buildCommands = function(pc)
            return {{command = "poweron", args = {pcId = pc.id}}}
        end,
    },

    -- 16. ddos_attack (day 7)
    {
        type         = "ddos_attack",
        minDay       = 7,
        needsPC      = false,
        reward       = 100,
        reputationPenalty = 20,
        buildDescription = function()
            return "DDoS-атака на сеть клуба!"
        end,
        buildCommands = function()
            return {
                {command = "firewall", args = {target = "block"}},
                {command = "network",  args = {target = "restart"}},
            }
        end,
    },
}
