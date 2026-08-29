--[[
    CS50 2D
    Legend of Zelda

    ENTITYWALKSTATE.LUA
    Base walk state for entities (player and enemies). Handles movement in four directions
    with boundary collision detection to keep entities within the room. The processAI
    method allows enemy entities to randomly choose directions and durations. Player
    overrides this with keyboard input.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

EntityWalkState = {}

function EntityWalkState_new(entity, dungeon)
    local instance = {}
    instance.enter = BaseState_enter
    instance.exit = BaseState_exit
    instance.update = EntityWalkState_update
    instance.render = EntityWalkState_render
    instance.processAI = EntityWalkState_processAI
    BaseState_init(instance)
    EntityWalkState_init(instance, entity, dungeon)
    return instance
end

--[[
    INIT(ENTITY, DUNGEON)
    Initializes the walk state with the entity and dungeon reference.
    Sets up movement timers and tracking for AI behavior.
]]
function EntityWalkState_init(state, entity, dungeon)
    state.entity = entity
    Entity_changeAnimation(state.entity, 'walk-down')

    state.dungeon = dungeon

    -- Timers for AI-controlled movement
    state.moveDuration = 0
    state.movementTimer = 0

    -- Flag to detect room boundary collisions
    state.bumped = false
end

--[[
    UPDATE(DT)
    Moves the entity in its current direction and applies boundary collision detection.
    Keeps the entity from walking outside the visible room.
]]
function EntityWalkState_update(state, dt)
    -- Reset bump flag each frame (will be set if we hit boundary)
    state.bumped = false

    -- Handle movement in current direction with boundary collision
    if state.entity.direction == 'left' then
        state.entity.x = state.entity.x - state.entity.walkSpeed * dt

        if state.entity.x <= MAP_RENDER_OFFSET_X + TILE_SIZE then
            state.entity.x = MAP_RENDER_OFFSET_X + TILE_SIZE
            state.bumped = true
        end
    elseif state.entity.direction == 'right' then
        state.entity.x = state.entity.x + state.entity.walkSpeed * dt

        if state.entity.x + state.entity.width >= VIRTUAL_WIDTH - TILE_SIZE * 2 then
            state.entity.x = VIRTUAL_WIDTH - TILE_SIZE * 2 - state.entity.width
            state.bumped = true
        end
    elseif state.entity.direction == 'up' then
        state.entity.y = state.entity.y - state.entity.walkSpeed * dt

        if state.entity.y <= MAP_RENDER_OFFSET_Y + TILE_SIZE - state.entity.height / 2 then
            state.entity.y = MAP_RENDER_OFFSET_Y + TILE_SIZE - state.entity.height / 2
            state.bumped = true
        end
    elseif state.entity.direction == 'down' then
        state.entity.y = state.entity.y + state.entity.walkSpeed * dt

        local bottomEdge = VIRTUAL_HEIGHT - (VIRTUAL_HEIGHT - MAP_HEIGHT * TILE_SIZE)
            + MAP_RENDER_OFFSET_Y - TILE_SIZE

        if state.entity.y + state.entity.height >= bottomEdge then
            state.entity.y = bottomEdge - state.entity.height
            state.bumped = true
        end
    end
end

--[[
    PROCESSAI(PARAMS, DT)
    AI decision-making for entities. Randomly chooses movement direction and duration.
    When duration expires or a wall is hit, chooses to either go idle (1/3 chance)
    or pick a new random direction. This only applies to enemies; player overrides this.
]]
function EntityWalkState_processAI(state, params, dt)
    local directions = {'left', 'right', 'up', 'down'}

    -- If no duration set or we hit a wall, pick new direction
    if state.moveDuration == 0 or state.bumped then
        state.moveDuration = math.random(5)
        state.entity.direction = directions[math.random(#directions)]
        Entity_changeAnimation(state.entity, 'walk-' .. tostring(state.entity.direction))
    elseif state.movementTimer > state.moveDuration then
        state.movementTimer = 0

        if math.random(3) == 1 then
            Entity_changeState(state.entity, 'idle')
        else
            state.moveDuration = math.random(5)
            state.entity.direction = directions[math.random(#directions)]
            Entity_changeAnimation(state.entity, 'walk-' .. tostring(state.entity.direction))
        end
    end

    state.movementTimer = state.movementTimer + dt
end

--[[
    RENDER()
    Renders the entity with its current walk animation.
]]
function EntityWalkState_render(state)
    local anim = state.entity.currentAnimation
    love.graphics.draw(gTextures[anim.texture], gFrames[anim.texture][Animation_getCurrentFrame(anim)],
        math.floor(state.entity.x - state.entity.offsetX), math.floor(state.entity.y - state.entity.offsetY))
    
    -- Debug rendering code (commented out) - shows entity collision box
    -- love.graphics.setColor(255, 0, 255, 255)
    -- love.graphics.rectangle('line', self.entity.x, self.entity.y, self.entity.width, self.entity.height)
    -- love.graphics.setColor(255, 255, 255, 255)
end