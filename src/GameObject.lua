--[[
    CS50 2D
    Legend of Zelda

    GAMEOBJECT.LUA
    Represents static or interactive objects in the game world (switches, pots, etc.).
    Game objects have visual representations, can have multiple states, and can 
    trigger collision callbacks when the player interacts with them.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

GameObject = {}

function GameObject_new(def, x, y)
    local instance = {}
    GameObject_init(instance, def, x, y)
    return instance
end

--[[
    INIT(DEF, X, Y)
    Initializes a game object with type, texture, state machine, and position.
]]
function GameObject_init(gameObject, def, x, y)
    -- String identifier for this object type
    gameObject.type = def.type

    gameObject.texture = def.texture
    gameObject.frame = def.frame or 1

    -- Whether this object acts as a solid obstacle or not
    gameObject.solid = def.solid

    gameObject.defaultState = def.defaultState
    gameObject.state = gameObject.defaultState
    gameObject.states = def.states

    -- Object position and collision dimensions
    gameObject.x = x
    gameObject.y = y
    gameObject.width = def.width
    gameObject.height = def.height

    -- Default empty collision callback; can be overridden for specific behavior
    gameObject.onCollide = function() end
end

--[[
    UPDATE(DT)
    Updates the game object each frame.
    Currently empty but can be overridden in subclasses for animation or logic.
]]
function GameObject_update(gameObject, dt)
end

--[[
    RENDER(ADJACENTOFFSETX, ADJACENTOFFSETY)
    Renders the game object's current frame based on its current state.
    Offsets are used for rendering adjacent rooms during screen transitions.
]]
function GameObject_render(gameObject, adjacentOffsetX, adjacentOffsetY)
    love.graphics.draw(gTextures[gameObject.texture], gFrames[gameObject.texture][gameObject.states[gameObject.state].frame or gameObject.frame],
        gameObject.x + (adjacentOffsetX or 0), gameObject.y + (adjacentOffsetY or 0))
end