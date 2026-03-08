local Object = require("lib.class")
local Config = require("src.data.config")
local fonts = require("src.ui.fonts")

local PCWidget = Object:extend("PCWidget")

function PCWidget:init(x, y, w, h, pc, taskManager)
    self.x = x
    self.y = y
    self.w = w
    self.h = h
    self.pc = pc
    self.taskManager = taskManager
    self.font = fonts.get(12)
    self.smallFont = fonts.get(10)
    self.pulse = 0
end

function PCWidget:getTaskForPC()
    if not self.taskManager or not self.taskManager.activeTasks then return nil end
    for _, task in ipairs(self.taskManager.activeTasks) do
        if task.targetPC == self.pc.id and not task.completed and not task.failed then
            return task
        end
    end
    return nil
end

function PCWidget:update(dt)
    if self.pc.status == "error" then
        self.pulse = self.pulse + dt * 4
    end
end

function PCWidget:getStatusColor()
    local c = Config.colors
    local s = self.pc.status
    if s == "idle"     then return c.pc_ok
    elseif s == "occupied" then return c.pc_busy
    elseif s == "error"    then return c.pc_error
    elseif s == "offline"  then return c.pc_offline
    else return c.text end
end

function PCWidget:draw()
    local sc = self:getStatusColor()

    local alpha = 1
    if self.pc.status == "error" then
        alpha = 0.5 + 0.5 * math.abs(math.sin(self.pulse))
    end

    -- background
    love.graphics.setColor(0.1, 0.1, 0.18)
    love.graphics.rectangle("fill", self.x, self.y, self.w, self.h, 4, 4)

    -- status border
    love.graphics.setColor(sc[1], sc[2], sc[3], alpha)
    love.graphics.rectangle("line", self.x, self.y, self.w, self.h, 4, 4)

    -- monitor icon
    local mw, mh = 30, 22
    local mx = self.x + (self.w - mw) / 2
    local my = self.y + 8
    love.graphics.setColor(sc[1], sc[2], sc[3], alpha * 0.25)
    love.graphics.rectangle("fill", mx, my, mw, mh, 2, 2)
    love.graphics.setColor(sc[1], sc[2], sc[3], alpha)
    love.graphics.rectangle("line", mx, my, mw, mh, 2, 2)

    -- stand
    love.graphics.rectangle("fill", mx + mw / 2 - 3, my + mh, 6, 4)
    love.graphics.rectangle("fill", mx + mw / 2 - 8, my + mh + 4, 16, 2)

    -- label
    love.graphics.setFont(self.font)
    local label = "PC" .. self.pc.id
    local lw = self.font:getWidth(label)
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(label, self.x + (self.w - lw) / 2, self.y + self.h - 18)

    -- task status
    local task = self:getTaskForPC()
    if task then
        love.graphics.setFont(self.smallFont)
        local c = Config.colors
        local taskStr = task.type .. " " .. math.ceil(task.timer) .. "s"
        local tw = self.smallFont:getWidth(taskStr)
        local tc = task:getTimerPercent() > 0.3 and c.text_warning or c.text_alert
        love.graphics.setColor(tc)
        love.graphics.print(taskStr, self.x + (self.w - tw) / 2, self.y + self.h - 6)
    end
end

return PCWidget
