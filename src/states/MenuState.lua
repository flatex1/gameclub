local State = require("src.core.State")
local Config = require("src.data.config")
local SaveManager = require("src.core.SaveManager")
local fonts = require("src.ui.fonts")

local MenuState = State:extend("MenuState")

function MenuState:init(game)
    State.init(self, game)
    self.saveManager = SaveManager()

    self.titleFont   = fonts.get(48)
    self.subFont     = fonts.get(16)
    self.btnFont     = fonts.get(20)
    self.slotFont    = fonts.get(15)
    self.smallFont   = fonts.get(12)
    self.inputFont   = fonts.get(22)
    self.versionFont = fonts.get(12)

    self.screen = "main"
    self.animT = 0

    self.hoveredButton = nil
    self.saves = {}
    self.hoveredSlot = nil
    self.hoveredDelete = nil
    self.hoveredBack = false
    self.scrollOffset = 0

    self.nameInput = ""
    self.nameCursorBlink = 0
    self.nameCursorVisible = true
    self.hoveredStart = false
    self.hoveredBackName = false
    self.nameError = nil
end

function MenuState:enter()
    self.animT = 0
    self.screen = "main"
    self.nameInput = ""
    self.nameError = nil
    self.saves = self.saveManager:getSaves()
end

function MenuState:update(dt)
    self.animT = math.min(1, self.animT + dt * 2)
    if self.screen == "name_input" then
        self.nameCursorBlink = self.nameCursorBlink + dt
        if self.nameCursorBlink >= 0.5 then
            self.nameCursorBlink = self.nameCursorBlink - 0.5
            self.nameCursorVisible = not self.nameCursorVisible
        end
    end
end

-- ── draw ──

function MenuState:draw()
    local W = Config.window.width
    local H = Config.window.height
    local c = Config.colors

    love.graphics.setBackgroundColor(c.background)

    if self.screen == "main" then
        self:drawMain(W, H, c)
    elseif self.screen == "name_input" then
        self:drawNameInput(W, H, c)
    elseif self.screen == "load" then
        self:drawLoadScreen(W, H, c)
    end

    love.graphics.setFont(self.versionFont)
    love.graphics.setColor(c.text[1], c.text[2], c.text[3], self.animT * 0.3)
    love.graphics.print("v0.2  |  LÖVE " .. love.getVersion(), 10, H - 25)
end

function MenuState:drawMain(W, H, c)
    local a = self.animT

    love.graphics.setFont(self.titleFont)
    local title = "NetAdmin"
    local tw = self.titleFont:getWidth(title)
    local ty = 70 + 50 * a
    love.graphics.setColor(c.accent[1], c.accent[2], c.accent[3], a)
    love.graphics.print(title, (W - tw) / 2, ty)

    love.graphics.setFont(self.subFont)
    local sub = "Симулятор администратора компьютерного клуба"
    local sw = self.subFont:getWidth(sub)
    love.graphics.setColor(c.text[1], c.text[2], c.text[3], a * 0.7)
    love.graphics.print(sub, (W - sw) / 2, ty + 60)

    love.graphics.setColor(c.panel_border[1], c.panel_border[2], c.panel_border[3], a * 0.5)
    love.graphics.rectangle("fill", W / 2 - 120, ty + 90, 240, 1)

    local buttons = self:_getMainButtons()
    love.graphics.setFont(self.btnFont)
    local btnW, btnH = 280, 50
    local btnX = (W - btnW) / 2
    local btnStartY = 300
    local btnGap = 15

    for i, btn in ipairs(buttons) do
        local btnY = btnStartY + (i - 1) * (btnH + btnGap)
        btn._x, btn._y, btn._w, btn._h = btnX, btnY, btnW, btnH
        local hovered = self.hoveredButton == i
        local dimmed = btn.dimmed

        love.graphics.setColor(hovered and (not dimmed) and c.button_hover or c.button)
        love.graphics.rectangle("fill", btnX, btnY, btnW, btnH, 6, 6)
        love.graphics.setColor(c.panel_border)
        love.graphics.rectangle("line", btnX, btnY, btnW, btnH, 6, 6)

        local txtW = self.btnFont:getWidth(btn.text)
        local txtH = self.btnFont:getHeight()
        if dimmed then
            love.graphics.setColor(c.text[1], c.text[2], c.text[3], 0.3)
        else
            love.graphics.setColor(hovered and c.accent or c.text_bright)
        end
        love.graphics.print(btn.text, btnX + (btnW - txtW) / 2, btnY + (btnH - txtH) / 2)
    end
