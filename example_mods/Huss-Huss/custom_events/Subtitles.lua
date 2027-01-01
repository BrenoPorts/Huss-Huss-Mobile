local function trim(s)
    return (tostring(s or ''):gsub('^%s+', ''):gsub('%s+$', ''))
end

local function isColor(value)
    local hex = trim(value):gsub('^#', ''):gsub('^0[xX]', '')
    return (#hex == 6 or #hex == 8) and hex:match('^%x+$') ~= nil
end

local function parseColor(value)
    if not isColor(value) then return 'FFFFFF' end
    local hex = trim(value):gsub('^#', ''):gsub('^0[xX]', '')
    return hex:sub(-6)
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

local created = false

local function createSubtitle()
    if created then return end
    created = true
    makeLuaText('eventSubtitle', '', screenWidth, 0, 530)
    setTextFont('eventSubtitle', 'vcr.ttf')
    setTextSize('eventSubtitle', 32)
    setTextAlignment('eventSubtitle', 'center')
    setTextBorder('eventSubtitle', 2, '000000')
    setObjectCamera('eventSubtitle', 'other')
    addLuaText('eventSubtitle')
    setProperty('eventSubtitle.visible', false)
end

function onCreatePost()
    createSubtitle()
end

function onEvent(name, value1, value2, strumTime)
    if name ~= 'Subtitles' then return end
    createSubtitle()

    local color = tostring(value1 or '')
    local text = tostring(value2 or '')
    local duration = 5
    local data = findData(value1, value2)

    if data then
        text = field(data, 'text') or ''
        color = field(data, 'color') or ''
        duration = tonumber(field(data, 'duration')) or 5
    else
        if trim(color) ~= '' and not isColor(color) and (trim(text) == '' or isColor(text)) then
            color, text = text, color
        end
        local before, after = text:match('^(.*),%s*([%d%.]+)%s*$')
        if before then
            text = before
            duration = tonumber(after) or 5
        end
    end
    if duration <= 0 then duration = 5 end

    cancelTimer('eventSubtitleHide')
    setTextString('eventSubtitle', text)
    setTextColor('eventSubtitle', parseColor(color))
    setProperty('eventSubtitle.alpha', 1)
    setProperty('eventSubtitle.visible', text ~= '')

    if text ~= '' then
        runTimer('eventSubtitleHide', duration)
    end
end

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'eventSubtitleHide' then
        setProperty('eventSubtitle.visible', false)
    end
end
