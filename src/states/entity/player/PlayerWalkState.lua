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

PlayerWalkState = {}

function PlayerWalkState_new(player, dungeon)
    local instance = {}
    instance.enter = BaseState_enter
    instance.exit = BaseState_exit
    instance.update = PlayerWalkState_update
    instance.render = EntityWalkState_render
    instance.processAI = BaseState_update
    EntityWalkState_init(instance, player, dungeon)
    return instance
end

--[[
    INIT(PLAYER, DUNGEON)
    Initializes the player walk state with player and dungeon references.
    Sets rendering offsets for sprite positioning.
]]
function PlayerWalkState_init(state, player, dungeon)
    state.entity = player
    state.dungeon = dungeon

    -- Rendering offset for spaced character sprite (negated in render function)
    state.entity.offsetY = 5
    state.entity.offsetX = 0
end

--[[
    UPDATE(DT)
    Updates player movement based on keyboard input. Handles direction changes,
    animation updates, sword swinging, and doorway collision detection for room transitions.
]]
function PlayerWalkState_update(state, dt)
    -- Check for movement input and update direction/animation
    if love.keyboard.isDown('left') then
        state.entity.direction = 'left'
        Entity_changeAnimation(state.entity, 'walk-left')
    elseif love.keyboard.isDown('right') then
        state.entity.direction = 'right'
        Entity_changeAnimation(state.entity, 'walk-right')
    elseif love.keyboard.isDown('up') then
        state.entity.direction = 'up'
        Entity_changeAnimation(state.entity, 'walk-up')
    elseif love.keyboard.isDown('down') then
        state.entity.direction = 'down'
        Entity_changeAnimation(state.entity, 'walk-down')
    else
        Entity_changeState(state.entity, 'idle')
    end

    if love.keyboard.wasPressed('space') then
        Entity_changeState(state.entity, 'swing-sword')
    end

    EntityWalkState_update(state, dt)

    if state.bumped then
        if state.entity.direction == 'left' then
            state.entity.x = state.entity.x - PLAYER_WALK_SPEED * dt
            for k, doorway in pairs(state.dungeon.currentRoom.doorways) do
                if Entity_collides(state.entity, doorway) and doorway.open then
                    state.entity.y = doorway.y + 4
                    Event.dispatch('shift-left')
                end
            end
            state.entity.x = state.entity.x + PLAYER_WALK_SPEED * dt
        elseif state.entity.direction == 'right' then
            state.entity.x = state.entity.x + PLAYER_WALK_SPEED * dt
            for k, doorway in pairs(state.dungeon.currentRoom.doorways) do
                if Entity_collides(state.entity, doorway) and doorway.open then
                    state.entity.y = doorway.y + 4
                    Event.dispatch('shift-right')
                end
            end
            state.entity.x = state.entity.x - PLAYER_WALK_SPEED * dt
        elseif state.entity.direction == 'up' then
            state.entity.y = state.entity.y - PLAYER_WALK_SPEED * dt
            for k, doorway in pairs(state.dungeon.currentRoom.doorways) do
                if Entity_collides(state.entity, doorway) and doorway.open then
                    state.entity.x = doorway.x + 8
                    Event.dispatch('shift-up')
                end
            end
            state.entity.y = state.entity.y + PLAYER_WALK_SPEED * dt
        else
            state.entity.y = state.entity.y + PLAYER_WALK_SPEED * dt
            for k, doorway in pairs(state.dungeon.currentRoom.doorways) do
                if Entity_collides(state.entity, doorway) and doorway.open then
                    state.entity.x = doorway.x + 8
                    Event.dispatch('shift-down')
                end
            end
            state.entity.y = state.entity.y - PLAYER_WALK_SPEED * dt
        end
    end
end