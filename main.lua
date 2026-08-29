--[[
    CS50 2D
    Legend of Zelda

    Author: Colton Ogden
    cogden@cs50.harvard.edu

    MAIN.LUA
    Entry point for the Legend of Zelda game. This file initializes the LÖVE 2D framework,
    loads all dependencies, sets up the game window, initializes the state machine, and
    defines the main game loop callbacks. The game uses a state machine pattern to manage
    different game states (start menu, gameplay, game over).
]]

-- Use pixel-perfect rendering by setting the nearest neighbor filter
love.graphics.setDefaultFilter('nearest', 'nearest')

-- Load all required dependencies (libraries, assets, state classes, etc.)
require 'src.Dependencies'

-- Flag to track whether the game is paused (toggled by pressing 'p')
local paused = false

--[[
    LOVE.LOAD()
    Called once at startup. Initializes all game systems including window setup,
    asset loading, state machine creation, and starting the background music.
]]
function love.load()
    love.setDeprecationOutput(false)
    math.randomseed(os.time())
    love.window.setTitle('Legend of Zelda')

    -- Set up the game window with specified dimensions and settings
    love.window.setMode(WINDOW_WIDTH, WINDOW_HEIGHT, {
        fullscreen = false,
        vsync = true,
        resizable = true
    })

    -- Set up the push library for virtual resolution scaling
    push.setupScreen(VIRTUAL_WIDTH, VIRTUAL_HEIGHT, { upscale = 'normal' })

    -- Set default font for rendering text
    love.graphics.setFont(gFonts['small'])

    -- Initialize state machine with three main game states
    gStateMachine = StateMachine_new {
        ['start'] = function() return StartState_new() end,
        ['play'] = function() return PlayState_new() end,
        ['game-over'] = function() return GameOverState_new() end
    }
    -- Start the game in the start/menu state
    StateMachine_change(gStateMachine, 'start')

    -- Start background music and set it to loop
    gSounds['music']:setLooping(true)
    gSounds['music']:play()

    -- Initialize keyboard input tracking table
    love.keyboard.keysPressed = {}
end

--[[
    LOVE.RESIZE(W, H)
    Called when the game window is resized. Updates the push library's internal state
    to handle the new window dimensions.
]]
function love.resize(w, h)
    push.resize(w, h)
end

--[[
    LOVE.KEYPRESSED(KEY)
    Called when a key is pressed. Records the key press in the keysPressed table
    so we can track which keys were pressed this frame (using love.keyboard.wasPressed).
]]
function love.keypressed(key)
    love.keyboard.keysPressed[key] = true
end

--[[
    LOVE.KEYBOARD.WASPRESSED(KEY)
    Custom utility function to check if a key was pressed this frame.
    Returns true if the key is in the keysPressed table.
]]
function love.keyboard.wasPressed(key)
    return love.keyboard.keysPressed[key]
end

--[[
    LOVE.UPDATE(DT)
    Called every frame to update game logic. Handles pause toggling and updates
    all active game systems (timer, state machine). Key presses are cleared at
    the end to prepare for the next frame.
]]
function love.update(dt)
    -- Toggle pause state when 'p' is pressed
    if love.keyboard.wasPressed('p') then
        paused = not paused
    end

    -- Only update game systems if not paused
    if not paused then
        Timer.update(dt)
        StateMachine_update(gStateMachine, dt)
    end

    -- Clear the previous frame's key presses
    love.keyboard.keysPressed = {}
end

--[[
    LOVE.DRAW()
    Called every frame to render graphics. Uses the push library to handle
    virtual resolution scaling before rendering the current state.
]]
function love.draw()
    push.start()
    StateMachine_render(gStateMachine)
    push.finish()
end