return {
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
}
