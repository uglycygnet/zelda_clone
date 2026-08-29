--[[
    CS50 2D
    Legend of Zelda

    HITBOX.LUA
    Simple rectangle collision box for weapon attacks (e.g., sword swings).
    Unlike entities, hitboxes are non-moving collision primitives used to detect
    if weapons hit enemies or NPCs.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

Hitbox = {}

function Hitbox_new(x, y, width, height)
    local instance = {}
    instance.x = x
    instance.y = y
    instance.width = width
    instance.height = height
    return instance
end

--[[
    INIT(X, Y, WIDTH, HEIGHT)
    Creates a rectangular collision box at the specified position and dimensions.
    
    Parameters:
        x, y - Top-left corner position
        width, height - Dimensions of the hitbox
]]
function Hitbox_init(hitbox, x, y, width, height)
    hitbox.x = x              -- X position of the hitbox
    hitbox.y = y              -- Y position of the hitbox
    hitbox.width = width      -- Width of the hitbox
    hitbox.height = height    -- Height of the hitbox
end