local State = require("src.core.State")
local Config = require("src.data.config")
local fonts = require("src.ui.fonts")

local GameOverState = State:extend("GameOverState")

function GameOverState:init(game)
    State.init(self, game)
    self.titleFont = fonts.get(36)
    self.textFont  = fonts.get(18)
    self.btnFont   = fonts.get(20)
    self.smallFont = fonts.get(14)
end

function GameOverState:enter(params)
    params = params or {}
    self.day    = params.day or 1
    self.money  = params.money or 0
    self.reason = params.reason or "unknown"
    self.hoveredBtn = false
    self.animT = 0
end

function GameOverState:update(dt)
    self.animT = math.min(1, self.animT + dt * 2)
end

function GameOverState:draw()
    local W = Config.window.width
    local H = Config.window.height
    local c = Config.colors
    local a = self.animT

    love.graphics.setBackgroundColor(c.background)

    -- title
    love.graphics.setFont(self.titleFont)
    love.graphics.setColor(c.text_alert[1], c.text_alert[2], c.text_alert[3], a)
    local title = "ИГРА ОКОНЧЕНА"
    love.graphics.print(title,
        (W - self.titleFont:getWidth(title)) / 2, 140)

    -- reason
    love.graphics.setFont(self.textFont)
    love.graphics.setColor(c.text[1], c.text[2], c.text[3], a)
    local reason, tip = self:_getReasonText()
    love.graphics.print(reason,
        (W - self.textFont:getWidth(reason)) / 2, 210)

    -- stats
    love.graphics.setColor(c.text_info[1], c.text_info[2], c.text_info[3], a)
    local s1 = "Продержались: " .. self.day .. " дн."
    love.graphics.print(s1,
        (W - self.textFont:getWidth(s1)) / 2, 260)
    local s2 = "Заработано: $" .. self.money
    love.graphics.print(s2,
        (W - self.textFont:getWidth(s2)) / 2, 290)

    -- decorative line
    love.graphics.setColor(c.panel_border[1], c.panel_border[2], c.panel_border[3], a * 0.5)
    love.graphics.rectangle("fill", W / 2 - 100, 330, 200, 1)

    -- button
    local bw, bh = 200, 50
    local bx = (W - bw) / 2
    local by = 360
    self._btn = {x = bx, y = by, w = bw, h = bh}

    love.graphics.setColor(self.hoveredBtn and c.button_hover or c.button)
    love.graphics.rectangle("fill", bx, by, bw, bh, 6, 6)
    love.graphics.setColor(c.panel_border)
    love.graphics.rectangle("line", bx, by, bw, bh, 6, 6)

    love.graphics.setFont(self.btnFont)
    local bt = "В меню"
    love.graphics.setColor(self.hoveredBtn and c.accent or c.text_bright)
    love.graphics.print(bt,
        bx + (bw - self.btnFont:getWidth(bt)) / 2,
        by + (bh - self.btnFont:getHeight()) / 2)

    -- tip
    love.graphics.setFont(self.smallFont)
    love.graphics.setColor(c.text[1], c.text[2], c.text[3], a * 0.4)
    love.graphics.print(tip,
        (W - self.smallFont:getWidth(tip)) / 2,
        H - 50)
end

function GameOverState:_getReasonText()
    local reasons = {
        reputation   = {
            text = "Ваша репутация упала до нуля. Клиенты больше не приходят.",
            tip  = "Совет: решайте задачи вовремя, покупайте апгрейды «Реклама»",
        },
        bankruptcy   = {
            text = "Банкротство! Денег не хватило на аренду и коммунальные.",
            tip  = "Совет: копите на начало дня (расходы ~50$ + 10$ за ПК)",
        },
        all_pcs_down = {
            text = "Все ПК вышли из строя. Работать нечем.",
            tip  = "Совет: не допускайте каскадных сбоев, покупайте ИБП",
        },
        fails        = {
            text = "5 провалов подряд за день. Репутация разрушена.",
            tip  = "Совет: не откладывайте задачи, пользуйтесь help",
        },
    }
    local r = reasons[self.reason] or reasons.reputation
    return r.text, r.tip
end

function GameOverState:mousemoved(x, y)
    if self._btn then
        local b = self._btn
        self.hoveredBtn = x >= b.x and x <= b.x + b.w
                      and y >= b.y and y <= b.y + b.h
    end
end

function GameOverState:mousepressed(x, y, button)
    if button == 1 and self.hoveredBtn then
        self.game:changeState("menu")
    end
end

function GameOverState:keypressed(key)
    if key == "return" or key == "escape" then
        self.game:changeState("menu")
    end
end

return GameOverState
