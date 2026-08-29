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

PlayState = Class{__includes = BaseState}

-- Debug flag to toggle mini-map display
local renderMap = false

--[[
    INIT()
    Called when the play state is first created. Initializes the player with starting
    position and animations, generates the dungeon, and sets up the player's state machine.
]]
function PlayState:init()
    -- Create the player entity at screen center
    self.player = Player {
        animations = ENTITY_DEFS['player'].animations,  -- Load player animations
        walkSpeed = ENTITY_DEFS['player'].walkSpeed,    -- Load player speed
        
        -- Center player on screen
        x = VIRTUAL_WIDTH / 2 - 8,
        y = VIRTUAL_HEIGHT / 2 - 11,
        
        -- Player collision box dimensions
        width = 16,
        height = 22,

        -- Player health (one heart = 2 health points, so 6 health = 3 hearts)
        health = 6,

        -- Rendering offset for spaced character sprite (positioning adjustment)
        offsetY = 5
    }

    -- Procedurally generate a dungeon with 10 rooms
    self.dungeon = DungeonMaker.generate(self.player, 10)
    
    -- Set up player state machine with walk, idle, and sword swing states
    self.player.stateMachine = StateMachine {
        ['walk'] = function() return PlayerWalkState(self.player, self.dungeon) end,
        ['idle'] = function() return PlayerIdleState(self.player) end,
        ['swing-sword'] = function() return PlayerSwingSwordState(self.player, self.dungeon) end
    }
    -- Start player in idle state
    self.player:changeState('idle')
end

--[[
    UPDATE(DT)
    Updates the play state logic each frame. Handles quit requests, debug map toggle,
    and delegatesall gameplay updates to the dungeon system.
]]
function PlayState:update(dt)
    -- Allow player to quit at any time
    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    end

    -- Toggle mini-map display for debugging
    if love.keyboard.wasPressed('m') then
        renderMap = not renderMap
    end

    -- Update all dungeon logic (rooms, entities, collisions, etc.)
    self.dungeon:update(dt)
end

--[[
    RENDER()
    Renders the gameplay screen including the dungeon, entities, player hearts (UI),
    and optional debug mini-map.
]]
function PlayState:render()
    -- Render dungeon and all entities in their own graphics context
    love.graphics.push()
    self.dungeon:render()
    love.graphics.pop()

    -- Draw player health as heart icons at the top of the screen
    local healthLeft = self.player.health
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
        for y = 1, #self.dungeon.rooms do
            for x = 1, #self.dungeon.rooms[y] do
                -- Only draw if this room exists
                if self.dungeon.rooms[y][x] then
                    -- Highlight current room in red, others in green
                    if self.dungeon.currentRoom.x == x and
                       self.dungeon.currentRoom.y == y then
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