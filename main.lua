if arg[2] == "debug" then
    require("lldebugger").start()
end

local Game = require("src.core.Game")
local MenuState = require("src.states.MenuState")
local PlayState = require("src.states.PlayState")
local ShopState = require("src.states.ShopState")
local GameOverState = require("src.states.GameOverState")

local game

function love.load()
    love.graphics.setDefaultFilter("linear", "linear")
    math.randomseed(os.time())

    game = Game()
    game:addState("menu", MenuState(game))
    game:addState("play", PlayState(game))
    game:addState("shop", ShopState(game))
    game:addState("gameover", GameOverState(game))
    game:changeState("menu")
end

function love.update(dt)
    game:update(dt)
end

function love.draw()
    game:draw()
end

function love.keypressed(key)
    game:keypressed(key)
end

function love.textinput(text)
    game:textinput(text)
end

function love.mousepressed(x, y, button)
    game:mousepressed(x, y, button)
end

function love.mousereleased(x, y, button)
    game:mousereleased(x, y, button)
end

function love.mousemoved(x, y)
    game:mousemoved(x, y)
end

function love.wheelmoved(x, y)
    game:wheelmoved(x, y)
end
