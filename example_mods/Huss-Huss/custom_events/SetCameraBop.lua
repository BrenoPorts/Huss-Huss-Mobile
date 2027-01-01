setVar('rate',4)
setVar('intensity',0)
function onBeatHit()
if curBeat % getVar('rate') == 0 then
setProperty('camGame.zoom',getProperty('camGame.zoom')+0.015*getVar('intensity'))
setProperty('camHUD.zoom',getProperty('camHUD.zoom')+0.03*getVar('intensity'))
end
end

function onEvent(n,v1,v2)
if n == 'SetCameraBop' then
setVar('rate',v1)
setVar('intensity',v2)
end
end