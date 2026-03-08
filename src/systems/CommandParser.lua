local Object = require("lib.class")

local CommandParser = Object:extend("CommandParser")

function CommandParser:init()
end

function CommandParser:parse(input)
    local parts = {}
    for word in input:gmatch("%S+") do
        table.insert(parts, word:lower())
    end
    if #parts == 0 then return nil end

    local command = parts[1]
    local args = {}

    for i = 2, #parts do
        local arg = parts[i]
        local pcNum = arg:match("^pc(%d+)$")
        if pcNum then
            args.pcId = tonumber(pcNum)
        else
            table.insert(args, arg)
            if not args.target then
                args.target = arg
            end
        end
    end

    return {
        command = command,
        args = args,
        raw = input,
    }
end

return CommandParser
