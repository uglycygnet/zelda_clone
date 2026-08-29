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

PlayerIdleState = Class{__includes = EntityIdleState}

--[[
    ENTER(PARAMS)
    Called when entering the idle state. Sets up rendering offsets for the player sprite.
]]
function PlayerIdleState:enter(params)
    
    -- Set rendering offset for spaced character sprite (negated in render function)
    self.entity.offsetY = 5
    self.entity.offsetX = 0
end

--[[
    UPDATE(DT)
    Checks for player input each frame. Transitions to walk state if any direction key
    is pressed, or to swing-sword state if spacebar is pressed.
]]
function PlayerIdleState:update(dt)
    -- Check for movement input
    if love.keyboard.isDown('left') or love.keyboard.isDown('right') or
       love.keyboard.isDown('up') or love.keyboard.isDown('down') then
        self.entity:changeState('walk')
    end

    -- Check for sword swing input
    if love.keyboard.wasPressed('space') then
        self.entity:changeState('swing-sword')
    end
end