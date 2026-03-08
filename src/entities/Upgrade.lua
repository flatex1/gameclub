local Object = require("lib.class")

local Upgrade = Object:extend("Upgrade")

function Upgrade:init(data)
    self.id          = data.id
    self.name        = data.name
    self.description = data.description
    self.cost        = data.cost
    self.category    = data.category
    self.effect      = data.effect
    self.synergies   = data.synergies or {}
    self.purchased   = false
end

function Upgrade:apply(context)
    if self.effect then
        self.effect(context)
    end
    self.purchased = true
end

return Upgrade
