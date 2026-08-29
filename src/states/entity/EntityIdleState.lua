--[[
    CS50 2D
    Legend of Zelda

    ENTITYIDLESTATE.LUA
    Idle state for both player and AI-controlled entities. When the entity is idle,
    it stands still in a waiting stance. The processAI method allows AI entities to
    wait for a random duration before transitioning to another state (like walking).
    The player doesn't use processAI, so player idle state just waits for input.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

EntityIdleState = Class{__includes = BaseState}

--[[
    INIT(ENTITY)
    Initializes the idle state for the given entity.
    Changes the entity's animation to the idle animation for its current direction.
    Sets up timers for AI waiting behavior.
]]
function EntityIdleState:init(entity)
    self.entity = entity

    -- Set the appropriate idle animation based on current direction
    self.entity:changeAnimation('idle-' .. self.entity.direction)

    -- Timers for AI behavior (how long to wait before changing state)
    self.waitDuration = 0      -- Total wait time (set randomly)
    self.waitTimer = 0         -- Time elapsed so far
end

--[[
    PROCESSAI(PARAMS, DT)
    AI decision-making for non-player entities. Sets a random wait duration,
    and after waiting, transitions to walk state. This is only called for enemies,
    not for the player.
]]
function EntityIdleState:processAI(params, dt)
    -- Set a random wait duration (0-5 seconds) if not already set
    if self.waitDuration == 0 then
        self.waitDuration = math.random(5)
    else
        -- Increment timer
        self.waitTimer = self.waitTimer + dt

        -- If we've waited long enough, switch to walking
        if self.waitTimer > self.waitDuration then
            self.entity:changeState('walk')
        end
    end
end

--[[
    RENDER()
    Renders the entity with its current idle animation.
]]
function EntityIdleState:render()
    local anim = self.entity.currentAnimation
    love.graphics.draw(gTextures[anim.texture], gFrames[anim.texture][anim:getCurrentFrame()],
        math.floor(self.entity.x - self.entity.offsetX), math.floor(self.entity.y - self.entity.offsetY))
    
    -- Debug rendering code (commented out) - shows entity collision box
    -- love.graphics.setColor(255, 0, 255, 255)
    -- love.graphics.rectangle('line', self.entity.x, self.entity.y, self.entity.width, self.entity.height)
    -- love.graphics.setColor(255, 255, 255, 255)
end