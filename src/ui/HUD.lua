local Object = require("lib.class")
local Config = require("src.data.config")
local fonts = require("src.ui.fonts")

local HUD = Object:extend("HUD")

function HUD:init(x, y, w, h)
    self.x = x
    self.y = y
    self.w = w
    self.h = h
    self.font = fonts.get(14)
    self.btnFont = fonts.get(12)

    self.day = 1
    self.time = "09:00"
    self.money = 0
    self.reputation = 50
    self.clubName = ""

    self.onSave = nil
    self.onShop = nil
    self.hoveredBtn = nil
    self.shopOpen = false
    self.saveFlash = 0

    local bw, bh = 80, 26
    local gap = 8
    local by = y + (h - bh) / 2
    self.buttons = {
        {id = "save", text = "F5 Сохр.", x = w - bw * 2 - gap * 2, y = by, w = bw, h = bh},
        {id = "shop", text = "Tab Маг.", x = w - bw - gap,          y = by, w = bw, h = bh},
    }
end

function HUD:setData(data)
    self.day        = data.day        or self.day
    self.time       = data.time       or self.time
    self.money      = data.money      or self.money
    self.reputation = data.reputation or self.reputation
    self.clubName   = data.clubName   or self.clubName
end

function HUD:update(dt)
    if self.saveFlash > 0 then
        self.saveFlash = self.saveFlash - dt
    end
end

function HUD:draw()
    local c = Config.colors

    love.graphics.setColor(c.hud_bg)
    love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)

    love.graphics.setColor(c.panel_border)
    love.graphics.line(self.x, self.y + self.h, self.x + self.w, self.y + self.h)

    love.graphics.setFont(self.font)
    local ty = self.y + (self.h - self.font:getHeight()) / 2
    local px = self.x + 15

    if #self.clubName > 0 then
        love.graphics.setColor(c.text_bright)
        local cn = #self.clubName > 25 and (self.clubName:sub(1, 22) .. "...") or self.clubName
        love.graphics.print(cn .. "  |  ", px, ty)
        px = px + self.font:getWidth(cn .. "  |  ")
    end

    love.graphics.setColor(c.text_bright)
    local dayStr = "День " .. self.day
    love.graphics.print(dayStr, px, ty)
    px = px + self.font:getWidth(dayStr) + 20

    love.graphics.setColor(c.accent)
    love.graphics.print(self.time, px, ty)
    px = px + self.font:getWidth(self.time) + 20

    love.graphics.setColor(c.text_warning)
    love.graphics.print("$" .. self.money, px, ty)
    px = px + self.font:getWidth("$" .. self.money) + 20

    local repColor = self.reputation > 30 and c.text_system or c.text_alert
    love.graphics.setColor(repColor)
    love.graphics.print("Rep: " .. self.reputation, px, ty)

    love.graphics.setFont(self.btnFont)
    for _, btn in ipairs(self.buttons) do
        local hovered = self.hoveredBtn == btn.id
        local active = btn.id == "shop" and self.shopOpen
        local flashing = btn.id == "save" and self.saveFlash > 0

        if flashing then
            love.graphics.setColor(c.text_system[1], c.text_system[2], c.text_system[3], 0.4)
        elseif active then
            love.graphics.setColor(c.accent[1], c.accent[2], c.accent[3], 0.3)
        elseif hovered then
            love.graphics.setColor(c.button_hover)
        else
            love.graphics.setColor(c.button)
        end
        love.graphics.rectangle("fill", btn.x, btn.y, btn.w, btn.h, 4, 4)

        love.graphics.setColor(c.panel_border)
        love.graphics.rectangle("line", btn.x, btn.y, btn.w, btn.h, 4, 4)

        local txtColor = flashing and c.text_system or (hovered and c.accent or c.text)
        love.graphics.setColor(txtColor)
        local tw = self.btnFont:getWidth(btn.text)
        love.graphics.print(btn.text,
            btn.x + (btn.w - tw) / 2,
            btn.y + (btn.h - self.btnFont:getHeight()) / 2)
    end
end

function HUD:mousemoved(x, y)
    self.hoveredBtn = nil
    for _, btn in ipairs(self.buttons) do
        if x >= btn.x and x <= btn.x + btn.w
           and y >= btn.y and y <= btn.y + btn.h then
            self.hoveredBtn = btn.id
            break
        end
    end
end

function HUD:mousepressed(x, y, button)
    if button ~= 1 then return end
    for _, btn in ipairs(self.buttons) do
        if x >= btn.x and x <= btn.x + btn.w
           and y >= btn.y and y <= btn.y + btn.h then
            if btn.id == "save" and self.onSave then
                self.onSave()
            elseif btn.id == "shop" and self.onShop then
                self.onShop()
            end
        end
    end
end

function HUD:flashSave()
    self.saveFlash = 1.5
end

return HUD
