local Config = require("src.data.config")

local function registerCommands(registry)

    registry:register("help", {
        help = "help — Показать список команд",
        execute = function(args, ctx)
            local lines = registry:getHelp()
            local result = {"=== Доступные команды ==="}
            for _, l in ipairs(lines) do
                table.insert(result, "  " .. l.help)
            end
            return true, result
        end,
    })

    registry:register("status", {
        help = "status [pc<N>] — Статус ПК",
        execute = function(args, ctx)
            if args.pcId then
                local pc = ctx.clubManager:getPC(args.pcId)
                if not pc then return false, "PC" .. args.pcId .. " не найден" end
                local lines = {
                    "=== PC" .. pc.id .. " ===",
                    "Статус: " .. pc:getStatusText(),
                    "RAM:" .. pc.specs.ram .. " CPU:" .. pc.specs.cpu
                        .. " NET:" .. pc.specs.net,
                }
                if pc.client then
                    table.insert(lines, "Клиент: " .. pc.client.name
                        .. " (" .. pc.client.typeLabel .. ")")
                    table.insert(lines, "Терпение: " .. math.floor(pc.client.patience)
                        .. "/" .. pc.client.maxPatience)
                end
                if #pc.problems > 0 then
                    table.insert(lines, "Проблемы: "
                        .. table.concat(pc.problems, ", "))
                end
                return true, lines
            end

            local lines = {"=== Статус клуба ==="}
            for _, pc in ipairs(ctx.clubManager.pcs) do
                local s = pc:getStatusText()
                local extra = ""
                if pc.client then
                    extra = " (" .. pc.client.typeLabel .. ": " .. pc.client.name .. ")"
                end
                if #pc.problems > 0 then extra = extra .. " [!]" end
                table.insert(lines, "PC" .. pc.id .. ": " .. s .. extra)
            end
            return true, lines
        end,
    })

    registry:register("reboot", {
        help = "reboot pc<N> — Перезагрузить ПК",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: reboot pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:reboot()
            ctx.taskManager:checkCommand("reboot", args)
            return true, "PC" .. pc.id .. " перезагружен"
        end,
    })

    registry:register("scan", {
        help = "scan pc<N> — Сканировать на вирусы",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: scan pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            local hasVirus = pc:hasProblem("virus")
            pc.scanResult = hasVirus
            ctx.taskManager:checkCommand("scan", args)
            if hasVirus then
                return true, "Сканирование PC" .. pc.id
                    .. "... Найдены угрозы! Введите 'clean pc" .. pc.id .. "'"
            end
            return true, "Сканирование PC" .. pc.id .. "... Чисто."
        end,
    })

    registry:register("clean", {
        help = "clean pc<N> — Очистить от вирусов",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: clean pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            if not pc.scanResult then
                return false, "Сначала: scan pc" .. pc.id
            end
            pc:removeProblem("virus")
            pc.scanResult = nil
            ctx.taskManager:checkCommand("clean", args)
            return true, "PC" .. pc.id .. " очищен от вирусов"
        end,
    })

    registry:register("diagnose", {
        help = "diagnose pc<N> — Диагностика оборудования",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: diagnose pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            ctx.taskManager:checkCommand("diagnose", args)
            if pc:hasProblem("hardware") then
                return true, "PC" .. pc.id
                    .. ": неисправность! Введите 'repair pc" .. pc.id .. "'"
            end
            return true, "PC" .. pc.id .. ": оборудование в норме"
        end,
    })

    registry:register("repair", {
        help = "repair pc<N> — Ремонт оборудования",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: repair pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:removeProblem("hardware")
            ctx.taskManager:checkCommand("repair", args)
            return true, "PC" .. pc.id .. ": ремонт выполнен"
        end,
    })

    registry:register("install", {
        help = "install pc<N> — Установить ПО",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: install pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:removeProblem("install_needed")
            ctx.taskManager:checkCommand("install", args)
            return true, "ПО установлено на PC" .. pc.id
        end,
    })

    registry:register("kick", {
        help = "kick pc<N> — Выгнать клиента",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: kick pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            if not pc.client then
                return false, "На PC" .. pc.id .. " нет клиента"
            end
            local name = pc.client.name
            pc:removeProblem("rowdy")
            ctx.clubManager:removeClient(args.pcId)
            ctx.taskManager:checkCommand("kick", args)
            return true, "Клиент " .. name .. " выгнан с PC" .. pc.id
        end,
    })

    registry:register("network", {
        help = "network restart — Перезапуск сети",
        execute = function(args, ctx)
            if args.target ~= "restart" and args[1] ~= "restart" then
                return false, "Использование: network restart"
            end
            ctx.taskManager:checkCommand("network", {target = "restart"})
            return true, "Сеть перезапущена. Все подключения восстановлены."
        end,
    })

    registry:register("stats", {
        help = "stats — Финансовая статистика",
        execute = function(args, ctx)
            local e = ctx.economyManager
            return true, {
                "=== Статистика ===",
                "Баланс: $" .. e.money,
                "Репутация: " .. e.reputation .. "/" .. e.maxReputation,
                "Задач решено: " .. e.tasksCompleted,
                "Задач провалено: " .. e.tasksFailed,
                "Доход за день: $" .. e.dailyIncome,
            }
        end,
    })

    registry:register("clear", {
        help = "clear — Очистить терминал",
        execute = function(args, ctx)
            ctx.terminal:clearLog()
            return true, nil
        end,
    })

    -- === NEW COMMANDS ===

    registry:register("cooldown", {
        help = "cooldown pc<N> — Охладить перегретый ПК",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: cooldown pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            if not pc:hasProblem("overheat") then
                return false, "PC" .. pc.id .. " не перегрет"
            end
            pc:removeProblem("overheat")
            ctx.taskManager:checkCommand("cooldown", args)
            return true, "PC" .. pc.id .. " охлаждён. Температура в норме."
        end,
    })

    registry:register("restore", {
        help = "restore pc<N> — Восстановить систему после BSOD",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: restore pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:removeProblem("bsod")
            pc:reboot()
            ctx.taskManager:checkCommand("restore", args)
            return true, "PC" .. pc.id .. ": система восстановлена"
        end,
    })

    registry:register("update", {
        help = "update pc<N> — Обновить систему",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: update pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:removeProblem("needs_update")
            ctx.taskManager:checkCommand("update", args)
            return true, "PC" .. pc.id .. ": система обновлена"
        end,
    })

    registry:register("replace", {
        help = "replace pc<N> — Заменить периферию",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: replace pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:removeProblem("peripheral_broken")
            ctx.taskManager:checkCommand("replace", args)
            return true, "PC" .. pc.id .. ": мышь и клавиатура заменены"
        end,
    })

    registry:register("poweron", {
        help = "poweron pc<N> — Включить ПК после сбоя питания",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: poweron pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:removeProblem("power_off")
            if #pc.problems == 0 then
                pc.status = pc.client and "occupied" or "idle"
            end
            ctx.taskManager:checkCommand("poweron", args)
            return true, "PC" .. pc.id .. " включён"
        end,
    })

    registry:register("firewall", {
        help = "firewall block — Заблокировать атаку",
        execute = function(args, ctx)
            if args.target ~= "block" and args[1] ~= "block" then
                return false, "Использование: firewall block"
            end
            ctx.taskManager:checkCommand("firewall", {target = "block"})
            return true, "Файрвол: атака заблокирована"
        end,
    })

    registry:register("backup", {
        help = "backup restore pc<N> — Восстановить данные из бэкапа",
        execute = function(args, ctx)
            if (args.target ~= "restore" and args[1] ~= "restore") then
                return false, "Использование: backup restore pc<N>"
            end
            if not args.pcId then
                return false, "Укажите номер ПК: backup restore pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:removeProblem("data_loss")
            ctx.taskManager:checkCommand("backup", args)
            return true, "PC" .. pc.id .. ": данные восстановлены из бэкапа"
        end,
    })

    registry:register("warn", {
        help = "warn pc<N> — Предупредить клиента",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: warn pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:removeProblem("fight")
            ctx.taskManager:checkCommand("warn", args)
            return true, "Конфликт у PC" .. pc.id .. " урегулирован"
        end,
    })

    registry:register("clean_hw", {
        help = "clean_hw pc<N> — Очистить оборудование",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: clean_hw pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:removeProblem("food_spill")
            ctx.taskManager:checkCommand("clean_hw", args)
            return true, "PC" .. pc.id .. ": оборудование очищено"
        end,
    })

    registry:register("optimize", {
        help = "optimize pc<N> — Оптимизировать соединение",
        execute = function(args, ctx)
            if not args.pcId then
                return false, "Укажите номер ПК: optimize pc<N>"
            end
            local pc = ctx.clubManager:getPC(args.pcId)
            if not pc then return false, "PC" .. args.pcId .. " не найден" end
            pc:removeProblem("slow_net")
            ctx.taskManager:checkCommand("optimize", args)
            return true, "PC" .. pc.id .. ": соединение оптимизировано"
        end,
    })
end

return registerCommands
