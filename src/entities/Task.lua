local Object = require("lib.class")

local Task = Object:extend("Task")

function Task:init(data)
    self.id               = data.id
    self.type             = data.type
    self.targetPC         = data.targetPC
    self.description      = data.description
    self.requiredCommands = data.requiredCommands
    self.currentStep      = 1
    self.totalSteps       = #data.requiredCommands
    self.timer            = data.timer or 60
    self.maxTimer         = self.timer
    self.reward           = data.reward or 50
    self.reputationPenalty = data.reputationPenalty or 10
    self.completed        = false
    self.failed           = false
    self.cascadeType      = data.cascadeType
end

function Task:update(dt)
    if self.completed or self.failed then return end
    self.timer = self.timer - dt
    if self.timer <= 0 then
        self.failed = true
    end
end

function Task:checkCommand(command, args)
    if self.completed or self.failed then return false end

    local required = self.requiredCommands[self.currentStep]
    if not required then return false end

    if required.command ~= command then return false end

    if required.args then
        for k, v in pairs(required.args) do
            if args[k] ~= v then return false end
        end
    end

    self.currentStep = self.currentStep + 1
    if self.currentStep > self.totalSteps then
        self.completed = true
    end
    return true
end

function Task:getTimerPercent()
    return self.timer / self.maxTimer
end

return Task
