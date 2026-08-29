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

PlayerSwingSwordState = {}

function PlayerSwingSwordState_new(player, dungeon)
    local instance = {}
    instance.enter = PlayerSwingSwordState_enter
    instance.exit = BaseState_exit
    instance.update = PlayerSwingSwordState_update
    instance.render = PlayerSwingSwordState_render
    instance.processAI = BaseState_update
    BaseState_init(instance)
    PlayerSwingSwordState_init(instance, player, dungeon)
    return instance
end

--[[
    INIT(PLAYER, DUNGEON)
    Initializes the sword swing state. Creates a hitbox based on the player's current
    direction and position. The hitbox extends outward from the player in the attack direction.
]]
function PlayerSwingSwordState_init(state, player, dungeon)
    state.player = player
    state.dungeon = dungeon

    state.player.offsetY = 5
    state.player.offsetX = 8

    local direction = state.player.direction
    local hitboxX, hitboxY, hitboxWidth, hitboxHeight

    if direction == 'left' then
        hitboxWidth = 8
        hitboxHeight = 16
        hitboxX = state.player.x - hitboxWidth
        hitboxY = state.player.y + 2
    elseif direction == 'right' then
        hitboxWidth = 8
        hitboxHeight = 16
        hitboxX = state.player.x + state.player.width
        hitboxY = state.player.y + 2
    elseif direction == 'up' then
        hitboxWidth = 16
        hitboxHeight = 8
        hitboxX = state.player.x
        hitboxY = state.player.y - hitboxHeight
    else
        hitboxWidth = 16
        hitboxHeight = 8
        hitboxX = state.player.x
        hitboxY = state.player.y + state.player.height
    end

    state.swordHitbox = Hitbox_new(hitboxX, hitboxY, hitboxWidth, hitboxHeight)
    Entity_changeAnimation(state.player, 'sword-' .. state.player.direction)
end

--[[
    ENTER(PARAMS)
    Called when entering the sword swing state.
    Restarts sword sound and resets animation.
]]
function PlayerSwingSwordState_enter(state, params)
    -- Restart sword swing sound for rapid swinging effect
    gSounds['sword']:stop()
    gSounds['sword']:play()

    -- Restart animation from the beginning
    Animation_refresh(state.player.currentAnimation)
end

--[[
    UPDATE(DT)
    Checks for enemy collisions with the sword hitbox each frame.
    Exits the state when the animation completes. Allows rapid swinging
    if spacebar is pressed during the swing.
]]
function PlayerSwingSwordState_update(state, dt)
    -- Check if sword hitbox collides with any enemy in the room
    for k, entity in pairs(state.dungeon.currentRoom.entities) do
        if Entity_collides(entity, state.swordHitbox) then
            Entity_damage(entity, 1)
            gSounds['hit-enemy']:play()
        end
    end

    -- If animation has completed one full cycle, return to idle
    if state.player.currentAnimation.timesPlayed > 0 then
        state.player.currentAnimation.timesPlayed = 0
        Entity_changeState(state.player, 'idle')
    end

    -- Allow rapid sword swinging by pressing spacebar again
    if love.keyboard.wasPressed('space') then
        Entity_changeState(state.player, 'swing-sword')
    end
end

--[[
    RENDER()
    Renders the player with the sword swing animation.
]]
function PlayerSwingSwordState_render(state)
    local anim = state.player.currentAnimation
    love.graphics.draw(gTextures[anim.texture], gFrames[anim.texture][Animation_getCurrentFrame(anim)],
        math.floor(state.player.x - state.player.offsetX), math.floor(state.player.y - state.player.offsetY))

    -- Debug rendering code (commented out) - shows collision boxes
    -- Uncomment to visualize player collision box and sword hitbox
    -- love.graphics.setColor(255, 0, 255, 255)
    -- love.graphics.rectangle('line', self.player.x, self.player.y, self.player.width, self.player.height)
    -- love.graphics.rectangle('line', self.swordHitbox.x, self.swordHitbox.y,
    --     self.swordHitbox.width, self.swordHitbox.height)
    -- love.graphics.setColor(255, 255, 255, 255)
end