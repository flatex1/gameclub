local State = require("src.core.State")
local Config = require("src.data.config")
local fonts = require("src.ui.fonts")

local ShopState = State:extend("ShopState")

function ShopState:init(game)
    State.init(self, game)
    self.titleFont  = fonts.get(28)
    self.itemFont   = fonts.get(16)
    self.smallFont  = fonts.get(12)
    self.btnFont    = fonts.get(20)
end

function ShopState:enter(params)
    params = params or {}
    self.slotId         = params.slotId
    self.day            = params.day or 1
    self.economyManager = params.economyManager
    self.upgradeManager = params.upgradeManager
    self.context        = params.context or {}
    self.hoveredItem    = nil
    self.hoveredNext    = false
    self.message        = nil
    self.messageTimer   = 0
end

function ShopState:update(dt)
    if self.messageTimer > 0 then
        self.messageTimer = self.messageTimer - dt
        if self.messageTimer <= 0 then self.message = nil end
    end
end

function ShopState:draw()
    local W = Config.window.width
    local H = Config.window.height
    local c = Config.colors

    love.graphics.setBackgroundColor(c.background)

    -- title
    love.graphics.setFont(self.titleFont)
    love.graphics.setColor(c.accent)
    local title = "Магазин апгрейдов"
    love.graphics.print(title, (W - self.titleFont:getWidth(title)) / 2, 25)

    -- stats bar
    love.graphics.setFont(self.itemFont)
    love.graphics.setColor(c.text_warning)
    love.graphics.print("Баланс: $" .. self.economyManager.money, 30, 70)
    love.graphics.setColor(c.text_info)
    love.graphics.print("День " .. self.day .. " завершён", W - 220, 70)

    love.graphics.setColor(c.panel_border)
    love.graphics.line(30, 95, W - 30, 95)

    -- upgrades list
    local available = self.upgradeManager:getAvailable()
    local itemH = 56
    local itemW = W - 60
    local startY = 105

    for i, u in ipairs(available) do
        local y = startY + (i - 1) * (itemH + 6)
        u._drawY = y
        local hovered = self.hoveredItem == i
        local afford = self.economyManager.money >= u.cost

        love.graphics.setColor(hovered and c.button_hover or c.button)
        love.graphics.rectangle("fill", 30, y, itemW, itemH, 5, 5)

        love.graphics.setColor(c.panel_border)
        love.graphics.rectangle("line", 30, y, itemW, itemH, 5, 5)

        love.graphics.setFont(self.itemFont)
        love.graphics.setColor(afford and c.text_bright or c.pc_offline)
        love.graphics.print(u.name, 45, y + 6)

        love.graphics.setFont(self.smallFont)
        love.graphics.setColor(c.text)
        love.graphics.print(u.description, 45, y + 28)

        -- category badge
        love.graphics.setColor(c.text[1], c.text[2], c.text[3], 0.4)
        love.graphics.print("[" .. u.category .. "]", 45, y + 42)

        love.graphics.setFont(self.itemFont)
        love.graphics.setColor(afford and c.text_system or c.text_alert)
        local costText = "$" .. u.cost
        love.graphics.print(costText,
            30 + itemW - self.itemFont:getWidth(costText) - 15,
            y + (itemH - self.itemFont:getHeight()) / 2)
    end

    if #available == 0 then
        love.graphics.setFont(self.itemFont)
        love.graphics.setColor(c.text_info)
        love.graphics.print("Все апгрейды куплены!",
            (W - self.itemFont:getWidth("Все апгрейды куплены!")) / 2,
            startY + 40)
    end

    -- message
    if self.message then
        love.graphics.setFont(self.itemFont)
        love.graphics.setColor(self.message.color)
        love.graphics.print(self.message.text,
            (W - self.itemFont:getWidth(self.message.text)) / 2, H - 110)
    end

    -- next day button
    local bw, bh = 260, 50
    local bx = (W - bw) / 2
    local by = H - 65
    self._nextBtn = {x = bx, y = by, w = bw, h = bh}

    love.graphics.setColor(self.hoveredNext and c.button_hover or c.button)
    love.graphics.rectangle("fill", bx, by, bw, bh, 6, 6)
    love.graphics.setColor(c.panel_border)
    love.graphics.rectangle("line", bx, by, bw, bh, 6, 6)

    love.graphics.setFont(self.btnFont)
    local nt = "Следующий день →"
    love.graphics.setColor(self.hoveredNext and c.accent or c.text_bright)
    love.graphics.print(nt,
        bx + (bw - self.btnFont:getWidth(nt)) / 2,
        by + (bh - self.btnFont:getHeight()) / 2)
end

function ShopState:mousemoved(x, y)
    self.hoveredItem = nil
    self.hoveredNext = false

    local available = self.upgradeManager:getAvailable()
    for i, u in ipairs(available) do
        if u._drawY and y >= u._drawY and y <= u._drawY + 56
                     and x >= 30 and x <= Config.window.width - 30 then
            self.hoveredItem = i
            break
        end
    end

    if self._nextBtn then
        local b = self._nextBtn
        self.hoveredNext = x >= b.x and x <= b.x + b.w
                       and y >= b.y and y <= b.y + b.h
    end
end

function ShopState:mousepressed(x, y, button)
    if button ~= 1 then return end

    if self.hoveredItem then
        local available = self.upgradeManager:getAvailable()
        local u = available[self.hoveredItem]
        if u then
            local ok, err = self.upgradeManager:purchase(u.id, self.context)
            if ok then
                self.message = {
                    text = u.name .. " — приобретён!",
                    color = Config.colors.text_system,
                }
                -- show synergy messages
                if self.context.synergyMessages then
                    for _, sm in ipairs(self.context.synergyMessages) do
                        self.message = {
                            text = "СИНЕРГИЯ: " .. sm.name .. " — " .. sm.desc,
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
            self.messageTimer = 2.5
        end
    end

    if self.hoveredNext then
        self:goNextDay()
    end
end

function ShopState:keypressed(key)
    if key == "return" then
        self:goNextDay()
    elseif key == "escape" then
        self.game:changeState("menu")
    end
end

function ShopState:goNextDay()
    self.game:changeState("play", {
        slotId         = self.slotId,
        day            = self.day + 1,
        economyManager = self.economyManager,
        upgradeManager = self.upgradeManager,
        context        = self.context,
        clubName       = self.context.clubName,
    })
end

return ShopState
