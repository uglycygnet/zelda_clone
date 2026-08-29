--[[
    CS50 2D
    Legend of Zelda

    PROJECTILE.LUA
    Placeholder class for projectile entities (arrows, magic, etc.).
    Currently empty but provides a foundation for implementing projectile systems.
    Can be extended to add projectile movement, collision detection, and effects.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

Projectile = {}

function Projectile_new()
    local instance = {}
    Projectile_init(instance)
    return instance
end

--[[
    INIT()
    Initializes a projectile.
    TODO: Implement projectile-specific initialization (speed, direction, damage, etc.)
]]
function Projectile_init(projectile)

end

--[[
    UPDATE(DT)
    Updates the projectile each frame.
    TODO: Implement projectile movement, collision detection, and lifecycle logic.
]]
function Projectile_update(projectile, dt)

end

--[[
    RENDER()
    Renders the projectile on screen.
    TODO: Implement projectile sprite rendering.
]]
function Projectile_render(projectile)

end