--[[
    CS50 2D\n    Legend of Zelda

    PLAYSTATE.LUA
    Main gameplay state. Manages the dungeon, player, and all game logic.
    Initializes the player and procedurally generated dungeon on entry.
    Handles collisions, enemy AI, and UI elements like hearts (health display).
    Includes optional debug map visualization (toggle with 'M').

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

PlayState = {}

function PlayState_new()
    local instance = {}
    instance.enter = BaseState_enter
    instance.exit = BaseState_exit
    instance.update = PlayState_update
    instance.render = PlayState_render
    BaseState_init(instance)
    PlayState_init(instance)
    return instance
end

-- Debug flag to toggle mini-map display
local renderMap = false

--[[
    INIT()
    Called when the play state is first created. Initializes the player with starting
    position and animations, generates the dungeon, and sets up the player's state machine.
]]
function PlayState_init(state)
    -- Create the player entity at screen center
    state.player = Player_new {
        animations = ENTITY_DEFS['player'].animations,
        walkSpeed = ENTITY_DEFS['player'].walkSpeed,

        x = VIRTUAL_WIDTH / 2 - 8,
        y = VIRTUAL_HEIGHT / 2 - 11,

        width = 16,
        height = 22,

        health = 6,

        offsetY = 5
    }

    -- Procedurally generate a dungeon with 10 rooms
    state.dungeon = DungeonMaker_generate(state.player, 10)

    -- Set up player state machine with walk, idle, and sword swing states
    state.player.stateMachine = StateMachine_new {
        ['walk'] = function() return PlayerWalkState_new(state.player, state.dungeon) end,
        ['idle'] = function() return PlayerIdleState_new(state.player) end,
        ['swing-sword'] = function() return PlayerSwingSwordState_new(state.player, state.dungeon) end
    }
    -- Start player in idle state
    Entity_changeState(state.player, 'idle')
end

--[[
    UPDATE(DT)
    Updates the play state logic each frame. Handles quit requests, debug map toggle,
    and delegatesall gameplay updates to the dungeon system.
]]
function PlayState_update(state, dt)
    -- Allow player to quit at any time
    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end

    -- Toggle mini-map display for debugging
    if love.keyboard.wasPressed('m') then
        renderMap = not renderMap
    end

    -- Update all dungeon logic (rooms, entities, collisions, etc.)
    Dungeon_update(state.dungeon, dt)
end

--[[
    RENDER()
    Renders the gameplay screen including the dungeon, entities, player hearts (UI),
    and optional debug mini-map.
]]
function PlayState_render(state)
    -- Render dungeon and all entities in their own graphics context
    love.graphics.push()
    Dungeon_render(state.dungeon)
    love.graphics.pop()

    -- Draw player health as heart icons at the top of the screen
    local healthLeft = state.player.health
    local heartFrame = 1  -- Frame index for the heart graphic

    -- Display 3 heart containers (6 health total = 3 full hearts)
    for i = 1, 3 do
        -- Determine which heart frame to display based on remaining health
        if healthLeft > 1 then
            heartFrame = 5   -- Full heart
        elseif healthLeft == 1 then
            heartFrame = 3   -- Half heart
        else
            heartFrame = 1   -- Empty heart
        end

        -- Draw the heart icon
        love.graphics.draw(gTextures['hearts'], gFrames['hearts'][heartFrame],
            (i - 1) * (TILE_SIZE + 1), 2)
        
        -- Reduce health counter for next heart
        healthLeft = healthLeft - 2
    end

    -- Render optional debug mini-map (toggle with 'M' key)
    if renderMap then
        -- Draw dark semi-transparent background for mini-map
        love.graphics.setColor(0, 0, 0, 0.5)
        love.graphics.rectangle('fill', VIRTUAL_WIDTH - 92, 16, 82, 82)
        love.graphics.setColor(1, 1, 1, 0.5)
        
        -- Draw grid of rooms on mini-map
        for y = 1, #state.dungeon.rooms do
            for x = 1, #state.dungeon.rooms[y] do
                -- Only draw if this room exists
                if state.dungeon.rooms[y][x] then
                    -- Highlight current room in red, others in green
                    if state.dungeon.currentRoom.x == x and
                       state.dungeon.currentRoom.y == y then
                        love.graphics.setColor(1, 0, 0, 0.5)  -- Red for current room
                    else
                        love.graphics.setColor(0, 1, 0, 0.5)  -- Green for other rooms
                    end
                end
                -- Draw room as 8-pixel square
                love.graphics.rectangle('fill', (x - 1) * 8 + VIRTUAL_WIDTH - 90,
                        (y - 1) * 8 + 18, 8 - 2, 8 - 2)
                love.graphics.setColor(1, 1, 1, 0.5)
            end
        end
        -- Reset color to white
        love.graphics.setColor(1, 1, 1, 1)
    end
end