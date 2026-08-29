--[[
    CS50 2D
    Legend of Zelda

    PLAYERIDLESTATE.LUA
    Player-specific idle state. Extends EntityIdleState but overrides input handling.
    The player stays idle until the player presses a movement key (walk) or spacebar (sword).
    Unlike enemies, the player doesn't use processAI for automatic behavior.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

PlayerIdleState = {}

function PlayerIdleState_new(entity)
    local instance = {}
    instance.enter = PlayerIdleState_enter
    instance.exit = BaseState_exit
    instance.update = PlayerIdleState_update
    instance.render = EntityIdleState_render
    instance.processAI = BaseState_update
    EntityIdleState_init(instance, entity)
    return instance
end

--[[
    ENTER(PARAMS)
    Called when entering the idle state. Sets up rendering offsets for the player sprite.
]]
function PlayerIdleState_enter(state, params)
    -- Set rendering offset for spaced character sprite (negated in render function)
    state.entity.offsetY = 5
    state.entity.offsetX = 0
end

--[[
    UPDATE(DT)
    Checks for player input each frame. Transitions to walk state if any direction key
    is pressed, or to swing-sword state if spacebar is pressed.
]]
function PlayerIdleState_update(state, dt)
    -- Check for movement input
    if love.keyboard.isDown('left') or love.keyboard.isDown('right') or
       love.keyboard.isDown('up') or love.keyboard.isDown('down') then
        Entity_changeState(state.entity, 'walk')
    end

    -- Check for sword swing input
    if love.keyboard.wasPressed('space') then
        Entity_changeState(state.entity, 'swing-sword')
    end
end