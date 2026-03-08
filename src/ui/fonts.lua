local FONT_PATH = "assets/font.ttf"
local cache = {}

local fonts = {}

function fonts.get(size)
    if not cache[size] then
        cache[size] = love.graphics.newFont(FONT_PATH, size)
    end
    return cache[size]
end

return fonts
