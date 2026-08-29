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

Animation = Class{}

--[[
    INIT(DEF)
    Initializes an animation with frame sequence, timing, and texture information.
    
    Parameters:
        def.frames - Table of frame indices from the sprite sheet
        def.interval - Time in seconds between frame changes
        def.texture - Name of texture to use ('entities', 'character-walk', etc.)
        def.looping - Whether animation loops (default: true)
]]
function Animation:init(def)
    self.frames = def.frames                    -- Array of frame numbers to cycle through
    self.interval = def.interval                -- Seconds between frame changes
    self.texture = def.texture                  -- Texture name from gTextures
    self.looping = def.looping or true          -- Whether to repeat the animation

    self.timer = 0                              -- Accumulator for timing frame changes
    self.currentFrame = 1                       -- Current index in self.frames

    -- Tracks how many complete cycles the animation has gone through
    self.timesPlayed = 0
end

--[[
    REFRESH()
    Resets the animation to the first frame and clears timers.
    Used when restarting an animation that should play again.
]]
function Animation:refresh()
    self.timer = 0
    self.currentFrame = 1
    self.timesPlayed = 0
end

--[[
    UPDATE(DT)
    Updates the animation timer and advances to the next frame when the interval is reached.
    For non-looping animations, stops updating after the first complete cycle.
]]
function Animation:update(dt)
    -- If non-looping and we've already played once, don't update
    if not self.looping and self.timesPlayed > 0 then
        return
    end

    -- Single-frame animations don't need updating
    if #self.frames > 1 then
        self.timer = self.timer + dt

        -- When enough time has passed, advance to next frame
        if self.timer > self.interval then
            self.timer = self.timer % self.interval

            -- Cycle to next frame, wrapping around to 1 after the last frame
            self.currentFrame = math.max(1, (self.currentFrame + 1) % (#self.frames + 1))

            -- If we've wrapped back to frame 1, we've completed a cycle
            if self.currentFrame == 1 then
                self.timesPlayed = self.timesPlayed + 1
            end
        end
    end
end

--[[
    GETCURRENTFRAME()
    Returns the frame index of the current frame in the animation sequence.
]]
function Animation:getCurrentFrame()
    return self.frames[self.currentFrame]
end