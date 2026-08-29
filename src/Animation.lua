--[[
    CS50 2D
    Legend of Zelda

    ANIMATION.LUA
    Manages sprite animation by cycling through a sequence of frames at a specified interval.
    Animations can be set to loop or play only once. This class handles frame timing,
    tracking animation cycles, and providing the current frame for rendering.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

Animation = {}

--[[
    NEW(DEF)
    Creates and initializes a new Animation instance without using metatables.
]]
function Animation_new(def)
    local instance = {}
    Animation_init(instance, def)
    return instance
end

--[[
    INIT(DEF)
    Initializes an animation with frame sequence, timing, and texture information.
]]
function Animation_init(animation, def)
    animation.frames = def.frames
    animation.interval = def.interval
    animation.texture = def.texture
    animation.looping = def.looping or true

    animation.timer = 0
    animation.currentFrame = 1
    animation.timesPlayed = 0
end

--[[
    REFRESH()
    Resets the animation to the first frame and clears timers.
]]
function Animation_refresh(animation)
    animation.timer = 0
    animation.currentFrame = 1
    animation.timesPlayed = 0
end

--[[
    UPDATE(DT)
    Updates the animation timer and advances to the next frame when the interval is reached.
]]
function Animation_update(animation, dt)
    if not animation.looping and animation.timesPlayed > 0 then
        return
    end

    if #animation.frames > 1 then
        animation.timer = animation.timer + dt

        if animation.timer > animation.interval then
            animation.timer = animation.timer % animation.interval
            animation.currentFrame = math.max(1, (animation.currentFrame + 1) % (#animation.frames + 1))

            if animation.currentFrame == 1 then
                animation.timesPlayed = animation.timesPlayed + 1
            end
        end
    end
end

--[[
    GETCURRENTFRAME()
    Returns the frame index of the current frame in the animation sequence.
]]
function Animation_getCurrentFrame(animation)
    return animation.frames[animation.currentFrame]
end