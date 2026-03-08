local State = require("src.core.State")
local Config = require("src.data.config")
local Terminal = require("src.ui.Terminal")
local HUD = require("src.ui.HUD")
local ClubView = require("src.ui.ClubView")
local ClubManager = require("src.managers.ClubManager")
local TaskManager = require("src.managers.TaskManager")
local DayManager = require("src.managers.DayManager")
local EconomyManager = require("src.managers.EconomyManager")
local UpgradeManager = require("src.managers.UpgradeManager")
local CommandParser = require("src.systems.CommandParser")
local CommandRegistry = require("src.systems.CommandRegistry")
local registerCommands = require("src.data.commands")
local SaveManager = require("src.core.SaveManager")
local fonts = require("src.ui.fonts")

local PlayState = State:extend("PlayState")

function PlayState:init(game)
    State.init(self, game)

    local W = Config.window.width
    local H = Config.window.height
    local hudH = Config.layout.hud_height
    local clubH = Config.layout.club_height
    local termH = H - hudH - clubH

    self.hud = HUD(0, 0, W, hudH)
    self.terminal = Terminal(0, hudH + clubH, W, termH)
    self.commandParser = CommandParser()
    self.saveManager = SaveManager()
    self.taskFont = fonts.get(11)
end

function PlayState:enter(params)
    params = params or {}
    self.terminal:clear()
    self.terminal.onCommand = function(cmd) self:handleCommand(cmd) end

    self.slotId = params.slotId

    self.clubManager = ClubManager()
    self.taskManager = TaskManager(self.clubManager)
    self.dayManager = DayManager()

    if params.economyManager then
        self.economyManager = params.economyManager
    else
        self.economyManager = EconomyManager()
        if params.savedMoney then
            self.economyManager.money = params.savedMoney
        end
        if params.savedReputation then
            self.economyManager.reputation = params.savedReputation
        end
    end

    if params.upgradeManager then
        self.upgradeManager = params.upgradeManager
    else
        self.upgradeManager = UpgradeManager()
    end

    self.context = params.context or {}
    self.context.clubManager = self.clubManager
    self.context.taskManager = self.taskManager
    self.context.dayManager = self.dayManager
    self.context.economyManager = self.economyManager
    self.context.upgradeManager = self.upgradeManager
    self.context.terminal = self.terminal

    self.commandRegistry = CommandRegistry()
    registerCommands(self.commandRegistry)

    local hudH = Config.layout.hud_height
    local clubH = Config.layout.club_height
    self.clubView = ClubView(0, hudH, Config.window.width, clubH, self.clubManager)

    local day = params.day or 1
    self.dayManager:setDay(day)
    self.taskManager:setDay(day)
    self.economyManager:resetDaily()

    self.clientSpawnTimer = 0
    self.passiveIncomeTimer = 0
    self.autoTaskTimer = 0
    self.transitionTimer = nil
    self.dayEndHandled = false

    self.terminal:addLine(
        "=== День " .. day .. " | Начало смены ===",
        Config.colors.text_warning
    )
    self.terminal:addLine(
        "Время: 09:00 — 21:00 | Введите 'help' для справки",
        Config.colors.text_info
    )
    self.terminal:addLine("", Config.colors.text)

    local initial = math.min(Config.club.pc_count, 2 + math.floor(day / 2))
    for i = 1, initial do
        self.clubManager:addClient(i)
    end
end

-- ── command handling ──

function PlayState:handleCommand(input)
    local parsed = self.commandParser:parse(input)
    local success, result = self.commandRegistry:execute(parsed, self.context)

    if result then
        local color = success and Config.colors.text_system
                              or  Config.colors.text_alert
        if type(result) == "table" then
            for _, line in ipairs(result) do
                self.terminal:addLine(line, color)
            end
        else
            self.terminal:addLine(result, color)
        end
    end

    self:processCompletedTasks()
end

-- ── task lifecycle ──

function PlayState:processCompletedTasks()
    for _, task in ipairs(self.taskManager:getCompletedTasks()) do
        self.economyManager:addReward(task.reward)
        self.economyManager:addReputation(5)
        self.terminal:addLine(
            "[OK] Задача решена! +" .. task.reward .. "$",
            Config.colors.text_system
        )
    end
end

function PlayState:processFailedTasks()
    for _, task in ipairs(self.taskManager:getFailedTasks()) do
        self.economyManager:removeReputation(task.reputationPenalty)
        self.terminal:addLine(
            "[FAIL] " .. task.description .. " — не решено!",
            Config.colors.text_alert
        )
        self.taskManager:handleCascade(task)

        if self.economyManager.reputation <= 0 then
            self.game:changeState("gameover", {
                day = self.dayManager.day,
                money = self.economyManager.money,
            })
            return
        end
    end
end

function PlayState:processNewTasks()
    for _, task in ipairs(self.taskManager:getNewlySpawned()) do
        self.terminal:addLine("[!] " .. task.description, Config.colors.text_alert)
    end
end

-- ── auto upgrades ──

