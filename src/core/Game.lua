local Object = require("lib.class")
local EventBus = require("src.core.EventBus")

local Game = Object:extend("Game")

function Game:init()
    self.states = {}
    self.currentState = nil
    self.currentStateName = nil
    self.eventBus = EventBus()
end

function Game:addState(name, state)
    self.states[name] = state
end

function Game:changeState(name, params)
    if self.currentState and self.currentState.exit then
        self.currentState:exit()
    end
    self.currentState = self.states[name]
    self.currentStateName = name
    if self.currentState and self.currentState.enter then
        self.currentState:enter(params)
    end
end

function Game:update(dt)
    if self.currentState then self.currentState:update(dt) end
end

function Game:draw()
    if self.currentState then self.currentState:draw() end
end

function Game:keypressed(key)
    if self.currentState and self.currentState.keypressed then
        self.currentState:keypressed(key)
    end
end

function Game:textinput(text)
    if self.currentState and self.currentState.textinput then
        self.currentState:textinput(text)
    end
end

function Game:mousepressed(x, y, button)
    if self.currentState and self.currentState.mousepressed then
        self.currentState:mousepressed(x, y, button)
    end
end

function Game:mousereleased(x, y, button)
    if self.currentState and self.currentState.mousereleased then
        self.currentState:mousereleased(x, y, button)
    end
end

function Game:mousemoved(x, y)
    if self.currentState and self.currentState.mousemoved then
        self.currentState:mousemoved(x, y)
    end
end

function Game:wheelmoved(x, y)
    if self.currentState and self.currentState.wheelmoved then
        self.currentState:wheelmoved(x, y)
    end
end

return Game
