--[[
    CS50 2D
    Legend of Zelda

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

Dungeon = {}

function Dungeon_new(player, rooms, startX, startY)
    local instance = {}
    Dungeon_init(instance, player, rooms, startX, startY)
    return instance
end

function Dungeon_init(dungeon, player, rooms, startX, startY)
    dungeon.player = player

    -- container we could use to store rooms in a static dungeon, but unused here
    dungeon.rooms = rooms or {}

    -- current room we're operating in
    dungeon.currentRoom = rooms[startY][startX]

    -- room we're moving camera to during a shift; becomes active room afterwards
    dungeon.nextRoom = nil

    -- love.graphics.translate values, only when shifting screens and reset to 0 afterwards
    dungeon.cameraX = 0
    dungeon.cameraY = 0
    dungeon.shifting = false

    -- trigger camera translation and adjustment of rooms whenever the player triggers a shift
    -- via a doorway collision, triggered in PlayerWalkState
    Event.on('shift-left', function()
        Dungeon_beginShifting(dungeon, -VIRTUAL_WIDTH, 0)
    end)

    Event.on('shift-right', function()
        Dungeon_beginShifting(dungeon, VIRTUAL_WIDTH, 0)
    end)

    Event.on('shift-up', function()
        Dungeon_beginShifting(dungeon, 0, -VIRTUAL_HEIGHT)
    end)

    Event.on('shift-down', function()
        Dungeon_beginShifting(dungeon, 0, VIRTUAL_HEIGHT)
    end)
end

--[[
    Prepares for the camera shifting process, kicking off a tween of the camera position.
]]
function Dungeon_beginShifting(dungeon, shiftX, shiftY)
    -- commence shifting and load room we're transitioning to
    dungeon.shifting = true

    local nextRoomX = dungeon.currentRoom.x + (shiftX > 0 and 1 or (shiftX < 0 and -1 or 0))
    local nextRoomY = dungeon.currentRoom.y + (shiftY > 0 and 1 or (shiftY < 0 and -1 or 0))
    dungeon.nextRoom = dungeon.rooms[nextRoomY] and dungeon.rooms[nextRoomY][nextRoomX]

    for k, doorway in pairs(dungeon.nextRoom.doorways) do
        doorway.open = true
    end

    dungeon.nextRoom.adjacentOffsetX = shiftX
    dungeon.nextRoom.adjacentOffsetY = shiftY

    local playerX, playerY = dungeon.player.x, dungeon.player.y

    if shiftX > 0 then
        playerX = VIRTUAL_WIDTH + (MAP_RENDER_OFFSET_X + TILE_SIZE)
    elseif shiftX < 0 then
        playerX = -VIRTUAL_WIDTH + (MAP_RENDER_OFFSET_X + (MAP_WIDTH * TILE_SIZE) - TILE_SIZE - dungeon.player.width)
    elseif shiftY > 0 then
        playerY = VIRTUAL_HEIGHT + (MAP_RENDER_OFFSET_Y + dungeon.player.height / 2)
    else
        playerY = -VIRTUAL_HEIGHT + MAP_RENDER_OFFSET_Y + (MAP_HEIGHT * TILE_SIZE) - TILE_SIZE - dungeon.player.height
    end

    Timer.tween(1, {
        [dungeon] = {cameraX = shiftX, cameraY = shiftY},
        [dungeon.player] = {x = playerX, y = playerY}
    }):finish(function()
        Dungeon_finishShifting(dungeon)

        if shiftX < 0 then
            dungeon.player.x = MAP_RENDER_OFFSET_X + (MAP_WIDTH * TILE_SIZE) - TILE_SIZE - dungeon.player.width
            dungeon.player.direction = 'left'
        elseif shiftX > 0 then
            dungeon.player.x = MAP_RENDER_OFFSET_X + TILE_SIZE
            dungeon.player.direction = 'right'
        elseif shiftY < 0 then
            dungeon.player.y = MAP_RENDER_OFFSET_Y + (MAP_HEIGHT * TILE_SIZE) - TILE_SIZE - dungeon.player.height
            dungeon.player.direction = 'up'
        else
            dungeon.player.y = MAP_RENDER_OFFSET_Y + dungeon.player.height / 2
            dungeon.player.direction = 'down'
        end

        for k, doorway in pairs(dungeon.currentRoom.doorways) do
            doorway.open = false
        end

        for k, object in pairs(dungeon.currentRoom.objects) do
            if object.type == 'switch' then
                object.state = 'unpressed'
            end
        end

        gSounds['door']:play()
    end)
end

--[[
    Resets a few variables needed to perform a camera shift and swaps the next and
    current room.
]]
function Dungeon_finishShifting(dungeon)
    -- reset camera and deactivate shifting to avoid translation
    dungeon.cameraX = 0
    dungeon.cameraY = 0
    dungeon.shifting = false

    dungeon.currentRoom = dungeon.nextRoom
    dungeon.nextRoom = nil

    dungeon.currentRoom.adjacentOffsetX = 0
    dungeon.currentRoom.adjacentOffsetY = 0
end

function Dungeon_update(dungeon, dt)
    -- pause updating if we're in the middle of shifting
    if not dungeon.shifting then
        Room_update(dungeon.currentRoom, dt)
    else
        Animation_update(dungeon.player.currentAnimation, dt)
    end
end

function Dungeon_render(dungeon)
    -- translate the camera if we're actively shifting
    if dungeon.shifting then
        love.graphics.translate(-math.floor(dungeon.cameraX), -math.floor(dungeon.cameraY))
    end

    Room_render(dungeon.currentRoom)

    if dungeon.nextRoom then
        Room_render(dungeon.nextRoom)
    end
end