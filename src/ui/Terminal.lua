local Object = require("lib.class")
local Config = require("src.data.config")
local fonts = require("src.ui.fonts")

local Terminal = Object:extend("Terminal")

function Terminal:init(x, y, w, h)
    self.x = x
    self.y = y
    self.w = w
    self.h = h
    self.font = fonts.get(14)
    self.lineHeight = self.font:getHeight() + 2
    self.padding = 8

    self.lines = {}
    self.inputBuffer = ""
    self.cursorBlink = 0
    self.cursorVisible = true

    self.commandHistory = {}
    self.historyIndex = 0

    self.scrollOffset = 0
    self.maxVisibleLines = math.floor(
        (self.h - self.padding * 2 - self.lineHeight - 6) / self.lineHeight
    )

    self.onCommand = nil

    self:addLine("NetAdmin Terminal v1.0", Config.colors.text_system)
    self:addLine("Введите 'help' для списка команд", Config.colors.text_info)
    self:addLine("", Config.colors.text)
end

function Terminal:clear()
    self.lines = {}
    self.inputBuffer = ""
    self.commandHistory = {}
    self.historyIndex = 0
    self.scrollOffset = 0
    self:addLine("NetAdmin Terminal v1.0", Config.colors.text_system)
    self:addLine("Введите 'help' для списка команд", Config.colors.text_info)
    self:addLine("", Config.colors.text)
end

function Terminal:clearLog()
    self.lines = {}
    self.scrollOffset = 0
end

function Terminal:addLine(text, color)
    table.insert(self.lines, {
        text = text,
        color = color or Config.colors.text,
    })
    local total = #self.lines
    if total > self.maxVisibleLines then
        self.scrollOffset = total - self.maxVisibleLines
    end
end

function Terminal:processInput()
    local cmd = self.inputBuffer
    if cmd == "" then return end

    self:addLine("> " .. cmd, Config.colors.text_bright)
    table.insert(self.commandHistory, cmd)
    self.historyIndex = #self.commandHistory + 1
    self.inputBuffer = ""

    if self.onCommand then
        self.onCommand(cmd)
    end
end

function Terminal:update(dt)
    self.cursorBlink = self.cursorBlink + dt
    if self.cursorBlink >= 0.5 then
        self.cursorBlink = self.cursorBlink - 0.5
        self.cursorVisible = not self.cursorVisible
    end
end

function Terminal:draw()
    local c = Config.colors

    love.graphics.setColor(c.terminal_bg)
    love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)

    love.graphics.setColor(c.panel_border)
    love.graphics.rectangle("line", self.x, self.y, self.w, self.h)

    love.graphics.setFont(self.font)
    love.graphics.setScissor(self.x + 1, self.y + 1, self.w - 2, self.h - 2)

    local startLine = self.scrollOffset + 1
    local endLine = math.min(#self.lines, startLine + self.maxVisibleLines - 1)

    for i = startLine, endLine do
        local line = self.lines[i]
        local dy = self.y + self.padding + (i - startLine) * self.lineHeight
        love.graphics.setColor(line.color)
        love.graphics.print(line.text, self.x + self.padding, dy)
    end

    -- input area
    local inputY = self.y + self.h - self.lineHeight - self.padding

    love.graphics.setColor(c.panel_border)
    love.graphics.line(
        self.x + self.padding, inputY - 4,
        self.x + self.w - self.padding, inputY - 4
    )

    love.graphics.setColor(c.accent)
    love.graphics.print("> ", self.x + self.padding, inputY)

    local promptW = self.font:getWidth("> ")
    love.graphics.setColor(c.text_bright)
    love.graphics.print(self.inputBuffer, self.x + self.padding + promptW, inputY)

    if self.cursorVisible then
        local cx = self.x + self.padding + promptW + self.font:getWidth(self.inputBuffer)
        love.graphics.setColor(c.accent)
        love.graphics.rectangle("fill", cx, inputY, 2, self.font:getHeight())
    end

    love.graphics.setScissor()
end

function Terminal:keypressed(key)
    if key == "return" then
        self:processInput()
    elseif key == "backspace" then
        self.inputBuffer = self.inputBuffer:sub(1, -2)
    elseif key == "up" then
        if self.historyIndex > 1 then
            self.historyIndex = self.historyIndex - 1
            self.inputBuffer = self.commandHistory[self.historyIndex] or ""
        end
    elseif key == "down" then
        if self.historyIndex <= #self.commandHistory then
            self.historyIndex = self.historyIndex + 1
            self.inputBuffer = self.commandHistory[self.historyIndex] or ""
        end
    end
    self.cursorVisible = true
    self.cursorBlink = 0
end

function Terminal:textinput(text)
    self.inputBuffer = self.inputBuffer .. text
    self.cursorVisible = true
    self.cursorBlink = 0
end

function Terminal:scroll(direction)
    self.scrollOffset = self.scrollOffset + direction
    self.scrollOffset = math.max(0,
        math.min(self.scrollOffset, math.max(0, #self.lines - self.maxVisibleLines))
    )
end

return Terminal
