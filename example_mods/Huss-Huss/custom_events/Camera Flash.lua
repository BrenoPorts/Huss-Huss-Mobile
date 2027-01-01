local function trim(s)
    return (tostring(s or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

local function parseColor(value)
    local hex = trim(value):gsub('^#', ''):gsub('^0[xX]', '')
    if #hex == 8 then hex = hex:sub(3) end
    if #hex == 6 and hex:match('^%x+$') then return hex end
    return 'FFFFFF'
end

local function field(data, key)
    local _, last = data:find('"' .. key .. '"%s*:%s*')
    if not last then return nil end
    if data:sub(last + 1, last + 1) ~= '"' then
        local raw = data:sub(last + 1):match('^[^,}]+')
        return raw and trim(raw)
    end
    local out, i = {}, last + 2
    while i <= #data do
        local char = data:sub(i, i)
        if char == '\\' then
            i = i + 1
            char = data:sub(i, i)
            if char == 'n' then char = '\n' end
        elseif char == '"' then
            break
        end
        out[#out + 1] = char
        i = i + 1
    end
    return table.concat(out)
end

local function findData(value1, value2)
    for _, value in ipairs({tostring(value1 or ''), tostring(value2 or '')}) do
        if trim(value):sub(1, 1) == '{' then return value end
    end
    return nil
end

function onEvent(name, value1, value2, strumTime)
    if name ~= 'Camera Flash' then return end

    local color, camera = tostring(value1 or ''):match('^([^,]*),?(.*)$')
    local steps = tonumber(value2)

    local data = findData(value1, value2)
    if data then
        color = field(data, 'color')
        camera = field(data, 'camera') or ''
        steps = tonumber(field(data, 'duration') or field(data, 'steps'))
    end

    camera = trim(camera):lower()
    if camera == 'camgame' or camera == 'game' then
        camera = 'camGame'
    elseif camera == 'camother' or camera == 'other' then
        camera = 'camOther'
    else
        camera = 'camHUD'
    end

    steps = steps or 4
    if steps <= 0 then steps = 4 end

    cameraFlash(camera, parseColor(color), steps * stepCrochet / 1000, true)
end
