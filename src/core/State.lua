local Object = require("lib.class")

local State = Object:extend("State")

function State:init(game)
    self.game = game
end

function State:enter(params) end
function State:exit() end
function State:update(dt) end
function State:draw() end
function State:keypressed(key) end
function State:textinput(text) end
function State:mousepressed(x, y, button) end
function State:mousereleased(x, y, button) end
function State:mousemoved(x, y) end
function State:wheelmoved(x, y) end

return State
