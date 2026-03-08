return {
    -- === SCRIPTS ===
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
        id          = "backup_server",
        name        = "Бэкап-сервер",
        description = "Автоматическое резервное копирование данных",
        cost        = 300,
        category    = "scripts",
        effect      = function(ctx) ctx.hasBackupServer = true end,
        synergies   = {},
    },
    {
        id          = "firewall_upgrade",
        name        = "Файрвол Pro",
        description = "Снижает шанс вирусов и DDoS-атак",
        cost        = 250,
        category    = "scripts",
        effect      = function(ctx) ctx.hasFirewall = true end,
        synergies   = {"auto_scan"},
    },

    -- === HARDWARE ===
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
        id          = "conditioner",
        name        = "Кондиционер",
        description = "Снижает шанс перегрева ПК на 70%",
        cost        = 200,
        category    = "hardware",
        effect      = function(ctx) ctx.hasConditioner = true end,
        synergies   = {"ups_battery"},
    },
    {
        id          = "ups_battery",
        name        = "ИБП (UPS)",
        description = "Защита от скачков напряжения",
        cost        = 350,
        category    = "hardware",
        effect      = function(ctx) ctx.hasUPS = true end,
        synergies   = {"conditioner"},
    },
    -- Note: conditioner + ups_battery = "Инфраструктура" (hardware 2x rarer)
    {
        id          = "expand_club",
        name        = "Расширение клуба",
        description = "+2 ПК (больше клиентов и дохода)",
        cost        = 800,
        category    = "hardware",
        effect      = function(ctx)
            ctx.clubManager:addPCs(2)
        end,
        synergies   = {},
    },

    -- === STAFF ===
    {
        id          = "hire_helper",
        name        = "Помощник",
        description = "Решает простые задачи автоматически",
        cost        = 500,
        category    = "staff",
        effect      = function(ctx) ctx.hasHelper = true end,
        synergies   = {"security_guard"},
    },
    {
        id          = "security_guard",
        name        = "Охранник",
        description = "Предотвращает драки и нарушителей",
        cost        = 300,
        category    = "staff",
        effect      = function(ctx) ctx.hasGuard = true end,
        synergies   = {"hire_helper"},
    },
    -- Note: hire_helper + security_guard = "Полный штат"
    {
        id          = "cleaner",
        name        = "Уборщик",
        description = "Автоматически убирает пролитую еду",
        cost        = 150,
        category    = "staff",
        effect      = function(ctx) ctx.hasCleaner = true end,
        synergies   = {},
    },
    {
        id          = "second_shift",
        name        = "Вторая смена",
        description = "+20% длительность рабочего дня",
        cost        = 400,
        category    = "staff",
        effect      = function(ctx)
            ctx.dayManager.duration = math.floor(ctx.dayManager.duration * 1.2)
        end,
        synergies   = {},
    },

    -- === SKILLS ===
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
    {
        id          = "vip_promo",
        name        = "Реклама VIP",
        description = "Увеличивает шанс VIP-клиентов",
        cost        = 350,
        category    = "skills",
        effect      = function(ctx)
            ctx.vipBoost = (ctx.vipBoost or 0) + 15
        end,
        synergies   = {},
    },

    -- === DECORATION ===
    {
        id          = "vending_machine",
        name        = "Вендинговый автомат",
        description = "+$5 дохода за каждого клиента",
        cost        = 200,
        category    = "decoration",
        effect      = function(ctx)
            ctx.vendingBonus = (ctx.vendingBonus or 0) + 5
        end,
        synergies   = {"bonus_income"},
    },
    -- Note: vending_machine + bonus_income = "Бизнес-империя" (+$3 per PC)
}
