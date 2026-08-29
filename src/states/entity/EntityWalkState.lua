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

EntityWalkState = Class{__includes = BaseState}

--[[
    INIT(ENTITY, DUNGEON)
    Initializes the walk state with the entity and dungeon reference.
    Sets up movement timers and tracking for AI behavior.
]]
function EntityWalkState:init(entity, dungeon)
    self.entity = entity
    self.entity:changeAnimation('walk-down')  -- Start with downward walk animation

    self.dungeon = dungeon  -- Reference to dungeon for room boundaries

    -- Timers for AI-controlled movement
    self.moveDuration = 0       -- How long to move in current direction
    self.movementTimer = 0      -- Time elapsed so far

    -- Flag to detect room boundary collisions
    self.bumped = false
end

--[[
    UPDATE(DT)
    Moves the entity in its current direction and applies boundary collision detection.
    Keeps the entity from walking outside the visible room.
]]
function EntityWalkState:update(dt)
    
    -- Reset bump flag each frame (will be set if we hit boundary)
    self.bumped = false

    -- Handle movement in current direction with boundary collision
    -- Boundary checking on all sides, avoiding the need for tile collision detection
    if self.entity.direction == 'left' then
        self.entity.x = self.entity.x - self.entity.walkSpeed * dt
        
        -- Clamp to left boundary
        if self.entity.x <= MAP_RENDER_OFFSET_X + TILE_SIZE then 
            self.entity.x = MAP_RENDER_OFFSET_X + TILE_SIZE
            self.bumped = true
        end
    elseif self.entity.direction == 'right' then
        self.entity.x = self.entity.x + self.entity.walkSpeed * dt

        -- Clamp to right boundary
        if self.entity.x + self.entity.width >= VIRTUAL_WIDTH - TILE_SIZE * 2 then
            self.entity.x = VIRTUAL_WIDTH - TILE_SIZE * 2 - self.entity.width
            self.bumped = true
        end
    elseif self.entity.direction == 'up' then
        self.entity.y = self.entity.y - self.entity.walkSpeed * dt

        -- Clamp to top boundary (accounting for entity height)
        if self.entity.y <= MAP_RENDER_OFFSET_Y + TILE_SIZE - self.entity.height / 2 then 
            self.entity.y = MAP_RENDER_OFFSET_Y + TILE_SIZE - self.entity.height / 2
            self.bumped = true
        end
    elseif self.entity.direction == 'down' then
        self.entity.y = self.entity.y + self.entity.walkSpeed * dt

        -- Calculate bottom room boundary
        local bottomEdge = VIRTUAL_HEIGHT - (VIRTUAL_HEIGHT - MAP_HEIGHT * TILE_SIZE) 
            + MAP_RENDER_OFFSET_Y - TILE_SIZE

        -- Clamp to bottom boundary
        if self.entity.y + self.entity.height >= bottomEdge then
            self.entity.y = bottomEdge - self.entity.height
            self.bumped = true
        end
    end
end

--[[
    PROCESSAI(PARAMS, DT)
    AI decision-making for entities. Randomly chooses movement direction and duration.
    When duration expires or a wall is hit, chooses to either go idle (1/3 chance)
    or pick a new random direction. This only applies to enemies; player overrides this.
]]
function EntityWalkState:processAI(params, dt)
    local room = params.room
    local directions = {'left', 'right', 'up', 'down'}

    -- If no duration set or we hit a wall, pick new direction
    if self.moveDuration == 0 or self.bumped then
        
        -- Set random move duration (0-5 seconds) and random direction
        self.moveDuration = math.random(5)
        self.entity.direction = directions[math.random(#directions)]
        self.entity:changeAnimation('walk-' .. tostring(self.entity.direction))
    elseif self.movementTimer > self.moveDuration then
        -- Duration expired, decide what to do next
        self.movementTimer = 0

        -- 1 in 3 chance to go idle, otherwise pick new direction
        if math.random(3) == 1 then
            self.entity:changeState('idle')
        else
            self.moveDuration = math.random(5)
            self.entity.direction = directions[math.random(#directions)]
            self.entity:changeAnimation('walk-' .. tostring(self.entity.direction))
        end
    end

    -- Increment movement timer
    self.movementTimer = self.movementTimer + dt
end

--[[
    RENDER()
    Renders the entity with its current walk animation.
]]
function EntityWalkState:render()
    local anim = self.entity.currentAnimation
    love.graphics.draw(gTextures[anim.texture], gFrames[anim.texture][anim:getCurrentFrame()],
        math.floor(self.entity.x - self.entity.offsetX), math.floor(self.entity.y - self.entity.offsetY))
    
    -- Debug rendering code (commented out) - shows entity collision box
    -- love.graphics.setColor(255, 0, 255, 255)
    -- love.graphics.rectangle('line', self.entity.x, self.entity.y, self.entity.width, self.entity.height)
    -- love.graphics.setColor(255, 255, 255, 255)
end