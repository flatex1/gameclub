local Object = require("lib.class")
local Config = require("src.data.config")
local fonts = require("src.ui.fonts")

local Button = Object:extend("Button")

function Button:init(x, y, w, h, text, onClick)
    self.x = x
    self.y = y
    self.w = w
    self.h = h
    self.text = text
    self.onClick = onClick
    self.hovered = false
    self.font = fonts.get(18)
end

function Button:draw()
    local c = Config.colors

    love.graphics.setColor(self.hovered and c.button_hover or c.button)
    love.graphics.rectangle("fill", self.x, self.y, self.w, self.h, 5, 5)

    love.graphics.setColor(c.panel_border)
    love.graphics.rectangle("line", self.x, self.y, self.w, self.h, 5, 5)

    love.graphics.setFont(self.font)
    local tw = self.font:getWidth(self.text)
    local th = self.font:getHeight()
    love.graphics.setColor(self.hovered and c.accent or c.text_bright)
    love.graphics.print(self.text,
        self.x + (self.w - tw) / 2,
        self.y + (self.h - th) / 2)
end

function Button:mousemoved(x, y)
    self.hovered = x >= self.x and x <= self.x + self.w
               and y >= self.y and y <= self.y + self.h
end

function Button:mousepressed(x, y, button)
    if button == 1 and self.hovered and self.onClick then
        self.onClick()
    end
end

return Button
