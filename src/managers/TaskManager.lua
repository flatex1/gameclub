local Object = require("lib.class")
local Task = require("src.entities.Task")
local Config = require("src.data.config")

local TaskManager = Object:extend("TaskManager")

function TaskManager:init(clubManager)
    self.clubManager = clubManager
    self.activeTasks = {}
    self.newlySpawned = {}
    self.taskIdCounter = 0
    self.spawnTimer = 0
    self.spawnInterval = Config.difficulty.base_task_interval
    self.day = 1
    self.context = nil
    self.taskTemplates = require("src.data.tasks")
end

function TaskManager:setDay(day)
    self.day = day
    local d = Config.difficulty
    self.spawnInterval = math.max(
        d.min_task_interval,
        d.base_task_interval * (d.interval_multiplier ^ (day - 1))
    )
end

function TaskManager:update(dt)
    self.spawnTimer = self.spawnTimer + dt
    if self.spawnTimer >= self.spawnInterval then
        self.spawnTimer = 0
        self:spawnTask()
    end

    for _, task in ipairs(self.activeTasks) do
        task:update(dt)
    end
end

function TaskManager:spawnTask()
    local templates = self:getAvailableTemplates()
    if #templates == 0 then return end

    local tmpl = templates[math.random(#templates)]

    if self:shouldBlockTask(tmpl) then return end

    local targetPC = nil
    if tmpl.needsPC then
        local valid = {}
        for _, pc in ipairs(self.clubManager.pcs) do
            if tmpl.pcFilter then
                if tmpl.pcFilter(pc) then table.insert(valid, pc) end
            else
                if pc.status ~= "offline" then table.insert(valid, pc) end
            end
        end
        if #valid == 0 then return end
        targetPC = valid[math.random(#valid)]
    end

    self.taskIdCounter = self.taskIdCounter + 1

    local d = Config.difficulty
    local timerMult = math.max(
        d.min_task_timer / d.base_task_timer,
        d.timer_multiplier ^ (self.day - 1)
    )

    local bonusTimer = 0
    if self.context and self.context.bonusTimer then
        bonusTimer = self.context.bonusTimer
    end

    local task = Task({
        id               = self.taskIdCounter,
        type             = tmpl.type,
        targetPC         = targetPC and targetPC.id or nil,
        description      = tmpl.buildDescription(targetPC),
        requiredCommands = tmpl.buildCommands(targetPC),
        timer            = d.base_task_timer * timerMult + bonusTimer,
        reward           = tmpl.reward,
        reputationPenalty = tmpl.reputationPenalty or 10,
        cascadeType      = tmpl.cascadeType,
    })

    table.insert(self.activeTasks, task)
    table.insert(self.newlySpawned, task)

    if targetPC and tmpl.problemType then
        targetPC:addProblem(tmpl.problemType)
    end
end

function TaskManager:shouldBlockTask(tmpl)
    if not self.context then return false end
    local t = tmpl.type
    if t == "overheating" and self.context.hasConditioner and math.random() < 0.7 then
        return true
    end
    if t == "power_outage" and self.context.hasUPS and math.random() < 0.8 then
        return true
    end
    if (t == "virus" or t == "ddos_attack") and self.context.hasFirewall and math.random() < 0.5 then
        return true
    end
    if (t == "virus" or t == "ddos_attack") and self.context.virusChanceReduce and math.random() < self.context.virusChanceReduce then
        return true
    end
    if (t == "hardware" or t == "overheating" or t == "power_outage" or t == "peripheral_broken")
       and self.context.hardwareChanceReduce and math.random() < self.context.hardwareChanceReduce then
        return true
    end
    if t == "data_loss" and self.context.hasBackupServer and math.random() < 0.7 then
        return true
    end
    return false
end

function TaskManager:getAvailableTemplates()
    local out = {}
    for _, t in ipairs(self.taskTemplates) do
        if self.day >= t.minDay then
            table.insert(out, t)
        end
    end
    return out
end

function TaskManager:getNewlySpawned()
    local s = self.newlySpawned
    self.newlySpawned = {}
    return s
end

function TaskManager:getCompletedTasks()
    local done = {}
    for i = #self.activeTasks, 1, -1 do
        if self.activeTasks[i].completed then
            table.insert(done, table.remove(self.activeTasks, i))
        end
    end
    return done
end

function TaskManager:getFailedTasks()
    local failed = {}
    for i = #self.activeTasks, 1, -1 do
        if self.activeTasks[i].failed then
            table.insert(failed, table.remove(self.activeTasks, i))
        end
    end
    return failed
end

function TaskManager:checkCommand(command, args)
    for _, task in ipairs(self.activeTasks) do
        if task:checkCommand(command, args) then
            return task
        end
    end
    return nil
end

function TaskManager:handleCascade(failedTask)
    if failedTask.cascadeType == "virus_spread" and failedTask.targetPC then
        local tid = failedTask.targetPC
        for _, adjId in ipairs({tid - 1, tid + 1}) do
            local pc = self.clubManager:getPC(adjId)
            if pc and pc.status ~= "offline" and not pc:hasProblem("virus") then
                pc:addProblem("virus")
            end
        end
    end
    if failedTask.cascadeType == "power_cascade" and failedTask.targetPC then
        local tid = failedTask.targetPC
        for _, adjId in ipairs({tid - 1, tid + 1}) do
            local pc = self.clubManager:getPC(adjId)
            if pc and pc.status ~= "offline" and not pc:hasProblem("power_off") then
                pc:addProblem("power_off")
                pc.status = "offline"
            end
        end
    end
end

function TaskManager:reset()
    self.activeTasks = {}
    self.newlySpawned = {}
    self.taskIdCounter = 0
    self.spawnTimer = 0
end

return TaskManager
