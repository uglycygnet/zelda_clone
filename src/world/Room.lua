--[[
    CS50 2D
    Legend of Zelda

    ROOM.LUA
    Individual room/level class. Each room contains:
    - Randomly generated floor and wall tiles
    - Entities (enemies) that spawn randomly
    - Interactive game objects (switches, pots, etc.)
    - Doorways for connecting to adjacent rooms
    
    Rooms manage their own updates and rendering. When the player collides with
    objects or entities, the room handles those interactions.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

Room = {}

function Room_new(player, x, y)
    local instance = {}
    Room_init(instance, player, x, y)
    return instance
end

stencilDebug = false

function Room_init(room, player, x, y)
    room.width = MAP_WIDTH
    room.height = MAP_HEIGHT
    room.x = x or 1
    room.y = y or 1

    room.tiles = {}
    Room_generateWallsAndFloors(room)

    room.entities = {}
    Room_generateEntities(room)

    room.objects = {}
    Room_generateObjects(room)

    room.player = player

    room.renderOffsetX = MAP_RENDER_OFFSET_X
    room.renderOffsetY = MAP_RENDER_OFFSET_Y

    room.adjacentOffsetX = 0
    room.adjacentOffsetY = 0
end

function Room_generateDoorways(room, rooms, x, y)
    room.doorways = {}

    if rooms[y - 1] and rooms[y - 1][x] then
        table.insert(room.doorways, Doorway_new('top', false, room))
    end
    if rooms[y + 1] and rooms[y + 1][x] then
        table.insert(room.doorways, Doorway_new('bottom', false, room))
    end
    if rooms[y][x - 1] then
        table.insert(room.doorways, Doorway_new('left', false, room))
    end
    if rooms[y][x + 1] then
        table.insert(room.doorways, Doorway_new('right', false, room))
    end
end

--[[
    Randomly creates an assortment of enemies for the player to fight.
]]
function Room_generateEntities(room)
    local types = {'skeleton', 'slime', 'bat', 'ghost', 'spider'}

    for i = 1, 10 do
        local type = types[math.random(#types)]

        table.insert(room.entities, Entity_new {
            animations = ENTITY_DEFS[type].animations,
            walkSpeed = ENTITY_DEFS[type].walkSpeed or 20,

            x = math.random(MAP_RENDER_OFFSET_X + TILE_SIZE,
                VIRTUAL_WIDTH - TILE_SIZE * 2 - 16),
            y = math.random(MAP_RENDER_OFFSET_Y + TILE_SIZE,
                VIRTUAL_HEIGHT - (VIRTUAL_HEIGHT - MAP_HEIGHT * TILE_SIZE) + MAP_RENDER_OFFSET_Y - TILE_SIZE - 16),

            width = 16,
            height = 16,

            health = 1
        })

        room.entities[i].stateMachine = StateMachine_new {
            ['walk'] = function() return EntityWalkState_new(room.entities[i]) end,
            ['idle'] = function() return EntityIdleState_new(room.entities[i]) end
        }

        Entity_changeState(room.entities[i], 'walk')
    end
end

--[[
    Randomly creates an assortment of obstacles for the player to navigate around.
]]
function Room_generateObjects(room)
    local switch = GameObject_new(
        GAME_OBJECT_DEFS['switch'],
        math.random(MAP_RENDER_OFFSET_X + TILE_SIZE,
                    VIRTUAL_WIDTH - TILE_SIZE * 2 - 16),
        math.random(MAP_RENDER_OFFSET_Y + TILE_SIZE,
                    VIRTUAL_HEIGHT - (VIRTUAL_HEIGHT - MAP_HEIGHT * TILE_SIZE) + MAP_RENDER_OFFSET_Y - TILE_SIZE - 16)
    )

    switch.onCollide = function()
        if switch.state == 'unpressed' then
            switch.state = 'pressed'

            for k, doorway in pairs(room.doorways) do
                doorway.open = true
            end

            gSounds['door']:play()
        end
    end

    table.insert(room.objects, switch)
end

--[[
    Generates the walls and floors of the room, randomizing the various varieties
    of said tiles for visual variety.
]]
function Room_generateWallsAndFloors(room)
    for y = 1, room.height do
        table.insert(room.tiles, {})

        for x = 1, room.width do
            local id = TILE_EMPTY

            if x == 1 and y == 1 then
                id = TILE_TOP_LEFT_CORNER
            elseif x == 1 and y == room.height then
                id = TILE_BOTTOM_LEFT_CORNER
            elseif x == room.width and y == 1 then
                id = TILE_TOP_RIGHT_CORNER
            elseif x == room.width and y == room.height then
                id = TILE_BOTTOM_RIGHT_CORNER
            elseif x == 1 then
                id = TILE_LEFT_WALLS[math.random(#TILE_LEFT_WALLS)]
            elseif x == room.width then
                id = TILE_RIGHT_WALLS[math.random(#TILE_RIGHT_WALLS)]
            elseif y == 1 then
                id = TILE_TOP_WALLS[math.random(#TILE_TOP_WALLS)]
            elseif y == room.height then
                id = TILE_BOTTOM_WALLS[math.random(#TILE_BOTTOM_WALLS)]
            else
                id = TILE_FLOORS[math.random(#TILE_FLOORS)]
            end

            table.insert(room.tiles[y], { id = id })
        end
    end
end

function Room_update(room, dt)
    -- don't update anything if we are sliding to another room (we have offsets)
    if room.adjacentOffsetX ~= 0 or room.adjacentOffsetY ~= 0 then return end

    Player_update(room.player, dt)

    for i = #room.entities, 1, -1 do
        local entity = room.entities[i]

        if entity.health <= 0 then
            entity.dead = true
        elseif not entity.dead then
            Entity_processAI(entity, {room = room}, dt)
            Entity_update(entity, dt)
        end

        if not entity.dead and Player_collides(room.player, entity) and not room.player.invulnerable then
            gSounds['hit-player']:play()
            Entity_damage(room.player, 1)
            Entity_goInvulnerable(room.player, 1.5)

            if room.player.health == 0 then
                StateMachine_change(gStateMachine, 'game-over')
            end
        end
    end

    for k, object in pairs(room.objects) do
        GameObject_update(object, dt)

        if Player_collides(room.player, object) then
            object:onCollide()
        end
    end

    if love.keyboard.wasPressed('s') then
        stencilDebug = not stencilDebug
    end
end

function Room_render(room)
    for y = 1, room.height do
        for x = 1, room.width do
            local tile = room.tiles[y][x]
            love.graphics.draw(gTextures['tiles'], gFrames['tiles'][tile.id],
                (x - 1) * TILE_SIZE + room.renderOffsetX + room.adjacentOffsetX,
                (y - 1) * TILE_SIZE + room.renderOffsetY + room.adjacentOffsetY)
        end
    end

    for k, doorway in pairs(room.doorways) do
        Doorway_render(doorway, room.adjacentOffsetX, room.adjacentOffsetY)
    end

    for k, object in pairs(room.objects) do
        GameObject_render(object, room.adjacentOffsetX, room.adjacentOffsetY)
    end

    for k, entity in pairs(room.entities) do
        if not entity.dead then Entity_render(entity, room.adjacentOffsetX, room.adjacentOffsetY) end
    end

    love.graphics.stencil(function()
        love.graphics.rectangle('fill', -TILE_SIZE - 6, MAP_RENDER_OFFSET_Y + (MAP_HEIGHT / 2) * TILE_SIZE - TILE_SIZE,
            TILE_SIZE * 2 + 6, TILE_SIZE * 2)
        love.graphics.rectangle('fill', MAP_RENDER_OFFSET_X + (MAP_WIDTH * TILE_SIZE),
            MAP_RENDER_OFFSET_Y + (MAP_HEIGHT / 2) * TILE_SIZE - TILE_SIZE, TILE_SIZE * 2 + 6, TILE_SIZE * 2)
        love.graphics.rectangle('fill', MAP_RENDER_OFFSET_X + (MAP_WIDTH / 2) * TILE_SIZE - TILE_SIZE,
            -TILE_SIZE - 6, TILE_SIZE * 2, TILE_SIZE * 2 + 12)
        love.graphics.rectangle('fill', MAP_RENDER_OFFSET_X + (MAP_WIDTH / 2) * TILE_SIZE - TILE_SIZE,
            VIRTUAL_HEIGHT - TILE_SIZE - 6, TILE_SIZE * 2, TILE_SIZE * 2 + 12)
    end, 'replace', 1)

    love.graphics.setStencilTest('less', 1)

    if room.player then
        Player_render(room.player)
    end

    love.graphics.setStencilTest()

    if stencilDebug then
        love.graphics.setColor(1, 0, 0, 100/255)
        love.graphics.rectangle('fill', -TILE_SIZE - 6, MAP_RENDER_OFFSET_Y + (MAP_HEIGHT / 2) * TILE_SIZE - TILE_SIZE,
            TILE_SIZE * 2 + 6, TILE_SIZE * 2)
        love.graphics.rectangle('fill', MAP_RENDER_OFFSET_X + (MAP_WIDTH * TILE_SIZE),
            MAP_RENDER_OFFSET_Y + (MAP_HEIGHT / 2) * TILE_SIZE - TILE_SIZE, TILE_SIZE * 2 + 6, TILE_SIZE * 2)
        love.graphics.rectangle('fill', MAP_RENDER_OFFSET_X + (MAP_WIDTH / 2) * TILE_SIZE - TILE_SIZE,
            -TILE_SIZE - 6, TILE_SIZE * 2, TILE_SIZE * 2 + 12)
        love.graphics.rectangle('fill', MAP_RENDER_OFFSET_X + (MAP_WIDTH / 2) * TILE_SIZE - TILE_SIZE,
            VIRTUAL_HEIGHT - TILE_SIZE - 6, TILE_SIZE * 2, TILE_SIZE * 2 + 12)
        love.graphics.setColor(1, 1, 1, 1)
    end
end