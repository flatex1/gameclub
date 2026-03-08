local Object = require("lib.class")

local SaveManager = Object:extend("SaveManager")

local INDEX_FILE = "saves_index.dat"

local function slotFile(slotId)
    return "slot_" .. slotId .. ".dat"
end

function SaveManager:init()
end

function SaveManager:getSaves()
    local index = self:_loadIndex()
    return index or {}
end

function SaveManager:createSave(name)
    local index = self:_loadIndex() or {}
    local id = tostring(os.time()) .. "_" .. math.random(1000, 9999)
    local meta = {
        id        = id,
        name      = name,
        day       = 1,
        money     = 0,
        reputation = 50,
        timestamp = os.date("%Y-%m-%d %H:%M"),
    }
    table.insert(index, meta)
    self:_saveIndex(index)
    return id
end

function SaveManager:saveToSlot(slotId, data)
    local index = self:_loadIndex() or {}
    for _, meta in ipairs(index) do
        if meta.id == slotId then
            meta.day       = data.day       or meta.day
            meta.money     = data.money     or meta.money
            meta.reputation = data.reputation or meta.reputation
            meta.timestamp = os.date("%Y-%m-%d %H:%M")
            break
        end
    end
    self:_saveIndex(index)
    love.filesystem.write(slotFile(slotId), self:serialize(data))
end

function SaveManager:loadFromSlot(slotId)
    local fname = slotFile(slotId)
    if not love.filesystem.getInfo(fname) then return nil end
    local content = love.filesystem.read(fname)
    if not content then return nil end
    local fn = loadstring("return " .. content)
    if fn then
        local ok, data = pcall(fn)
        if ok then return data end
    end
    return nil
end

function SaveManager:deleteSlot(slotId)
    local index = self:_loadIndex() or {}
    for i, meta in ipairs(index) do
        if meta.id == slotId then
            table.remove(index, i)
            break
        end
    end
    self:_saveIndex(index)
    love.filesystem.remove(slotFile(slotId))
end

function SaveManager:hasSaves()
    local index = self:_loadIndex()
    return index and #index > 0
end

function SaveManager:getSlotName(slotId)
    local index = self:_loadIndex()
    if not index then return "ПК-клуб" end
    for _, meta in ipairs(index) do
        if meta.id == slotId then
            return meta.name or "ПК-клуб"
        end
    end
    return "ПК-клуб"
end

-- backward compat
function SaveManager:deleteSave()
    love.filesystem.remove("save.dat")
end

-- ── index persistence ──

function SaveManager:_loadIndex()
    if not love.filesystem.getInfo(INDEX_FILE) then return nil end
    local content = love.filesystem.read(INDEX_FILE)
    if not content then return nil end
    local fn = loadstring("return " .. content)
    if fn then
        local ok, data = pcall(fn)
        if ok then return data end
    end
    return nil
end

function SaveManager:_saveIndex(index)
    love.filesystem.write(INDEX_FILE, self:serialize(index))
end

-- ── serialization ──

function SaveManager:serialize(val, indent)
    indent = indent or 0
    local t = type(val)
    if t == "number" then
        return tostring(val)
    elseif t == "string" then
        return string.format("%q", val)
    elseif t == "boolean" then
        return tostring(val)
    elseif t == "table" then
        local parts = {}
        local sp = string.rep("  ", indent + 1)
        local cl = string.rep("  ", indent)
        local n = #val
        for i = 1, n do
            table.insert(parts, sp .. self:serialize(val[i], indent + 1))
        end
        for k, v in pairs(val) do
            if type(k) == "number" and k >= 1 and k <= n then
                -- already serialized in array part
            else
                local key
                if type(k) == "string" and k:match("^[%a_][%w_]*$") then
                    key = k
                else
                    key = "[" .. self:serialize(k) .. "]"
                end
                table.insert(parts,
                    sp .. key .. " = " .. self:serialize(v, indent + 1))
            end
        end
        if #parts == 0 then return "{}" end
        return "{\n" .. table.concat(parts, ",\n") .. "\n" .. cl .. "}"
    end
    return "nil"
end

return SaveManager
