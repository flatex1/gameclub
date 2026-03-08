local Object = require("lib.class")
local Config = require("src.data.config")

local DayManager = Object:extend("DayManager")

function DayManager:init()
    self.day = 1
    self.gameTime = 0
    self.duration = Config.day.duration
    self.startHour = Config.day.start_hour
    self.endHour = Config.day.end_hour
    self.dayEnded = false
end

function DayManager:setDay(day)
    self.day = day
    self.gameTime = 0
    self.dayEnded = false
end

function DayManager:update(dt)
    if self.dayEnded then return end
    self.gameTime = self.gameTime + dt
    if self.gameTime >= self.duration then
        self.dayEnded = true
    end
end

function DayManager:getProgress()
    return math.min(1, self.gameTime / self.duration)
end

function DayManager:getFormattedTime()
    local progress = self:getProgress()
    local hours = self.startHour + (self.endHour - self.startHour) * progress
    local h = math.floor(hours)
    local m = math.floor((hours - h) * 60)
    return string.format("%02d:%02d", h, m)
end

return DayManager
