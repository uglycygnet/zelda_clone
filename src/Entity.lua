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

Entity = {}

function Entity_new(def)
    local instance = {}
    Entity_init(instance, def)
    return instance
end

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
function Entity_init(entity, def)
    -- In top-down games, there are four directions instead of two (left, right, up, down)
    entity.direction = 'down'

    -- Load all animation definitions for this entity
    entity.animations = Entity_createAnimations(entity, def.animations)

    -- Entity position and collision dimensions
    entity.x = def.x
    entity.y = def.y
    entity.width = def.width
    entity.height = def.height

    -- Drawing offsets to adjust sprite positioning for visual centering
    entity.offsetX = def.offsetX or 0
    entity.offsetY = def.offsetY or 0

    entity.walkSpeed = def.walkSpeed
    entity.health = def.health

    -- Invulnerability state (flashing) when entity takes damage
    entity.invulnerable = false
    entity.invulnerableDuration = 0
    entity.invulnerableTimer = 0

    -- Timer for controlling transparency flashing when invulnerable
    entity.flashTimer = 0

    -- Whether this entity is dead (used for cleanup)
    entity.dead = false
end

--[[
    CREATEANIMATIONS(ANIMATIONS)
    Converts animation definitions (from entity_defs) into Animation objects.
    Returns a table of Animation instances keyed by animation name.
]]
function Entity_createAnimations(entity, animations)
    local animationsReturned = {}

    for k, animationDef in pairs(animations) do
        animationsReturned[k] = Animation_new {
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
function Entity_collides(entity, target)
    return not (entity.x + entity.width < target.x or entity.x > target.x + target.width or
                entity.y + entity.height < target.y or entity.y > target.y + target.height)
end

--[[
    DAMAGE(DMG)
    Reduces entity health by the specified amount.
    If health reaches 0 or below, the entity should be removed or transition to dead state.
]]
function Entity_damage(entity, dmg)
    entity.health = entity.health - dmg
end

--[[
    GOINVULNERABLE(DURATION)
    Makes the entity invulnerable for the specified duration (in seconds).
    During invulnerability, the entity will flash on screen to indicate the state.
]]
function Entity_goInvulnerable(entity, duration)
    entity.invulnerable = true
    entity.invulnerableDuration = duration
end

--[[
    CHANGESTATE(NAME)
    Changes the entity's current state through its state machine.
    Delegates to the entity's stateMachine to perform the state change.
]]
function Entity_changeState(entity, name)
    StateMachine_change(entity.stateMachine, name)
end

--[[
    CHANGEANIMATION(NAME)
    Changes which animation is currently playing.
    The animation name should correspond to a key in self.animations.
]]
function Entity_changeAnimation(entity, name)
    entity.currentAnimation = entity.animations[name]
end

--[[
    UPDATE(DT)
    Updates entity logic each frame. Handles invulnerability timing and visual flashing,
    delegates state-specific updates to the state machine, and updates the current animation.
    Should be called once per frame.
]]
function Entity_update(entity, dt)
    -- Handle invulnerability timer
    if entity.invulnerable then
        entity.flashTimer = entity.flashTimer + dt
        entity.invulnerableTimer = entity.invulnerableTimer + dt

        -- Check if invulnerability period has ended
        if entity.invulnerableTimer > entity.invulnerableDuration then
            entity.invulnerable = false
            entity.invulnerableTimer = 0
            entity.invulnerableDuration = 0
            entity.flashTimer = 0
        end
    end

    -- Update the current state (handles movement, input, AI, etc.)
    StateMachine_update(entity.stateMachine, dt)

    -- Update current animation frames
    if entity.currentAnimation then
        Animation_update(entity.currentAnimation, dt)
    end
end

--[[
    PROCESSAI(PARAMS, DT)
    Allows AI-controlled entities to make decisions and updates based on game state.
    Delegates to the current state's processAI method. Player entities can override
    this to ignore AI processing, while enemies use it for autonomous behavior.
]]
function Entity_processAI(entity, params, dt)
    StateMachine_processAI(entity.stateMachine, params, dt)
end

--[[
    RENDER(ADJACENTOFFSETX, ADJACENTOFFSETY)
    Renders the entity's current animation frame. Creates a flashing effect
    when invulnerable by setting transparency every 0.06 seconds.
    Offsets are used when rendering adjacent rooms during screen transitions.
]]
function Entity_render(entity, adjacentOffsetX, adjacentOffsetY)
    -- Draw sprite slightly transparent if invulnerable, toggling every 0.06 seconds for flashing effect
    if entity.invulnerable and entity.flashTimer > 0.06 then
        entity.flashTimer = 0
        love.graphics.setColor(1, 1, 1, 64/255)
    end

    -- Temporarily offset position for rendering adjacent rooms
    entity.x, entity.y = entity.x + (adjacentOffsetX or 0), entity.y + (adjacentOffsetY or 0)
    StateMachine_render(entity.stateMachine)
    love.graphics.setColor(1, 1, 1, 1)
    entity.x, entity.y = entity.x - (adjacentOffsetX or 0), entity.y - (adjacentOffsetY or 0)
end