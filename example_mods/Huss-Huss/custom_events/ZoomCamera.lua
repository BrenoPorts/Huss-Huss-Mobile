function onCreate()
defaultStageZoom = getProperty('defaultCamZoom')
camZoomingDecay = getProperty('camZoomingDecay')
setProperty('camZoomingMult', 0)
setProperty('camZoomingDecay', 0)
if getVar('cutsceneMode') == nil then setVar('cutsceneMode', false) end
end
local function isDef(val) if val == nil then return true end local c, _ = string.gsub(val, "%s+", "") return c == '' or string.lower(c) == 'x' end
function onEvent(n,v1,v2,strumTime)
if n == 'ZoomCamera' then
cancelTween('camZoom')
local targetZoom = 1
if not isDef(v1) then targetZoom = tonumber(stringTrim(v1)) end
local dur = '0'
local ease = 'linear'
local mode = ''
if not isDef(v2) then
local td = stringSplit(v2, ',')
if not isDef(td[1]) then dur = stringTrim(td[1]) end
if not isDef(td[2]) then ease = stringTrim(td[2]) end
if not isDef(td[3]) then mode = stringTrim(td[3]) end
end
if string.lower(mode) == 'stage' then targetZoom = targetZoom * defaultStageZoom end
if string.lower(ease) == 'instantin' or string.lower(ease) == 'instant' or string.lower(ease) == 'instantout' or string.lower(ease) == 'instantoutin' or string.lower(ease) == 'instantinout' or string.lower(ease) == 'INSTANT' or string.lower(ease) == 'INSTANTOut' or string.lower(ease) == 'INSTANTIn' or string.lower(ease) == 'INSTANTOutIn' or  string.lower(ease) == 'INSTANTInOut' then dur = 0.0001 end
if tonumber(dur) <= 0 then
setProperty('defaultCamZoom', targetZoom)
else
local duration = 0
if getVar('cutsceneMode') == true then duration = tonumber(dur) else duration = stepCrochet * tonumber(dur) / 1000 end
local tweenNameAdd = ''
if version >= '1.0' then tweenNameAdd = 'tween_' end
startTween(tweenNameAdd..'camZoom', 'this', {defaultCamZoom = targetZoom}, duration, {ease = ease})
end
end
if n == 'Add Camera Zoom' then
if cameraZoomOnBeat == true and getProperty('camGame.zoom') < 1.35 then
local zoomAdd = 0.015
if not isDef(v1) then zoomAdd = tonumber(stringTrim(v1)) end
zoomMultiplier = zoomMultiplier + zoomAdd
end
end
end
zoomMultiplier = 1
cameraZoomRate = 4
cameraZoomMult = 1
function onBeatHit()
if cameraZoomRate > 0 and cameraZoomOnBeat == true then
if getProperty('camGame.zoom') < 1.35 and curBeat % cameraZoomRate == 0 then
zoomMultiplier = zoomMultiplier + 0.015 * cameraZoomMult
setProperty('camHUD.zoom', getProperty('camHUD.zoom') + 0.03 * cameraZoomMult)
end
end
end
function onUpdatePost(elapsed)
if (getProperty('startedCountdown') == true and getProperty('endingSong') == false) or getVar('cutsceneMode') == true then
if cameraZoomRate > 0 then
zoomMultiplier = math.lerp(1, zoomMultiplier, math.exp(-elapsed * 3.125 * camZoomingDecay * playbackRate))
setProperty('camGame.zoom', getProperty('defaultCamZoom') * zoomMultiplier)
setProperty('camHUD.zoom', math.lerp(1, getProperty('camHUD.zoom'), math.exp(-elapsed * 3.125 * camZoomingDecay * playbackRate)))
end
end
end
function math.lerp(a, b, ratio) return a + ratio * (b - a) end
