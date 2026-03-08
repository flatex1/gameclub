return {
    {
        id          = "auto_reboot",
        name        = "Авто-перезагрузка",
        description = "Автоматически перезагружает зависшие ПК",
        cost        = 200,
        category    = "scripts",
        effect      = function(ctx) ctx.autoReboot = true end,
        synergies   = {"auto_scan"},
    },
    {
        id          = "auto_scan",
        name        = "Фоновый антивирус",
        description = "Автоматически сканирует ПК на вирусы",
        cost        = 350,
        category    = "scripts",
        effect      = function(ctx) ctx.autoScan = true end,
        synergies   = {"auto_reboot"},
    },
    {
        id          = "upgrade_ram",
        name        = "Апгрейд RAM",
        description = "Увеличивает RAM всех ПК. Реже зависания",
        cost        = 300,
        category    = "hardware",
        effect      = function(ctx)
            for _, pc in ipairs(ctx.clubManager.pcs) do
                pc.specs.ram = math.min(3, pc.specs.ram + 1)
            end
        end,
        synergies   = {},
    },
    {
        id          = "upgrade_net",
        name        = "Улучшение сети",
        description = "Быстрый интернет. Клиенты довольнее",
        cost        = 250,
        category    = "hardware",
        effect      = function(ctx)
            for _, pc in ipairs(ctx.clubManager.pcs) do
                pc.specs.net = math.min(3, pc.specs.net + 1)
            end
        end,
        synergies   = {"bonus_income"},
    },
    {
        id          = "fast_commands",
        name        = "Горячие клавиши",
        description = "Время на выполнение задач +15 сек",
        cost        = 400,
        category    = "skills",
        effect      = function(ctx) ctx.bonusTimer = (ctx.bonusTimer or 0) + 15 end,
        synergies   = {},
    },
    {
        id          = "hire_helper",
        name        = "Помощник",
        description = "Помощник решает простые задачи автоматически",
        cost        = 500,
        category    = "staff",
        effect      = function(ctx) ctx.hasHelper = true end,
        synergies   = {},
    },
    {
        id          = "reputation_boost",
        name        = "Реклама",
        description = "+15 к репутации",
        cost        = 150,
        category    = "skills",
        effect      = function(ctx)
            ctx.economyManager.reputation = math.min(
                ctx.economyManager.maxReputation,
                ctx.economyManager.reputation + 15
            )
        end,
        synergies   = {},
    },
    {
        id          = "bonus_income",
        name        = "Премиум-тариф",
        description = "Доход с занятых ПК x2",
        cost        = 450,
        category    = "skills",
        effect      = function(ctx)
            ctx.incomeMultiplier = (ctx.incomeMultiplier or 1) * 2
        end,
        synergies   = {"upgrade_net"},
    },
}
