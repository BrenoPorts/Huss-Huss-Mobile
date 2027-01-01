luaDebugMode=true
st= {{100,'S++','0xFF44FFFF'},{95,'S+','0xFF44FFFF'},{90,'S','0xFF44FFFF'},{85,'A','0xFF88FF44'},{80,'B','0xFFAAFF44'},{75,'C','0xFFFFFF44'},{70,'D','0xFFFFAA44'},{65,'E','0xFFFF8844'},{60,'F','0xFFFF4444'}}
hudCreated = false

function onCreate()
setPropertyFromClass('states.PlayState', 'SONG.disableNoteRGB', true)
setPropertyFromClass('backend.ClientPrefs', 'data.splashAlpha', 1.0)
local noteSkin = getPropertyFromClass('states.PlayState', 'SONG.arrowSkin')
if noteSkin == nil or noteSkin == '' then 
setPropertyFromClass('states.PlayState', 'SONG.arrowSkin', 'noteSkins/NOTE_assets') 
end
end

function onDestroy()
setPropertyFromClass('states.PlayState', 'SONG.arrowSkin', '')
setPropertyFromClass('states.PlayState', 'SONG.disableNoteRGB', false)
end

function onCreatePost()
setProperty('scoreTxt.visible', false)
setProperty('timeBar.visible', false)
setProperty('timeTxt.visible', false)
setProperty('showRating', false)   
setProperty('showCombo', false)  
setProperty('showComboNum', false) 

barWidth = getProperty('healthBar.width')
barX = getProperty('healthBar.x')
barY = getProperty('healthBar.y')
oY = downscroll and 150 or 0

makeLuaText('CE_scoreTxt', 'Score: 0', barWidth - 100, barX + 50, barY + 30)
addLuaText('CE_scoreTxt')
setTextAlignment('CE_scoreTxt', 'right')
setTextBorder('CE_scoreTxt', 1, '000000')

makeLuaText('CE_missesTxt', 'Misses: 0', barWidth - 100, barX + 50, barY + 30)
addLuaText('CE_missesTxt')
setTextAlignment('CE_missesTxt', 'center')
setTextBorder('CE_missesTxt', 1, '000000')

makeLuaText('CE_accuractTxt', 'Accuracy: -% - [N/A]', barWidth - 100, barX + 50, barY + 30)
addLuaText('CE_accuractTxt')
setTextAlignment('CE_accuractTxt', 'left')
setTextBorder('CE_accuractTxt', 1, '000000')

hudCreated = true
onUpdateScore()
end

function onUpdateScore()
if not hudCreated then return end
setTextString('CE_scoreTxt', 'Score:'..score)
setTextString('CE_missesTxt', 'Misses:'..misses)
local r = getRating()
applyMarkups('CE_accuractTxt', r <= 0 and 'Accuracy:-% - #[N/A]#' or 'Accuracy:'..string.format("%.2f", gcs())..'% - #'..gsd('letter')..'#', r <= 0 and {'878787'} or {gsd('color')}, {'#'})
end

function getRating()
if ratingPercent ~= nil then return ratingPercent end
if rating ~= nil and type(rating) == 'number' then return rating end
return getProperty('ratingPercent') or 0
end

function gcs()
return math.floor(getRating() * 10000) / 100
end

function gsd(w)
for _,v in pairs(st) do
if gcs() >= v[1] then return w == 'letter' and v[2] or v[3] end
end
return "F"
end

function applyMarkups(z, b, q, s)
if type(q) ~= 'table' then q = {q} end
if #q ~= #s then return end
mk = ""
for i = 1, #q do
c = q[i]
if not c:match('0x') then c = '0xFF'..c end
mk=mk.."new FlxTextFormatMarkerPair(new FlxTextFormat("..c.."), '"..s[i].."')" .. (i == #q and "" or ",")
end
runHaxeCode([[
import flixel.text.FlxTextFormat;
import flixel.text.FlxTextFormatMarkerPair; 
var obj = game.getLuaObject("]]..z..[[");
if (obj != null) obj.applyMarkup("]]..b..[[", []]..mk..[[]);
]])
end

function onBeatHit()
setProperty('iconP1.origin.y', oY)
setProperty('iconP2.origin.y', oY)
end

function onUpdatePost(e)
setProperty('iconP1.origin.y', oY)
setProperty('iconP2.origin.y', oY)
l = boundTo(0.33 * 60 * e, 0, 1)
scaleObject('iconP1', lerp(getProperty('iconP1.scale.x'), 1, l), lerp(getProperty('iconP1.scale.y'), 1, l), false)
scaleObject('iconP2', lerp(getProperty('iconP2.scale.x'), 1, l), lerp(getProperty('iconP2.scale.y'), 1, l), false)
end

function boundTo(v,min,max) return math.max(min,math.min(max,v)) end
function lerp(a,b,t) return a+(b-a)*t end
