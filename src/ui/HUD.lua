local Object = require("lib.class")
local Config = require("src.data.config")
local fonts = require("src.ui.fonts")

local HUD = Object:extend("HUD")

function HUD:init(x, y, w, h)
    self.x = x
    self.y = y
    self.w = w
    self.h = h
    self.font = fonts.get(16)

    self.day = 1
    self.time = "09:00"
    self.money = 0
    self.reputation = 50
end

function HUD:setData(data)
    self.day        = data.day        or self.day
    self.time       = data.time       or self.time
    self.money      = data.money      or self.money
    self.reputation = data.reputation or self.reputation
end

function HUD:draw()
    local c = Config.colors

    love.graphics.setColor(c.hud_bg)
    love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)

    love.graphics.setColor(c.panel_border)
    love.graphics.line(self.x, self.y + self.h, self.x + self.w, self.y + self.h)

    love.graphics.setFont(self.font)
    local ty = self.y + (self.h - self.font:getHeight()) / 2
    local sec = self.w / 4

    love.graphics.setColor(c.text_bright)
    love.graphics.print("День " .. self.day, self.x + 20, ty)

    love.graphics.setColor(c.accent)
    love.graphics.print(self.time, self.x + sec + 20, ty)

    love.graphics.setColor(c.text_warning)
    love.graphics.print("$" .. self.money, self.x + sec * 2 + 20, ty)

    local repColor = self.reputation > 30 and c.text_system or c.text_alert
    love.graphics.setColor(repColor)
    love.graphics.print("Rep: " .. self.reputation, self.x + sec * 3 + 20, ty)
end

return HUD
