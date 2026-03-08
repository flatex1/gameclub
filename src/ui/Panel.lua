local Object = require("lib.class")
local Config = require("src.data.config")

local Panel = Object:extend("Panel")

function Panel:init(x, y, w, h)
    self.x = x
    self.y = y
    self.w = w
    self.h = h
end

function Panel:draw()
    love.graphics.setColor(Config.colors.panel_border)
    love.graphics.rectangle("line", self.x, self.y, self.w, self.h, 4, 4)
end

function Panel:contains(px, py)
    return px >= self.x and px <= self.x + self.w
       and py >= self.y and py <= self.y + self.h
end

return Panel
