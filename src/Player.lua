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

Player = Class{__includes = Entity}

--[[
    INIT(DEF)
    Initializes the player by calling the parent Entity init with the provided definition.
]]
function Player:init(def)
    Entity.init(self, def)
end

--[[
    UPDATE(DT)
    Updates the player by calling the parent Entity update.
    Player-specific state changes and animations are handled by the state machine.
]]
function Player:update(dt)
    Entity.update(self, dt)
end

--[[
    COLLIDES(TARGET)
    Override entity collision to use adjusted Y position for top-down perspective.
    In top-down games, the player appears higher on screen than the actual collision box,
    so this adjusts the collision detection to match the visual appearance.
]]
function Player:collides(target)
    -- Adjust collision box based on perspective: only count lower half of visible sprite
    local selfY, selfHeight = self.y + self.height / 2, self.height - self.height / 2
    
    return not (self.x + self.width < target.x or self.x > target.x + target.width or
                selfY + selfHeight < target.y or selfY > target.y + target.height)
end

--[[
    RENDER()
    Renders the player by calling the parent Entity render.
    Can be extended with additional player-specific rendering logic if needed.
]]
function Player:render()
    Entity.render(self)
    
    -- Debug rendering code (commented out):
    -- Uncomment below to visualize the player's collision box
    -- love.graphics.setColor(255, 0, 255, 255)
    -- love.graphics.rectangle('line', self.x, self.y, self.width, self.height)
    -- love.graphics.setColor(255, 255, 255, 255)
end