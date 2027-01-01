-- PlayAnimation: value1 = target (dad/boyfriend/bf/gf/<lua sprite tag>); value2 = "anim,force"
-- Like V-Slice, the animation cannot be interrupted by singing/dancing until it finishes.
local skip = { tweak = true, system = true, healthTricky = true, noteBlock = true, skeletonJIT = true }
local locks = {}
function onEvent(name, value1, value2)
	if name ~= 'PlayAnimation' then return end
	local anim, force = string.match(value2 or '', '^([^,]*),?(.*)$')
	local t = value1 or 'dad'
	if skip[t] or (t == 'dad' and anim == 'tweak') then return end
	local ch = nil
	if t == 'dad' or t == 'opponent' then ch = 'dad'
	elseif t == 'bf' or t == 'boyfriend' then ch = 'boyfriend'
	elseif t == 'gf' or t == 'girlfriend' then ch = 'gf' end
	if ch then
		characterPlayAnim(ch, anim, true)
		setProperty(ch .. '.specialAnim', true)
		local nf = getProperty(ch .. '.animation.curAnim.numFrames')
		local fps = getProperty(ch .. '.animation.curAnim.frameRate')
		if getProperty(ch .. '.animation.curAnim.name') == anim and nf and fps and fps > 0 then
			locks[ch] = { anim = anim, t0 = getSongPosition(), fps = fps, dur = nf / fps * 1000 }
		end
	elseif luaSpriteExists(t) then
		objectPlayAnimation(t, anim, true)
	end
end
function onUpdatePost(elapsed)
	for ch, l in pairs(locks) do
		local el = getSongPosition() - l.t0
		if el >= l.dur then
			locks[ch] = nil
		elseif getProperty(ch .. '.animation.curAnim.name') ~= l.anim then
			local frame = math.floor(el / 1000 * l.fps)
			runHaxeCode("game." .. ch .. ".playAnim('" .. l.anim .. "', true, false, " .. frame .. ");")
			setProperty(ch .. '.specialAnim', true)
		end
	end
end
