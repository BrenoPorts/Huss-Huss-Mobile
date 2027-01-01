function onCreate()
    makeLuaSprite('back', 'stages/backyard/back', -864.11, -409.44)
    setScrollFactor('back', 0.4, 0.4)
    scaleObject('back', 1.8, 2.02)
    addLuaSprite('back', false)

    makeLuaSprite('front', 'stages/backyard/front', -805.41, -134.64)
    setScrollFactor('front', 1, 1)
    scaleObject('front', 1.8, 1.8)
    addLuaSprite('front', false)
end

function onCreatePost()
    setProperty('gfGroup.alpha', 0)
end
-- port by vgph mods