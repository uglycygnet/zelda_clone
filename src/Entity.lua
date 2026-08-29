--[[
    CS50 2D
    Legend of Zelda

    ENTITY.LUA
    Base class for all moving game characters (player and enemies).
    Entities have animations, health, direction, collision detection, and state machines.
    Provides shared functionality like animation management, invulnerability flashing,
    and state changes that both player and enemies can inherit.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

Entity = Class{}

--[[
    INIT(DEF)
    Initializes an entity with position, dimensions, animations, health, and state.
    
    Parameters:
        def.x, def.y - Starting position
        def.width, def.height - Collision box dimensions
        def.offsetX, def.offsetY - Drawing offset for sprite centering (optional)
        def.animations - Table of animation definitions
        def.walkSpeed - Movement speed in pixels per second
        def.health - Starting health points
]]
function Entity:init(def)

    -- In top-down games, there are four directions instead of two (left, right, up, down)
    self.direction = 'down'

    -- Load all animation definitions for this entity
    self.animations = self:createAnimations(def.animations)

    -- Entity position and collision dimensions
    self.x = def.x
    self.y = def.y
    self.width = def.width
    self.height = def.height

    -- Drawing offsets to adjust sprite positioning for visual centering
    self.offsetX = def.offsetX or 0
    self.offsetY = def.offsetY or 0

    self.walkSpeed = def.walkSpeed  -- Movement speed during walk states
    self.health = def.health        -- Current health points

    -- Invulnerability state (flashing) when entity takes damage
    self.invulnerable = false
    self.invulnerableDuration = 0       -- Total invulnerability duration requested
    self.invulnerableTimer = 0          -- Time elapsed in current invulnerability period

    -- Timer for controlling transparency flashing when invulnerable
    self.flashTimer = 0

    -- Whether this entity is dead (used for cleanup)
    self.dead = false
end

--[[
    CREATEANIMATIONS(ANIMATIONS)
    Converts animation definitions (from entity_defs) into Animation objects.
    Returns a table of Animation instances keyed by animation name.
]]
function Entity:createAnimations(animations)
    local animationsReturned = {}

    for k, animationDef in pairs(animations) do
        animationsReturned[k] = Animation {
            texture = animationDef.texture or 'entities',
            frames = animationDef.frames,
            interval = animationDef.interval,
            looping = animationDef.looping or true
        }
    end

    return animationsReturned
end

--[[
    COLLIDES(TARGET)
    AABB (Axis-Aligned Bounding Box) collision detection with another entity.
    Returns true if this entity's collision box overlaps with the target's collision box.
    Uses standard AABB algorithm: no collision if separated on any axis.
]]
function Entity:collides(target)
    return not (self.x + self.width < target.x or self.x > target.x + target.width or
                self.y + self.height < target.y or self.y > target.y + target.height)
end

--[[
    DAMAGE(DMG)
    Reduces entity health by the specified amount.
    If health reaches 0 or below, the entity should be removed or transition to dead state.
]]
function Entity:damage(dmg)
    self.health = self.health - dmg
end

--[[
    GOINVULNERABLE(DURATION)
    Makes the entity invulnerable for the specified duration (in seconds).
    During invulnerability, the entity will flash on screen to indicate the state.
]]
function Entity:goInvulnerable(duration)
    self.invulnerable = true
    self.invulnerableDuration = duration
end

--[[
    CHANGESTATE(NAME)
    Changes the entity's current state through its state machine.
    Delegates to the entity's stateMachine to perform the state change.
]]
function Entity:changeState(name)
    self.stateMachine:change(name)
end

--[[
    CHANGEANIMATION(NAME)
    Changes which animation is currently playing.
    The animation name should correspond to a key in self.animations.
]]
function Entity:changeAnimation(name)
    self.currentAnimation = self.animations[name]
end

--[[
    UPDATE(DT)
    Updates entity logic each frame. Handles invulnerability timing and visual flashing,
    delegates state-specific updates to the state machine, and updates the current animation.
    Should be called once per frame.
]]
function Entity:update(dt)
    -- Handle invulnerability timer
    if self.invulnerable then
        self.flashTimer = self.flashTimer + dt
        self.invulnerableTimer = self.invulnerableTimer + dt

        -- Check if invulnerability period has ended
        if self.invulnerableTimer > self.invulnerableDuration then
            self.invulnerable = false
            self.invulnerableTimer = 0
            self.invulnerableDuration = 0
            self.flashTimer = 0
        end
    end

    -- Update the current state (handles movement, input, AI, etc.)
    self.stateMachine:update(dt)

    -- Update current animation frames
    if self.currentAnimation then
        self.currentAnimation:update(dt)
    end
end

--[[
    PROCESSAI(PARAMS, DT)
    Allows AI-controlled entities to make decisions and updates based on game state.
    Delegates to the current state's processAI method. Player entities can override
    this to ignore AI processing, while enemies use it for autonomous behavior.
]]
function Entity:processAI(params, dt)
    self.stateMachine:processAI(params, dt)
end

--[[
    RENDER(ADJACENTOFFSETX, ADJACENTOFFSETY)
    Renders the entity's current animation frame. Creates a flashing effect
    when invulnerable by setting transparency every 0.06 seconds.
    Offsets are used when rendering adjacent rooms during screen transitions.
]]
function Entity:render(adjacentOffsetX, adjacentOffsetY)
    
    -- Draw sprite slightly transparent if invulnerable, toggling every 0.06 seconds for flashing effect
    if self.invulnerable and self.flashTimer > 0.06 then
        self.flashTimer = 0
        love.graphics.setColor(1, 1, 1, 64/255)
    end

    -- Temporarily offset position for rendering adjacent rooms
    self.x, self.y = self.x + (adjacentOffsetX or 0), self.y + (adjacentOffsetY or 0)
    self.stateMachine:render()
    -- Reset color and position
    love.graphics.setColor(1, 1, 1, 1)
    self.x, self.y = self.x - (adjacentOffsetX or 0), self.y - (adjacentOffsetY or 0)
end