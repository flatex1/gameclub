local Object = require("lib.class")

local CommandRegistry = Object:extend("CommandRegistry")

function CommandRegistry:init()
    self.commands = {}
end

function CommandRegistry:register(name, data)
    self.commands[name] = data
end

function CommandRegistry:execute(parsed, context)
    if not parsed then return false, "Пустая команда" end

    local cmd = self.commands[parsed.command]
    if not cmd then
        return false, "Неизвестная команда: '" .. parsed.command
            .. "'. Введите 'help' для списка команд."
    end

    return cmd.execute(parsed.args, context)
end

function CommandRegistry:getHelp()
    local lines = {}
    for name, cmd in pairs(self.commands) do
        table.insert(lines, {name = name, help = cmd.help or name})
    end
    table.sort(lines, function(a, b) return a.name < b.name end)
    return lines
end

return CommandRegistry