function PlayState:processAutoTasks()
    if self.context.autoReboot then
        for _, pc in ipairs(self.clubManager.pcs) do
            if pc:hasProblem("freeze") then
                pc:removeProblem("freeze")
                self.taskManager:checkCommand("reboot", {pcId = pc.id})
                self.terminal:addLine(
                    "[AUTO] PC" .. pc.id .. " перезагружен",
                    Config.colors.text_info
                )
            end
        end
    end
    if self.context.hasHelper then
        for _, pc in ipairs(self.clubManager.pcs) do
            if pc:hasProblem("rowdy") then
                pc:removeProblem("rowdy")
                self.clubManager:removeClient(pc.id)
                self.taskManager:checkCommand("kick", {pcId = pc.id})
                self.terminal:addLine(
                    "[AUTO] Помощник выгнал нарушителя с PC" .. pc.id,
                    Config.colors.text_info
                )
            end
        end
    end
    self:processCompletedTasks()
end

-- ── update ──

function PlayState:update(dt)
    if not self.dayManager.dayEnded then
        self.dayManager:update(dt)
        self.taskManager:update(dt)

        self:processNewTasks()
        self:processFailedTasks()

        -- client spawning
        self.clientSpawnTimer = self.clientSpawnTimer + dt
        if self.clientSpawnTimer >= 5 then
            self.clientSpawnTimer = 0
            local free = self.clubManager:getFreePCs()
            if #free > 0 and math.random() < 0.6 then
                local pc = free[math.random(#free)]
                self.clubManager:addClient(pc.id)
            end
        end

        -- passive income
        self.passiveIncomeTimer = self.passiveIncomeTimer + dt
        if self.passiveIncomeTimer >= 30 then
            self.passiveIncomeTimer = 0
            local occ = self.clubManager:getOccupiedCount()
            local mult = self.context.incomeMultiplier or 1
            self.economyManager:addPassiveIncome(
                math.floor(occ * Config.economy.base_pc_income * mult)
            )
        end

        -- auto upgrades
        if self.context.autoReboot or self.context.hasHelper then
            self.autoTaskTimer = self.autoTaskTimer + dt
            if self.autoTaskTimer >= 8 then
                self.autoTaskTimer = 0
                self:processAutoTasks()
            end
        end
    end

    -- day ended
    if self.dayManager.dayEnded and not self.dayEndHandled then
        self.dayEndHandled = true
        self.terminal:addLine("", Config.colors.text)
        self.terminal:addLine(
            "=== День " .. self.dayManager.day .. " окончен ===",
            Config.colors.text_warning
        )
        self.terminal:addLine(
            "Заработано: $" .. self.economyManager.dailyIncome
                .. " | Решено: " .. self.economyManager.tasksCompleted
                .. " | Провалено: " .. self.economyManager.tasksFailed,
            Config.colors.text_info
        )
        self.transitionTimer = 3

        if self.slotId then
            self.saveManager:saveToSlot(self.slotId, {
                day = self.dayManager.day + 1,
                money = self.economyManager.money,
                reputation = self.economyManager.reputation,
                upgrades = self.upgradeManager.purchased,
            })
        end
    end

    -- shop transition
    if self.transitionTimer then
        self.transitionTimer = self.transitionTimer - dt
        if self.transitionTimer <= 0 then
            self.transitionTimer = nil
            self.game:changeState("shop", {
                slotId = self.slotId,
                day = self.dayManager.day,
                economyManager = self.economyManager,
                upgradeManager = self.upgradeManager,
                context = self.context,
            })
        end
    end

    self.terminal:update(dt)
    self.clubView:update(dt)

    self.hud:setData({
        day        = self.dayManager.day,
        time       = self.dayManager:getFormattedTime(),
        money      = self.economyManager.money,
        reputation = self.economyManager.reputation,
    })
end

-- ── draw ──

function PlayState:draw()
    self.hud:draw()
    self.clubView:draw()
    self.terminal:draw()

    -- active tasks sidebar
    local tasks = self.taskManager.activeTasks
    if #tasks > 0 then
        love.graphics.setFont(self.taskFont)
        local tx = Config.window.width - 200
        local ty = Config.layout.hud_height + 5

        love.graphics.setColor(1, 1, 1, 0.4)
        love.graphics.print("Задачи:", tx, ty)

        for i, task in ipairs(tasks) do
            local y = ty + i * 15
            local pct = task:getTimerPercent()
            local col = pct > 0.3 and Config.colors.text_warning
                                  or  Config.colors.text_alert
            love.graphics.setColor(col)
            love.graphics.print(
                task.type .. " [" .. math.ceil(task.timer) .. "s]", tx, y
            )
        end
    end

    -- transition hint
    if self.transitionTimer then
        love.graphics.setColor(Config.colors.text_warning)
        love.graphics.print(
            "Переход в магазин через "
                .. math.ceil(self.transitionTimer) .. "...",
            Config.window.width / 2 - 100,
            Config.window.height / 2
        )
    end
end

-- ── input ──

function PlayState:keypressed(key)
    self.terminal:keypressed(key)
    if key == "escape" then
        self.game:changeState("menu")
    end
end

function PlayState:textinput(text)
    self.terminal:textinput(text)
end

function PlayState:wheelmoved(x, y)
    if y > 0 then self.terminal:scroll(-3)
    elseif y < 0 then self.terminal:scroll(3) end
end

return PlayState
