--[[
    CS50 2D
    Legend of Zelda

    GAME_OBJECTS.LUA
    Defines all static/interactive game object types used in levels (switches, pots, etc.).
    Each object definition specifies:
    - type: String identifier for the object type
    - texture: Which texture from gTextures to use for rendering
    - width/height: Dimensions for collision detection
    - solid: Whether the object blocks movement
    - defaultState: Initial state of the object
    - states: Table of possible states with their corresponding sprite frames
    
    This data is used by Room class to populate levels with interactive objects.

    Author: Colton Ogden
    cogden@cs50.harvard.edu
]]

-- Global table containing all game object type definitions
GAME_OBJECT_DEFS = {
    ['switch'] = {
        type = 'switch',
        texture = 'switches',
        frame = 2,
        width = 16,
        height = 16,
        solid = false,
        defaultState = 'unpressed',
        states = {
            ['unpressed'] = {
                frame = 2
            },
            ['pressed'] = {
                frame = 1
            }
        }
    },
    ['pot'] = {
        -- TODO
    }
}