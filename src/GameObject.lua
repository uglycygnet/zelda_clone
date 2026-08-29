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

GameObject = Class{}

--[[
    INIT(DEF, X, Y)
    Initializes a game object with type, texture, state machine, and position.
    
    Parameters:
        def.type - String identifier for object type (e.g., 'switch', 'pot')
        def.texture - Name of texture from gTextures
        def.frame - Default frame to display (optional)
        def.solid - Whether object blocks movement (boolean)
        def.defaultState - Initial state name (e.g., 'unpressed')
        def.states - Table of state definitions with frame numbers
        def.width, def.height - Object dimensions
        x, y - Position in the game world
]]
function GameObject:init(def, x, y)
    
    -- String identifier for this object type
    self.type = def.type

    self.texture = def.texture
    self.frame = def.frame or 1

    -- Whether this object acts as a solid obstacle or not
    self.solid = def.solid

    self.defaultState = def.defaultState
    self.state = self.defaultState        -- Current state of the object
    self.states = def.states              -- Table of possible states

    -- Object position and collision dimensions
    self.x = x
    self.y = y
    self.width = def.width
    self.height = def.height

    -- Default empty collision callback; can be overridden for specific behavior
    self.onCollide = function() end
end

--[[
    UPDATE(DT)
    Updates the game object each frame.
    Currently empty but can be overridden in subclasses for animation or logic.
]]
function GameObject:update(dt)

end

--[[
    RENDER(ADJACENTOFFSETX, ADJACENTOFFSETY)
    Renders the game object's current frame based on its current state.
    Offsets are used for rendering adjacent rooms during screen transitions.
]]
function GameObject:render(adjacentOffsetX, adjacentOffsetY)
    love.graphics.draw(gTextures[self.texture], gFrames[self.texture][self.states[self.state].frame or self.frame],
        self.x + adjacentOffsetX, self.y + adjacentOffsetY)
end