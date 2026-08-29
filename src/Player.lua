--[[
    CS50 2D
    Legend of Zelda

    PLAYER.LUA
    The player character class that extends the Entity base class.
    The player is controlled by keyboard input and has access to special states
    like sword swinging. Uses modified collision detection that considers the 
    player's visual perspective (top-down position adjusted for appearance).

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

Player = {}

function Player_new(def)
    local instance = {}
    Entity_init(instance, def)
    return instance
end

--[[
    INIT(DEF)
    Initializes the player by calling the parent Entity init with the provided definition.
]]
function Player_init(player, def)
    Entity_init(player, def)
end

--[[
    UPDATE(DT)
    Updates the player by calling the parent Entity update.
    Player-specific state changes and animations are handled by the state machine.
]]
function Player_update(player, dt)
    Entity_update(player, dt)
end

--[[
    COLLIDES(TARGET)
    Override entity collision to use adjusted Y position for top-down perspective.
    In top-down games, the player appears higher on screen than the actual collision box,
    so this adjusts the collision detection to match the visual appearance.
]]
function Player_collides(player, target)
    local selfY, selfHeight = player.y + player.height / 2, player.height - player.height / 2

    return not (player.x + player.width < target.x or player.x > target.x + target.width or
                selfY + selfHeight < target.y or selfY > target.y + target.height)
end

--[[
    RENDER()
    Renders the player by calling the parent Entity render.
    Can be extended with additional player-specific rendering logic if needed.
]]
function Player_render(player)
    Entity_render(player)

    -- Debug rendering code (commented out):
    -- Uncomment below to visualize the player's collision box
    -- love.graphics.setColor(255, 0, 255, 255)
    -- love.graphics.rectangle('line', player.x, player.y, player.width, player.height)
    -- love.graphics.setColor(255, 255, 255, 255)
end