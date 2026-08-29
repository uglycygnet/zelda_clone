--[[
    CS50 2D
    Legend of Zelda

    DOORWAY.LUA
    Represents doorways/portals between rooms. Each doorway:
    - Has a fixed position in the room (left, right, top, or bottom)
    - Can be open or closed (closed until switch is activated)
    - Renders as composite sprites (4 tiles per doorway)
    - Used for collision detection when player tries to leave a room
    
    Doorways are created when rooms are generated based on which adjacent rooms exist.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

Doorway = {}

function Doorway_new(direction, open, room)
    local instance = {}
    Doorway_init(instance, direction, open, room)
    return instance
end

function Doorway_init(doorway, direction, open, room)
    doorway.direction = direction
    doorway.open = open
    doorway.room = room

    if direction == 'left' then
        doorway.x = MAP_RENDER_OFFSET_X
        doorway.y = MAP_RENDER_OFFSET_Y + (MAP_HEIGHT / 2) * TILE_SIZE - TILE_SIZE
        doorway.height = 32
        doorway.width = 16
    elseif direction == 'right' then
        doorway.x = MAP_RENDER_OFFSET_X + (MAP_WIDTH * TILE_SIZE) - TILE_SIZE
        doorway.y = MAP_RENDER_OFFSET_Y + (MAP_HEIGHT / 2 * TILE_SIZE) - TILE_SIZE
        doorway.height = 32
        doorway.width = 16
    elseif direction == 'top' then
        doorway.x = MAP_RENDER_OFFSET_X + (MAP_WIDTH / 2 * TILE_SIZE) - TILE_SIZE
        doorway.y = MAP_RENDER_OFFSET_Y
        doorway.height = 16
        doorway.width = 32
    else
        doorway.x = MAP_RENDER_OFFSET_X + (MAP_WIDTH / 2 * TILE_SIZE) - TILE_SIZE
        doorway.y = MAP_RENDER_OFFSET_Y + (MAP_HEIGHT * TILE_SIZE) - TILE_SIZE
        doorway.height = 16
        doorway.width = 32
    end
end

function Doorway_render(doorway, offsetX, offsetY)
    local texture = gTextures['tiles']
    local quads = gFrames['tiles']

    doorway.x = doorway.x + offsetX
    doorway.y = doorway.y + offsetY

    -- the doors are composite sprites, since the tiles are smaller than they are,
    -- so we have to draw four sprites together for each doorway
    if doorway.direction == 'left' then
        if doorway.open then
            love.graphics.draw(texture, quads[181], doorway.x - TILE_SIZE, doorway.y)
            love.graphics.draw(texture, quads[182], doorway.x, doorway.y)
            love.graphics.draw(texture, quads[200], doorway.x - TILE_SIZE, doorway.y + TILE_SIZE)
            love.graphics.draw(texture, quads[201], doorway.x, doorway.y + TILE_SIZE)
        else
            love.graphics.draw(texture, quads[219], doorway.x - TILE_SIZE, doorway.y)
            love.graphics.draw(texture, quads[220], doorway.x, doorway.y)
            love.graphics.draw(texture, quads[238], doorway.x - TILE_SIZE, doorway.y + TILE_SIZE)
            love.graphics.draw(texture, quads[239], doorway.x, doorway.y + TILE_SIZE)
        end
    elseif doorway.direction == 'right' then
        if doorway.open then
            love.graphics.draw(texture, quads[172], doorway.x, doorway.y)
            love.graphics.draw(texture, quads[173], doorway.x + TILE_SIZE, doorway.y)
            love.graphics.draw(texture, quads[191], doorway.x, doorway.y + TILE_SIZE)
            love.graphics.draw(texture, quads[192], doorway.x + TILE_SIZE, doorway.y + TILE_SIZE)
        else
            love.graphics.draw(texture, quads[174], doorway.x, doorway.y)
            love.graphics.draw(texture, quads[175], doorway.x + TILE_SIZE, doorway.y)
            love.graphics.draw(texture, quads[193], doorway.x, doorway.y + TILE_SIZE)
            love.graphics.draw(texture, quads[194], doorway.x + TILE_SIZE, doorway.y + TILE_SIZE)
        end
    elseif doorway.direction == 'top' then
        if doorway.open then
            love.graphics.draw(texture, quads[98], doorway.x, doorway.y - TILE_SIZE)
            love.graphics.draw(texture, quads[99], doorway.x + TILE_SIZE, doorway.y - TILE_SIZE)
            love.graphics.draw(texture, quads[117], doorway.x, doorway.y)
            love.graphics.draw(texture, quads[118], doorway.x + TILE_SIZE, doorway.y)
        else
            love.graphics.draw(texture, quads[134], doorway.x, doorway.y - TILE_SIZE)
            love.graphics.draw(texture, quads[135], doorway.x + TILE_SIZE, doorway.y - TILE_SIZE)
            love.graphics.draw(texture, quads[153], doorway.x, doorway.y)
            love.graphics.draw(texture, quads[154], doorway.x + TILE_SIZE, doorway.y)
        end
    else
        if doorway.open then
            love.graphics.draw(texture, quads[141], doorway.x, doorway.y)
            love.graphics.draw(texture, quads[142], doorway.x + TILE_SIZE, doorway.y)
            love.graphics.draw(texture, quads[160], doorway.x, doorway.y + TILE_SIZE)
            love.graphics.draw(texture, quads[161], doorway.x + TILE_SIZE, doorway.y + TILE_SIZE)
        else
            love.graphics.draw(texture, quads[216], doorway.x, doorway.y)
            love.graphics.draw(texture, quads[217], doorway.x + TILE_SIZE, doorway.y)
            love.graphics.draw(texture, quads[235], doorway.x, doorway.y + TILE_SIZE)
            love.graphics.draw(texture, quads[236], doorway.x + TILE_SIZE, doorway.y + TILE_SIZE)
        end
    end

    doorway.x = doorway.x - offsetX
    doorway.y = doorway.y - offsetY
end