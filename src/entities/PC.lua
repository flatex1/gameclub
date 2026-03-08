local Object = require("lib.class")

local PC = Object:extend("PC")

PC.STATUS = {
    IDLE     = "idle",
    OCCUPIED = "occupied",
    ERROR    = "error",
    OFFLINE  = "offline",
}

function PC:init(id)
    self.id = id
    self.status = PC.STATUS.IDLE
    self.client = nil
    self.specs = {ram = 1, cpu = 1, net = 1}
    self.problems = {}
    self.scanResult = nil
end

function PC:assignClient(client)
    self.client = client
    self.status = PC.STATUS.OCCUPIED
end

function PC:removeClient()
    self.client = nil
    if #self.problems == 0 then
        self.status = PC.STATUS.IDLE
    end
end

function PC:addProblem(problem)
    table.insert(self.problems, problem)
    self.status = PC.STATUS.ERROR
end

function PC:removeProblem(problemType)
    for i = #self.problems, 1, -1 do
        if self.problems[i] == problemType then
            table.remove(self.problems, i)
            break
        end
    end
    if #self.problems == 0 then
        self.status = self.client and PC.STATUS.OCCUPIED or PC.STATUS.IDLE
    end
end

function PC:hasProblem(problemType)
    for _, p in ipairs(self.problems) do
        if p == problemType then return true end
    end
    return false
end

function PC:reboot()
    self:removeProblem("freeze")
    self.scanResult = nil
    if #self.problems == 0 then
        self.status = self.client and PC.STATUS.OCCUPIED or PC.STATUS.IDLE
    end
end

function PC:getStatusText()
    if self.status == PC.STATUS.IDLE then return "Свободен"
    elseif self.status == PC.STATUS.OCCUPIED then return "Занят"
    elseif self.status == PC.STATUS.ERROR then return "Ошибка"
    elseif self.status == PC.STATUS.OFFLINE then return "Выкл"
    else return "???" end
end

return PC
