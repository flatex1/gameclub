local Object = require("lib.class")

local EventBus = Object:extend("EventBus")

function EventBus:init()
    self.listeners = {}
end

function EventBus:on(event, callback, context)
    if not self.listeners[event] then
        self.listeners[event] = {}
    end
    table.insert(self.listeners[event], {
        callback = callback,
        context = context,
    })
end

function EventBus:off(event, callback)
    if not self.listeners[event] then return end
    for i = #self.listeners[event], 1, -1 do
        if self.listeners[event][i].callback == callback then
            table.remove(self.listeners[event], i)
        end
    end
end

function EventBus:emit(event, ...)
    if not self.listeners[event] then return end
    for _, listener in ipairs(self.listeners[event]) do
        if listener.context then
            listener.callback(listener.context, ...)
        else
            listener.callback(...)
        end
    end
end

function EventBus:clear()
    self.listeners = {}
end

return EventBus
