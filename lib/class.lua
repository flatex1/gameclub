local Object = {}
Object.__index = Object
Object.className = "Object"

function Object:extend(name)
    local cls = {}
    cls.__index = cls
    cls.className = name or "Unknown"
    cls.super = self
    setmetatable(cls, {
        __index = self,
        __call = function(c, ...)
            return c:new(...)
        end
    })
    return cls
end

function Object:new(...)
    local instance = setmetatable({}, self)
    instance.class = self
    instance:init(...)
    return instance
end

function Object:init()
end

function Object:is(T)
    local cls = self.class or self
    while cls do
        if cls == T then return true end
        cls = cls.super
    end
    return false
end

setmetatable(Object, {
    __call = function(c, ...)
        return c:new(...)
    end
})

return Object
