local Object = require("lib.class")
local Config = require("src.data.config")
local fonts = require("src.ui.fonts")

local ShopPanel = Object:extend("ShopPanel")

function ShopPanel:init(x, y, w, h, upgradeManager, economyManager, context)
    self.x = x
    self.y = y
    self.w = w
    self.h = h
    self.upgradeManager = upgradeManager
    self.economyManager = economyManager
    self.context = context
    self.visible = false

    self.titleFont = fonts.get(16)
    self.itemFont  = fonts.get(13)
    self.smallFont = fonts.get(11)

    self.hoveredItem = nil
    self.scrollOffset = 0
    self.message = nil
    self.messageTimer = 0
end

function ShopPanel:update(dt)
    if self.messageTimer > 0 then
        self.messageTimer = self.messageTimer - dt
        if self.messageTimer <= 0 then self.message = nil end
    end
end

function ShopPanel:draw()
    if not self.visible then return end

    local c = Config.colors

    love.graphics.setColor(0, 0, 0, 0.4)
    love.graphics.rectangle("fill", 0, 0, Config.window.width, Config.window.height)

    love.graphics.setColor(c.background[1] + 0.03, c.background[2] + 0.03, c.background[3] + 0.05)
    love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)
    love.graphics.setColor(c.accent[1], c.accent[2], c.accent[3], 0.5)
    love.graphics.rectangle("line", self.x, self.y, self.w, self.h)

    love.graphics.setFont(self.titleFont)
    love.graphics.setColor(c.accent)
    love.graphics.print("Магазин", self.x + 12, self.y + 8)

    love.graphics.setFont(self.smallFont)
    love.graphics.setColor(c.text_warning)
    love.graphics.print("$" .. self.economyManager.money, self.x + self.w - 70, self.y + 10)

    love.graphics.setColor(c.panel_border)
    love.graphics.line(self.x + 8, self.y + 32, self.x + self.w - 8, self.y + 32)

    local available = self.upgradeManager:getAvailable()
    local itemH = 52
    local startY = self.y + 38
    local visibleH = self.h - 38 - (self.message and 30 or 10)
    local maxVisible = math.floor(visibleH / (itemH + 4))

    love.graphics.setScissor(self.x, startY, self.w, visibleH)

    local startIdx = self.scrollOffset + 1
    local endIdx = math.min(#available, startIdx + maxVisible - 1)

    self._itemAreas = {}

    for vi = startIdx, endIdx do
        local u = available[vi]
        local i = vi - startIdx
        local iy = startY + i * (itemH + 4)
        local hovered = self.hoveredItem == vi
        local afford = self.economyManager.money >= u.cost

        self._itemAreas[vi] = {x = self.x + 6, y = iy, w = self.w - 12, h = itemH}

        love.graphics.setColor(hovered and c.button_hover or c.button)
        love.graphics.rectangle("fill", self.x + 6, iy, self.w - 12, itemH, 4, 4)

        love.graphics.setFont(self.itemFont)
        love.graphics.setColor(afford and c.text_bright or c.pc_offline)
        love.graphics.print(u.name, self.x + 14, iy + 4)

        love.graphics.setFont(self.smallFont)
        love.graphics.setColor(c.text)
        love.graphics.print(u.description, self.x + 14, iy + 22)

        love.graphics.setColor(afford and c.text_system or c.text_alert)
        love.graphics.setFont(self.itemFont)
        local costStr = "$" .. u.cost
        love.graphics.print(costStr,
            self.x + self.w - 14 - self.itemFont:getWidth(costStr),
            iy + 4)

        love.graphics.setFont(self.smallFont)
        love.graphics.setColor(c.text[1], c.text[2], c.text[3], 0.4)
        love.graphics.print("[" .. u.category .. "]", self.x + 14, iy + 37)
    end

    love.graphics.setScissor()

    if #available == 0 then
        love.graphics.setFont(self.itemFont)
        love.graphics.setColor(c.text_info)
        love.graphics.print("Все куплено!", self.x + 14, startY + 20)
    end

    if self.message then
        love.graphics.setFont(self.smallFont)
        love.graphics.setColor(self.message.color)
        local my = self.y + self.h - 22
        love.graphics.print(self.message.text, self.x + 14, my)
    end

    love.graphics.setFont(self.smallFont)
    love.graphics.setColor(c.text[1], c.text[2], c.text[3], 0.3)
    love.graphics.print("Tab — закрыть", self.x + self.w - 85, self.y + self.h - 18)
end

function ShopPanel:mousemoved(x, y)
    self.hoveredItem = nil
    for idx, area in pairs(self._itemAreas or {}) do
        if x >= area.x and x <= area.x + area.w
           and y >= area.y and y <= area.y + area.h then
            self.hoveredItem = idx
            break
        end
    end
end

function ShopPanel:mousepressed(x, y, button)
    if button ~= 1 or not self.visible then return end
    if x < self.x or x > self.x + self.w or y < self.y or y > self.y + self.h then
        return
    end

    if self.hoveredItem then
        local available = self.upgradeManager:getAvailable()
        local u = available[self.hoveredItem]
        if u then
            local ok, err = self.upgradeManager:purchase(u.id, self.context)
            if ok then
                self.message = {
                    text = u.name .. " — куплено!",
                    color = Config.colors.text_system,
                }
                if self.context.synergyMessages then
                    for _, sm in ipairs(self.context.synergyMessages) do
                        self.message = {
                            text = "СИНЕРГИЯ: " .. sm.name,
                            color = Config.colors.accent,
                        }
                    end
                    self.context.synergyMessages = nil
                end
            else
                self.message = {
                    text = err or "Недостаточно средств",
                    color = Config.colors.text_alert,
                }
            end
            self.messageTimer = 2
        end
    end
end

function ShopPanel:wheelmoved(x, y)
    if not self.visible then return end
    local available = self.upgradeManager:getAvailable()
    if y > 0 then
        self.scrollOffset = math.max(0, self.scrollOffset - 1)
    elseif y < 0 then
        self.scrollOffset = math.min(math.max(0, #available - 4), self.scrollOffset + 1)
    end
end

function ShopPanel:keypressed(key)
    return false
end

return ShopPanel
