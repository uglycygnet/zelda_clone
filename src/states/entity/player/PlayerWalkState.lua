--[[
    CS50 2D
    Legend of Zelda

    PLAYERWALKSTATE.LUA
    Player-specific walk state that extends EntityWalkState. Handles keyboard input for
    movement in four directions. When the player walks into a doorway, dispatches a
    shift event to transition to the next room. Supports rapid sword swinging while moving.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

PlayerWalkState = Class{__includes = EntityWalkState}

--[[
    INIT(PLAYER, DUNGEON)
    Initializes the player walk state with player and dungeon references.
    Sets rendering offsets for sprite positioning.
]]
function PlayerWalkState:init(player, dungeon)
    self.entity = player
    self.dungeon = dungeon

    -- Rendering offset for spaced character sprite (negated in render function)
    self.entity.offsetY = 5
    self.entity.offsetX = 0
end

--[[
    UPDATE(DT)
    Updates player movement based on keyboard input. Handles direction changes,
    animation updates, sword swinging, and doorway collision detection for room transitions.
]]
function PlayerWalkState:update(dt)
    -- Check for movement input and update direction/animation
    if love.keyboard.isDown('left') then
        self.entity.direction = 'left'
        self.entity:changeAnimation('walk-left')
    elseif love.keyboard.isDown('right') then
        self.entity.direction = 'right'
        self.entity:changeAnimation('walk-right')
    elseif love.keyboard.isDown('up') then
        self.entity.direction = 'up'
        self.entity:changeAnimation('walk-up')
    elseif love.keyboard.isDown('down') then
        self.entity.direction = 'down'
        self.entity:changeAnimation('walk-down')
    else
        -- No movement input, return to idle state
        self.entity:changeState('idle')
    end

    -- Check for sword swing input
    if love.keyboard.wasPressed('space') then
        self.entity:changeState('swing-sword')
    end

    -- Perform base entity movement and boundary collision detection
    EntityWalkState.update(self, dt)

    -- Check for doorway collisions when bumping into walls
    -- This allows transitioning between rooms
    if self.bumped then
        if self.entity.direction == 'left' then
            
            -- Temporarily move into wall to check doorway collision
            self.entity.x = self.entity.x - PLAYER_WALK_SPEED * dt
            
            -- Check all doorways in current room
            for k, doorway in pairs(self.dungeon.currentRoom.doorways) do
                if self.entity:collides(doorway) and doorway.open then
                    -- Center player on doorway
                    self.entity.y = doorway.y + 4
                    -- Dispatch event to begin room transition
                    Event.dispatch('shift-left')
                end
            end

            -- Restore position
            self.entity.x = self.entity.x + PLAYER_WALK_SPEED * dt
        elseif self.entity.direction == 'right' then
            
            -- Temporarily move into wall to check doorway collision
            self.entity.x = self.entity.x + PLAYER_WALK_SPEED * dt
            
            -- Check all doorways in current room
            for k, doorway in pairs(self.dungeon.currentRoom.doorways) do
                if self.entity:collides(doorway) and doorway.open then
                    -- Center player on doorway
                    self.entity.y = doorway.y + 4
                    -- Dispatch event to begin room transition
                    Event.dispatch('shift-right')
                end
            end

            -- Restore position
            self.entity.x = self.entity.x - PLAYER_WALK_SPEED * dt
        elseif self.entity.direction == 'up' then
            
            -- Temporarily move into wall to check doorway collision
            self.entity.y = self.entity.y - PLAYER_WALK_SPEED * dt
            
            -- Check all doorways in current room
            for k, doorway in pairs(self.dungeon.currentRoom.doorways) do
                if self.entity:collides(doorway) and doorway.open then
                    -- Center player on doorway
                    self.entity.x = doorway.x + 8
                    -- Dispatch event to begin room transition
                    Event.dispatch('shift-up')
                end
            end

            -- Restore position
            self.entity.y = self.entity.y + PLAYER_WALK_SPEED * dt
        else
            
            -- Temporarily move into wall to check doorway collision
            self.entity.y = self.entity.y + PLAYER_WALK_SPEED * dt
            
            -- Check all doorways in current room
            for k, doorway in pairs(self.dungeon.currentRoom.doorways) do
                if self.entity:collides(doorway) and doorway.open then
                    -- Center player on doorway
                    self.entity.x = doorway.x + 8
                    -- Dispatch event to begin room transition
                    Event.dispatch('shift-down')
                end
            end

            -- Restore position
            self.entity.y = self.entity.y - PLAYER_WALK_SPEED * dt
        end
    end
end