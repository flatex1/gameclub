local Object = require("lib.class")
local Config = require("src.data.config")
local PCWidget = require("src.ui.PCWidget")

local ClubView = Object:extend("ClubView")

function ClubView:init(x, y, w, h, clubManager, taskManager, clubName)
    self.x = x
    self.y = y
    self.w = w
    self.h = h
    self.clubManager = clubManager
    self.taskManager = taskManager
    self.clubName = clubName or "Компьютерный клуб"
    self.widgets = {}
    local fonts = require("src.ui.fonts")
    self.labelFont = fonts.get(12)
    self:buildWidgets()
end

function ClubView:setClubManager(cm)
    self.clubManager = cm
    self:buildWidgets()
end

function ClubView:setTaskManager(tm)
    self.taskManager = tm
    self:buildWidgets()
end

function ClubView:buildWidgets()
    local cfg = Config.club
    local pw, ph = 90, 70
    local gx, gy = 20, 15
    local pcCount = math.max(cfg.pc_count, self.clubManager.pcs and #self.clubManager.pcs or cfg.pc_count)
    local totalW = cfg.cols * pw + (cfg.cols - 1) * gx
    local totalH = cfg.rows * ph + (cfg.rows - 1) * gy
    local sx = self.x + (self.w - totalW) / 2
    local sy = self.y + (self.h - totalH) / 2 + 8

    self.widgets = {}
    for i = 1, pcCount do
        local pc = self.clubManager:getPC(i)
        if pc then
            local row = math.ceil(i / cfg.cols) - 1
            local col = (i - 1) % cfg.cols
            local wx = sx + col * (pw + gx)
            local wy = sy + row * (ph + gy)
            table.insert(self.widgets, PCWidget(wx, wy, pw, ph, pc, self.taskManager))
        end
    end
end

function ClubView:update(dt)
    for _, w in ipairs(self.widgets) do w:update(dt) end
end

function ClubView:draw()
    local c = Config.colors

    love.graphics.setColor(c.club_bg)
    love.graphics.rectangle("fill", self.x, self.y, self.w, self.h)

    love.graphics.setColor(c.panel_border)
    love.graphics.line(self.x, self.y + self.h, self.x + self.w, self.y + self.h)

    love.graphics.setFont(self.labelFont)
    love.graphics.setColor(c.text[1], c.text[2], c.text[3], 0.5)
    love.graphics.print(self.clubName, self.x + 10, self.y + 5)

    for _, w in ipairs(self.widgets) do w:draw() end
end

return ClubView
