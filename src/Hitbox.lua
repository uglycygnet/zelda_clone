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

Hitbox = Class{}

--[[
    INIT(X, Y, WIDTH, HEIGHT)
    Creates a rectangular collision box at the specified position and dimensions.
    
    Parameters:
        x, y - Top-left corner position
        width, height - Dimensions of the hitbox
]]
function Hitbox:init(x, y, width, height)
    self.x = x              -- X position of the hitbox
    self.y = y              -- Y position of the hitbox
    self.width = width      -- Width of the hitbox
    self.height = height    -- Height of the hitbox
end