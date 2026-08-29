--[[
    CS50 2D
    Legend of Zelda

    PLAYERSWINDSWORDSTATE.LUA
    Player sword-swinging state. Plays a one-time sword animation and creates a temporary
    hitbox for collision detection with enemies. Enemies hit by the sword take damage.
    Supports rapid consecutive swings by pressing spacebar multiple times.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

PlayerSwingSwordState = Class{__includes = BaseState}

--[[
    INIT(PLAYER, DUNGEON)
    Initializes the sword swing state. Creates a hitbox based on the player's current
    direction and position. The hitbox extends outward from the player in the attack direction.
]]
function PlayerSwingSwordState:init(player, dungeon)
    self.player = player
    self.dungeon = dungeon

    -- Rendering offset for spaced character sprite
    self.player.offsetY = 5
    self.player.offsetX = 8  -- Offset to align sword sprite

    -- Create hitbox based on player direction and position
    local direction = self.player.direction
    local hitboxX, hitboxY, hitboxWidth, hitboxHeight

    -- Determine hitbox position and size based on attack direction
    if direction == 'left' then
        -- Sword extends to the left of player
        hitboxWidth = 8
        hitboxHeight = 16
        hitboxX = self.player.x - hitboxWidth
        hitboxY = self.player.y + 2
    elseif direction == 'right' then
        -- Sword extends to the right of player
        hitboxWidth = 8
        hitboxHeight = 16
        hitboxX = self.player.x + self.player.width
        hitboxY = self.player.y + 2
    elseif direction == 'up' then
        -- Sword extends upward from player
        hitboxWidth = 16
        hitboxHeight = 8
        hitboxX = self.player.x
        hitboxY = self.player.y - hitboxHeight
    else  -- down
        -- Sword extends downward from player
        hitboxWidth = 16
        hitboxHeight = 8
        hitboxX = self.player.x
        hitboxY = self.player.y + self.player.height
    end

    -- Create the sword hitbox (only active during this swing)
    self.swordHitbox = Hitbox(hitboxX, hitboxY, hitboxWidth, hitboxHeight)

    -- Load sword animation based on player direction
    self.player:changeAnimation('sword-' .. self.player.direction)
end

--[[
    ENTER(PARAMS)
    Called when entering the sword swing state.
    Restarts sword sound and resets animation.
]]
function PlayerSwingSwordState:enter(params)
    -- Restart sword swing sound for rapid swinging effect
    gSounds['sword']:stop()
    gSounds['sword']:play()

    -- Restart animation from the beginning
    self.player.currentAnimation:refresh()
end

--[[
    UPDATE(DT)
    Checks for enemy collisions with the sword hitbox each frame.
    Exits the state when the animation completes. Allows rapid swinging
    if spacebar is pressed during the swing.
]]
function PlayerSwingSwordState:update(dt)
    
    -- Check if sword hitbox collides with any enemy in the room
    for k, entity in pairs(self.dungeon.currentRoom.entities) do
        if entity:collides(self.swordHitbox) then
            -- Deal damage to enemy
            entity:damage(1)
            -- Play hit sound
            gSounds['hit-enemy']:play()
        end
    end

    -- If animation has completed one full cycle, return to idle
    if self.player.currentAnimation.timesPlayed > 0 then
        self.player.currentAnimation.timesPlayed = 0
        self.player:changeState('idle')
    end

    -- Allow rapid sword swinging by pressing spacebar again
    if love.keyboard.wasPressed('space') then
        self.player:changeState('swing-sword')
    end
end

--[[
    RENDER()
    Renders the player with the sword swing animation.
]]
function PlayerSwingSwordState:render()
    local anim = self.player.currentAnimation
    love.graphics.draw(gTextures[anim.texture], gFrames[anim.texture][anim:getCurrentFrame()],
        math.floor(self.player.x - self.player.offsetX), math.floor(self.player.y - self.player.offsetY))

    -- Debug rendering code (commented out) - shows collision boxes
    -- Uncomment to visualize player collision box and sword hitbox
    -- love.graphics.setColor(255, 0, 255, 255)
    -- love.graphics.rectangle('line', self.player.x, self.player.y, self.player.width, self.player.height)
    -- love.graphics.rectangle('line', self.swordHitbox.x, self.swordHitbox.y,
    --     self.swordHitbox.width, self.swordHitbox.height)
    -- love.graphics.setColor(255, 255, 255, 255)
end