end

function MenuState:drawNameInput(W, H, c)
    love.graphics.setFont(self.btnFont)
    local header = "Новый ПК-клуб"
    love.graphics.setColor(c.accent)
    love.graphics.print(header, (W - self.btnFont:getWidth(header)) / 2, 100)

    love.graphics.setFont(self.subFont)
    love.graphics.setColor(c.text)
    local hint = "Введите название ПК-клуба:"
    love.graphics.print(hint, (W - self.subFont:getWidth(hint)) / 2, 160)

    local fieldW, fieldH = 400, 44
    local fieldX = (W - fieldW) / 2
    local fieldY = 200

    love.graphics.setColor(c.terminal_bg)
    love.graphics.rectangle("fill", fieldX, fieldY, fieldW, fieldH, 5, 5)
    love.graphics.setColor(c.accent[1], c.accent[2], c.accent[3], 0.6)
    love.graphics.rectangle("line", fieldX, fieldY, fieldW, fieldH, 5, 5)

    love.graphics.setFont(self.inputFont)
    love.graphics.setColor(c.text_bright)
    local textY = fieldY + (fieldH - self.inputFont:getHeight()) / 2
    love.graphics.print(self.nameInput, fieldX + 12, textY)

    if self.nameCursorVisible then
        local cx = fieldX + 12 + self.inputFont:getWidth(self.nameInput)
        love.graphics.setColor(c.accent)
        love.graphics.rectangle("fill", cx, textY, 2, self.inputFont:getHeight())
    end

    if self.nameError then
        love.graphics.setFont(self.smallFont)
        love.graphics.setColor(c.text_alert)
        love.graphics.print(self.nameError, (W - self.smallFont:getWidth(self.nameError)) / 2, fieldY + fieldH + 10)
    end

    local bw, bh = 180, 45
    local gap = 20
    local totalBW = bw * 2 + gap
    local bx1 = (W - totalBW) / 2
    local bx2 = bx1 + bw + gap
    local by = 300

    self._startBtn = {x = bx1, y = by, w = bw, h = bh}
    self._backNameBtn = {x = bx2, y = by, w = bw, h = bh}

    love.graphics.setFont(self.btnFont)

    love.graphics.setColor(self.hoveredStart and c.button_hover or c.button)
    love.graphics.rectangle("fill", bx1, by, bw, bh, 6, 6)
    love.graphics.setColor(c.panel_border)
    love.graphics.rectangle("line", bx1, by, bw, bh, 6, 6)
    local st = "Начать"
    love.graphics.setColor(self.hoveredStart and c.accent or c.text_bright)
    love.graphics.print(st, bx1 + (bw - self.btnFont:getWidth(st)) / 2, by + (bh - self.btnFont:getHeight()) / 2)

    love.graphics.setColor(self.hoveredBackName and c.button_hover or c.button)
    love.graphics.rectangle("fill", bx2, by, bw, bh, 6, 6)
    love.graphics.setColor(c.panel_border)
    love.graphics.rectangle("line", bx2, by, bw, bh, 6, 6)
    local bk = "Назад"
    love.graphics.setColor(self.hoveredBackName and c.accent or c.text_bright)
    love.graphics.print(bk, bx2 + (bw - self.btnFont:getWidth(bk)) / 2, by + (bh - self.btnFont:getHeight()) / 2)
end

