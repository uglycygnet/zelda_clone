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

EntityIdleState = {}

function EntityIdleState_new(entity)
    local instance = {}
    instance.enter = BaseState_enter
    instance.exit = BaseState_exit
    instance.update = BaseState_update
    instance.render = EntityIdleState_render
    instance.processAI = EntityIdleState_processAI
    BaseState_init(instance)
    EntityIdleState_init(instance, entity)
    return instance
end

--[[
    INIT(ENTITY)
    Initializes the idle state for the given entity.
    Changes the entity's animation to the idle animation for its current direction.
    Sets up timers for AI waiting behavior.
]]
function EntityIdleState_init(state, entity)
    state.entity = entity

    -- Set the appropriate idle animation based on current direction
    Entity_changeAnimation(state.entity, 'idle-' .. state.entity.direction)

    -- Timers for AI behavior (how long to wait before changing state)
    state.waitDuration = 0
    state.waitTimer = 0
end

--[[
    PROCESSAI(PARAMS, DT)
    AI decision-making for non-player entities. Sets a random wait duration,
    and after waiting, transitions to walk state. This is only called for enemies,
    not for the player.
]]
function EntityIdleState_processAI(state, params, dt)
    -- Set a random wait duration (0-5 seconds) if not already set
    if state.waitDuration == 0 then
        state.waitDuration = math.random(5)
    else
        -- Increment timer
        state.waitTimer = state.waitTimer + dt

        -- If we've waited long enough, switch to walking
        if state.waitTimer > state.waitDuration then
            Entity_changeState(state.entity, 'walk')
        end
    end
end

--[[
    RENDER()
    Renders the entity with its current idle animation.
]]
function EntityIdleState_render(state)
    local anim = state.entity.currentAnimation
    love.graphics.draw(gTextures[anim.texture], gFrames[anim.texture][Animation_getCurrentFrame(anim)],
        math.floor(state.entity.x - state.entity.offsetX), math.floor(state.entity.y - state.entity.offsetY))
    
    -- Debug rendering code (commented out) - shows entity collision box
    -- love.graphics.setColor(255, 0, 255, 255)
    -- love.graphics.rectangle('line', self.entity.x, self.entity.y, self.entity.width, self.entity.height)
    -- love.graphics.setColor(255, 255, 255, 255)
end