function MenuState:drawLoadScreen(W, H, c)
    love.graphics.setFont(self.btnFont)
    local header = "Загрузить ПК-клуб"
    love.graphics.setColor(c.accent)
    love.graphics.print(header, (W - self.btnFont:getWidth(header)) / 2, 30)

    love.graphics.setColor(c.panel_border)
    love.graphics.line(30, 65, W - 30, 65)

    local slotH = 72
    local slotW = W - 80
    local startY = 78
    local gap = 8
    local maxVisible = math.floor((H - startY - 80) / (slotH + gap))

    self._slotAreas = {}

    if #self.saves == 0 then
        love.graphics.setFont(self.slotFont)
        love.graphics.setColor(c.text[1], c.text[2], c.text[3], 0.5)
        local empty = "Нет сохранённых клубов"
        love.graphics.print(empty, (W - self.slotFont:getWidth(empty)) / 2, startY + 40)
    else
        love.graphics.setScissor(0, startY, W, H - startY - 70)

        local startIdx = self.scrollOffset + 1
        local endIdx = math.min(#self.saves, startIdx + maxVisible)

        for i = startIdx, endIdx do
            local save = self.saves[i]
            local vi = i - startIdx
            local sy = startY + vi * (slotH + gap)
            local hovered = self.hoveredSlot == i
            local delHov = self.hoveredDelete == i

            self._slotAreas[i] = {x = 40, y = sy, w = slotW, h = slotH}

            love.graphics.setColor(hovered and c.button_hover or c.button)
            love.graphics.rectangle("fill", 40, sy, slotW, slotH, 6, 6)
            love.graphics.setColor(c.panel_border)
            love.graphics.rectangle("line", 40, sy, slotW, slotH, 6, 6)

            love.graphics.setFont(self.slotFont)
            love.graphics.setColor(hovered and c.accent or c.text_bright)
            love.graphics.print(save.name, 58, sy + 8)

            love.graphics.setFont(self.smallFont)
            love.graphics.setColor(c.text_info)
            love.graphics.print("День: " .. (save.day or 1), 58, sy + 30)

            love.graphics.setColor(c.text_warning)
            love.graphics.print("$" .. (save.money or 0), 170, sy + 30)

            love.graphics.setColor(c.text)
            local rep = save.reputation or 50
            love.graphics.print("Реп: " .. rep, 270, sy + 30)

            love.graphics.setColor(c.text[1], c.text[2], c.text[3], 0.5)
            love.graphics.print(save.timestamp or "", 58, sy + 50)

            local delW, delH = 26, 26
            local delX = 40 + slotW - delW - 10
            local delY = sy + (slotH - delH) / 2
            self._slotAreas[i].delBtn = {x = delX, y = delY, w = delW, h = delH}

            love.graphics.setColor(delHov and c.text_alert or {c.text_alert[1], c.text_alert[2], c.text_alert[3], 0.4})
            love.graphics.rectangle("fill", delX, delY, delW, delH, 4, 4)
            love.graphics.setColor(c.text_bright)
            love.graphics.setFont(self.slotFont)
            local xTxt = "X"
            love.graphics.print(xTxt,
                delX + (delW - self.slotFont:getWidth(xTxt)) / 2,
                delY + (delH - self.slotFont:getHeight()) / 2)
        end

        love.graphics.setScissor()

        if #self.saves > maxVisible then
            love.graphics.setFont(self.smallFont)
            love.graphics.setColor(c.text[1], c.text[2], c.text[3], 0.4)
            local scrollHint = "Прокрутка: колесо мыши (" .. (#self.saves) .. " сохр.)"
            love.graphics.print(scrollHint, (W - self.smallFont:getWidth(scrollHint)) / 2, H - 95)
        end
    end

    local bbw, bbh = 200, 45
    local bbx = (W - bbw) / 2
    local bby = H - 60
    self._backLoadBtn = {x = bbx, y = bby, w = bbw, h = bbh}

    love.graphics.setFont(self.btnFont)
    love.graphics.setColor(self.hoveredBack and c.button_hover or c.button)
    love.graphics.rectangle("fill", bbx, bby, bbw, bbh, 6, 6)
    love.graphics.setColor(c.panel_border)
    love.graphics.rectangle("line", bbx, bby, bbw, bbh, 6, 6)

    local bt = "Назад"
    love.graphics.setColor(self.hoveredBack and c.accent or c.text_bright)
    love.graphics.print(bt, bbx + (bbw - self.btnFont:getWidth(bt)) / 2, bby + (bbh - self.btnFont:getHeight()) / 2)
end

-- ── input ──

function MenuState:mousemoved(x, y)
    if self.screen == "main" then
        self.hoveredButton = nil
        local buttons = self:_getMainButtons()
        for i, btn in ipairs(buttons) do
            if btn._x and x >= btn._x and x <= btn._x + btn._w
                      and y >= btn._y and y <= btn._y + btn._h then
                self.hoveredButton = i
                break
            end
        end

    elseif self.screen == "name_input" then
        self.hoveredStart = false
        self.hoveredBackName = false
        if self._startBtn then
            local b = self._startBtn
            self.hoveredStart = x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h
        end
        if self._backNameBtn then
            local b = self._backNameBtn
            self.hoveredBackName = x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h
        end

    elseif self.screen == "load" then
        self.hoveredSlot = nil
        self.hoveredDelete = nil
        self.hoveredBack = false

        for i, area in pairs(self._slotAreas or {}) do
            if area.delBtn then
                local db = area.delBtn
                if x >= db.x and x <= db.x + db.w and y >= db.y and y <= db.y + db.h then
                    self.hoveredDelete = i
                end
            end
            if x >= area.x and x <= area.x + area.w and y >= area.y and y <= area.y + area.h then
                if self.hoveredDelete ~= i then
                    self.hoveredSlot = i
                end
            end
        end

        if self._backLoadBtn then
            local b = self._backLoadBtn
            self.hoveredBack = x >= b.x and x <= b.x + b.w and y >= b.y and y <= b.y + b.h
        end
    end
end

function MenuState:mousepressed(x, y, button)
    if button ~= 1 then return end

    if self.screen == "main" then
        local buttons = self:_getMainButtons()
        for i, btn in ipairs(buttons) do
            if btn._x and not btn.dimmed
                and x >= btn._x and x <= btn._x + btn._w
                and y >= btn._y and y <= btn._y + btn._h then
                if btn.action == "new_game" then
                    self.screen = "name_input"
                    self.nameInput = ""
                    self.nameError = nil
                elseif btn.action == "load" then
                    self.saves = self.saveManager:getSaves()
                    self.scrollOffset = 0
                    self.screen = "load"
                elseif btn.action == "exit" then
                    love.event.quit()
                end
            end
        end

    elseif self.screen == "name_input" then
        if self.hoveredStart then
            self:_startNewGame()
        elseif self.hoveredBackName then
            self.screen = "main"
        end

    elseif self.screen == "load" then
        if self.hoveredDelete then
            local save = self.saves[self.hoveredDelete]
            if save then
                self.saveManager:deleteSlot(save.id)
                self.saves = self.saveManager:getSaves()
                self.hoveredDelete = nil
                self.hoveredSlot = nil
            end
        elseif self.hoveredSlot then
            local save = self.saves[self.hoveredSlot]
            if save then
                local data = self.saveManager:loadFromSlot(save.id)
                if data then
                    self.game:changeState("play", {
                        slotId          = save.id,
                        day             = data.day or save.day,
                        savedMoney      = data.money,
                        savedReputation = data.reputation,
                        savedUpgrades   = data.upgrades,
                        clubName        = save.name,
                    })
                else
                    self.game:changeState("play", {
                        slotId   = save.id,
                        day      = save.day or 1,
                        newGame  = true,
                        clubName = save.name,
                    })
                end
            end
        elseif self.hoveredBack then
            self.screen = "main"
        end
    end
end

function MenuState:keypressed(key)
    if self.screen == "main" then
        if key == "escape" then love.event.quit() end

    elseif self.screen == "name_input" then
        if key == "escape" then
            self.screen = "main"
        elseif key == "return" then
            self:_startNewGame()
        elseif key == "backspace" then
            if #self.nameInput > 0 then
                local byteLen = #self.nameInput
                local i = byteLen
                while i > 0 and self.nameInput:byte(i) >= 0x80
                            and self.nameInput:byte(i) < 0xC0 do
                    i = i - 1
                end
                self.nameInput = self.nameInput:sub(1, math.max(0, i - 1))
            end
            self.nameCursorVisible = true
            self.nameCursorBlink = 0
        end

    elseif self.screen == "load" then
        if key == "escape" then
            self.screen = "main"
        end
    end
end

function MenuState:textinput(text)
    if self.screen == "name_input" then
        if #self.nameInput < 90 then
            self.nameInput = self.nameInput .. text
        end
        self.nameCursorVisible = true
        self.nameCursorBlink = 0
    end
end

function MenuState:wheelmoved(x, y)
    if self.screen == "load" and #self.saves > 0 then
        if y > 0 then
            self.scrollOffset = math.max(0, self.scrollOffset - 1)
        elseif y < 0 then
            self.scrollOffset = math.min(
                math.max(0, #self.saves - 5),
                self.scrollOffset + 1
            )
        end
    end
end

-- ── helpers ──

function MenuState:_getMainButtons()
    if not self._mainButtons then
        self._mainButtons = {
            {text = "Новая игра",  action = "new_game", dimmed = false},
            {text = "Загрузить",   action = "load",     dimmed = false},
            {text = "Выход",       action = "exit",     dimmed = false},
        }
    end
    local hasSaves = self.saveManager:hasSaves()
    self._mainButtons[2].dimmed = not hasSaves
    return self._mainButtons
end

function MenuState:_startNewGame()
    local name = self.nameInput
    if name:match("^%s*$") then
        self.nameError = "Введите название ПК-клуба"
        return
    end

    local slotId = self.saveManager:createSave(name)
    self.game:changeState("play", {
        slotId   = slotId,
        day      = 1,
        newGame  = true,
        clubName = name,
    })
end

return MenuState
